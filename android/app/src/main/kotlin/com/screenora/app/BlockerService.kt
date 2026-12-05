package com.screenora.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.telecom.TelecomManager
import android.util.Log
import java.util.concurrent.Executors

/**
 * Keeps app limits and the daily screen limit enforced while Screenora is closed.
 *
 * Every [TICK_MS] it reads today's usage and the app on screen, and covers that
 * app with a [BlockOverlay] when a rule says so. Runs as a foreground service
 * (with a quiet notification) so Android doesn't stop it.
 */
class BlockerService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    private lateinit var helper: ScreenTimeHelper
    private lateinit var overlay: BlockOverlay
    private var rules = BlockingRules.NONE
    private var checking = false

    private val tick = object : Runnable {
        override fun run() {
            check()
            handler.postDelayed(this, TICK_MS)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        helper = ScreenTimeHelper(applicationContext)
        overlay = BlockOverlay(applicationContext, helper)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        startInForeground()
        rules = BlockingRules.load(this)
        if (rules.isEmpty) {
            stopSelf()
            return START_NOT_STICKY
        }
        handler.removeCallbacks(tick)
        handler.post(tick)
        return START_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacks(tick)
        executor.shutdownNow()
        overlay.hide()
        super.onDestroy()
    }

    /** One pass of the loop: read usage off the main thread, then show or hide the overlay. */
    private fun check() {
        if (checking) return // the previous scan is still running
        val screenOn = (getSystemService(Context.POWER_SERVICE) as PowerManager).isInteractive
        if (!screenOn || !helper.canDrawOverlays() || !helper.hasUsagePermission()) {
            overlay.hide()
            return
        }
        checking = true
        val currentRules = rules
        executor.execute {
            val reason = try {
                val snapshot = helper.usageSnapshot()
                BlockReason.decide(
                    currentRules,
                    snapshot.totals,
                    snapshot.foregroundPackage,
                    exemptPackages(),
                )
            } catch (e: Exception) {
                Log.w(TAG, "Usage check failed", e)
                null
            }
            handler.post {
                checking = false
                try {
                    if (reason != null) overlay.show(reason) else overlay.hide()
                } catch (e: Exception) {
                    // e.g. overlay permission revoked between the check and now
                    Log.w(TAG, "Overlay update failed", e)
                }
            }
        }
    }

    /** Apps that are never covered, even when the daily limit is reached. */
    private fun exemptPackages(): Set<String> = buildSet {
        add(packageName)
        add("com.android.systemui")
        add("com.android.settings")
        helper.launcherPackage()?.let(::add)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val telecom = getSystemService(Context.TELECOM_SERVICE) as? TelecomManager
            telecom?.defaultDialerPackage?.let(::add)
        }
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
            .setSmallIcon(R.mipmap.ic_launcher)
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

        /** How often usage is re-checked. */
        private const val TICK_MS = 3_000L

        /** Starts the loop, or makes a running one reload its rules. */
        fun start(context: Context) {
            val intent = Intent(context, BlockerService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, BlockerService::class.java))
        }
    }
}
