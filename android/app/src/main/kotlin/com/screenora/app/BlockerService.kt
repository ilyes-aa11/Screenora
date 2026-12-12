package com.screenora.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import android.telecom.TelecomManager
import android.util.Log
import java.util.concurrent.Executors

/**
 * Keeps app limits, the daily screen limit and schedules enforced while
 * Screenora is closed.
 *
 * While the screen is on, every [TICK_MS] it asks [BlockChecker] whether the
 * app on screen must be covered. When it must, the [BlockOverlay] goes up at
 * once and the app is sent to the background (so it pauses and stops playing
 * sound); the overlay then stays over the home screen until dismissed.
 * Runs as a foreground service (with a quiet notification) so Android doesn't
 * stop it.
 */
class BlockerService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    /** Network work (the child's rule check), kept off the usage-check thread. */
    private val syncExecutor = Executors.newSingleThreadExecutor()
    private lateinit var helper: ScreenTimeHelper
    private lateinit var checker: BlockChecker
    private lateinit var overlay: BlockOverlay
    @Volatile private var rules = BlockingRules.NONE
    private var checking = false
    private var ticking = false

    // Worker-thread state: refreshed every SLOW_CHECK_MS instead of every tick.
    private var permitted = false
    private var exempt: Set<String> = emptySet()
    private var keepOverlayOn: Set<String> = emptySet()
    private var slowCheckedAt = 0L

    // Main-thread state: throttles sending the same app away.
    private var sentAwayPackage: String? = null
    private var sentAwayAt = 0L

    private val tick = object : Runnable {
        override fun run() {
            check()
            handler.postDelayed(this, TICK_MS)
        }
    }

    /** Stops the loop while the screen is off and checks at once when it comes back. */
    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                Intent.ACTION_SCREEN_OFF -> {
                    stopTicking()
                    executor.execute { checker.reset() }
                    runCatching { overlay.hide() }
                }
                Intent.ACTION_SCREEN_ON, Intent.ACTION_USER_PRESENT -> {
                    startTicking()
                    // On a child phone, catch up on rule changes whose push was
                    // missed (Doze, a battery saver). At most every 15 minutes.
                    syncExecutor.execute { RemoteRules.syncIfStale(applicationContext) }
                }
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        instance = this
        helper = ScreenTimeHelper(applicationContext)
        checker = BlockChecker(helper)
        overlay = BlockOverlay(applicationContext)
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            // Protected system broadcasts: other apps can't send them.
            registerReceiver(screenReceiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            registerReceiver(screenReceiver, filter)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        startInForeground()
        rules = BlockingRules.load(this)
        if (rules.isEmpty) {
            stopSelf()
            return START_NOT_STICKY
        }
        // Rules (or permissions) may have changed: redo the slow checks now.
        executor.execute { slowCheckedAt = 0L }
        val screenOn = (getSystemService(Context.POWER_SERVICE) as PowerManager).isInteractive
        if (screenOn) startTicking() else stopTicking()
        return START_STICKY
    }

    override fun onDestroy() {
        if (instance === this) instance = null
        syncExecutor.shutdownNow()
        stopTicking()
        runCatching { unregisterReceiver(screenReceiver) }
        executor.shutdownNow()
        overlay.hide()
        super.onDestroy()
    }

    /** Main thread: picks up rules saved while the service was already running. */
    private fun reloadRules() {
        rules = BlockingRules.load(this)
        if (rules.isEmpty) {
            stopSelf()
            return
        }
        executor.execute { slowCheckedAt = 0L }
    }

    private fun startTicking() {
        handler.removeCallbacks(tick)
        ticking = true
        handler.post(tick)
    }

    private fun stopTicking() {
        ticking = false
        handler.removeCallbacks(tick)
    }

    /** One pass of the loop: decide off the main thread, then update the overlay. */
    private fun check() {
        if (checking) return // the previous pass is still running
        checking = true
        val currentRules = rules
        executor.execute {
            val outcome = try {
                evaluate(currentRules)
            } catch (e: Exception) {
                Log.w(TAG, "Usage check failed", e)
                null
            }
            handler.post {
                checking = false
                if (ticking) apply(outcome)
            }
        }
    }

    /** What the overlay should do after one check. */
    private sealed class Outcome {
        data class Block(val reason: BlockReason) : Outcome()
        object Keep : Outcome() // leave the overlay as it is (e.g. up over the home screen)
        object Hide : Outcome()
    }

    /** Runs on the worker thread. */
    private fun evaluate(rules: BlockingRules): Outcome {
        val now = SystemClock.elapsedRealtime()
        if (slowCheckedAt == 0L || now - slowCheckedAt >= SLOW_CHECK_MS) {
            permitted = helper.canDrawOverlays() && helper.hasUsagePermission()
            val launcher = helper.launcherPackage()
            exempt = exemptPackages(launcher)
            keepOverlayOn = setOfNotNull(launcher, SYSTEM_UI)
            slowCheckedAt = now
        }
        if (!permitted) return Outcome.Hide
        val result = checker.check(rules, exempt)
        return when {
            result.reason != null -> Outcome.Block(result.reason)
            result.foreground == null || result.foreground in keepOverlayOn -> Outcome.Keep
            else -> Outcome.Hide
        }
    }

    /** Runs on the main thread. */
    private fun apply(outcome: Outcome?) {
        try {
            when (outcome) {
                is Outcome.Block -> {
                    overlay.show(outcome.reason)
                    sendAway(outcome.reason.packageName)
                }
                // Over the home screen it stays until dismissed, except that a
                // schedule's goes away once the schedule ends or is turned off.
                Outcome.Keep ->
                    if (overlay.isShowingSchedule && rules.openSchedule(ClockTime.now()) == null) {
                        overlay.hide()
                    }
                Outcome.Hide, null -> overlay.hide()
            }
        } catch (e: Exception) {
            // e.g. overlay permission revoked between the check and now
            Log.w(TAG, "Overlay update failed", e)
        }
    }

    /**
     * Opens the home screen behind the overlay, so the blocked app is paused
     * and stopped instead of running (and playing sound) underneath it.
     */
    private fun sendAway(packageName: String) {
        val now = SystemClock.elapsedRealtime()
        if (packageName == sentAwayPackage && now - sentAwayAt < SEND_AWAY_THROTTLE_MS) return
        sentAwayPackage = packageName
        sentAwayAt = now
        try {
            startActivity(
                Intent(Intent.ACTION_MAIN)
                    .addCategory(Intent.CATEGORY_HOME)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        } catch (e: Exception) {
            Log.w(TAG, "Couldn't open the home screen", e)
        }
    }

    /** Apps that are never covered, even during a schedule or past the daily limit. */
    private fun exemptPackages(launcher: String?): Set<String> = buildSet {
        add(packageName)
        add(SYSTEM_UI)
        add("com.android.settings")
        launcher?.let(::add)
        val telecom = getSystemService(Context.TELECOM_SERVICE) as? TelecomManager
        telecom?.defaultDialerPackage?.let(::add)
    }

    private fun startInForeground() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val strings = NativeStrings.load(this)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // Re-creating the channel updates its name and description.
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    strings.channelName,
                    NotificationManager.IMPORTANCE_MIN,
                ).apply { description = strings.channelDescription },
            )
        }
        val openApp = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val notification = builder
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(strings.notificationTitle)
            .setContentText(strings.notificationText)
            .setContentIntent(openApp)
            .setOngoing(true)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    companion object {
        private const val TAG = "ScreenoraBlocker"
        private const val CHANNEL_ID = "screen_time_limits"
        private const val NOTIFICATION_ID = 1001
        private const val SYSTEM_UI = "com.android.systemui"

        /** How often the app on screen is checked while the screen is on. */
        private const val TICK_MS = 300L

        /** How often permissions and the exempt apps (launcher, dialer) are re-read. */
        private const val SLOW_CHECK_MS = 5_000L

        /** Minimum time between two "go home" launches for the same app. */
        private const val SEND_AWAY_THROTTLE_MS = 1_000L

        /** Starts the loop, or makes a running one reload its rules. */
        fun start(context: Context) {
            val intent = Intent(context, BlockerService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        /** The running service, if any (same process). */
        @Volatile private var instance: BlockerService? = null

        /**
         * Makes the blocker enforce the saved rules. A running service reloads
         * them in place, so this works from the background (a push), where
         * Android may refuse to start a foreground service.
         */
        fun refresh(context: Context) {
            val running = instance
            if (running != null) {
                running.handler.post { running.reloadRules() }
                return
            }
            try {
                start(context)
            } catch (e: Exception) {
                // Not allowed from the background right now; the rules are
                // saved and apply when the app is next opened or after a reboot.
                Log.w(TAG, "Couldn't start the blocker", e)
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, BlockerService::class.java))
        }
    }
}
