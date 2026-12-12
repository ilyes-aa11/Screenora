package com.screenora.app

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import com.google.firebase.messaging.FirebaseMessaging
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "screenora/screen_time"
    private val executor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val helper = ScreenTimeHelper(applicationContext)
        pushEvents = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PUSH_CHANNEL)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasUsagePermission" -> result.success(helper.hasUsagePermission())
                    "openUsageSettings" -> {
                        startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                        result.success(null)
                    }
                    "canDrawOverlays" -> result.success(helper.canDrawOverlays())
                    "openOverlaySettings" -> {
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName"),
                            ),
                        )
                        result.success(null)
                    }
                    "setBlockingRules" -> {
                        val limits = call.argument<Map<String, Number>>("limits").orEmpty()
                        val rules = BlockingRules(
                            limits = limits.mapValues { it.value.toInt() },
                            dailyGoal = call.argument<Number>("dailyGoal")?.toInt() ?: 0,
                            schedules = ScheduleWindow.listFrom(
                                JSONArray(call.argument<List<Any>>("schedules").orEmpty()),
                            ),
                        )
                        rules.save(applicationContext)
                        if (rules.isEmpty) {
                            BlockerService.stop(applicationContext)
                        } else {
                            BlockerService.start(applicationContext)
                        }
                        result.success(null)
                    }
                    "setRemoteRulesSource" -> {
                        val apiUrl = call.argument<String>("apiUrl")
                        val token = call.argument<String>("token")
                        if (apiUrl.isNullOrEmpty() || token.isNullOrEmpty()) {
                            result.error("BAD_ARGS", "apiUrl and token are required", null)
                        } else {
                            RemoteRules.setSource(applicationContext, apiUrl, token)
                            result.success(null)
                        }
                    }
                    "getPushToken" -> pushToken(result)
                    "setLanguage" -> {
                        val language = call.argument<String>("language") ?: "en"
                        val changed = NativeStrings.save(applicationContext, language)
                        // A running blocker re-posts its notification in the new language.
                        if (changed && !BlockingRules.load(applicationContext).isEmpty) {
                            BlockerService.start(applicationContext)
                        }
                        result.success(null)
                    }
                    "stopBlocking" -> {
                        RemoteRules.clearSource(applicationContext)
                        BlockingRules.clear(applicationContext)
                        BlockerService.stop(applicationContext)
                        result.success(null)
                    }
                    "getDeviceInfo" -> result.success(
                        mapOf(
                            "androidId" to Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID),
                            "deviceName" to deviceName(),
                        ),
                    )
                    "getInstalledApps" -> runInBackground(result) { helper.getInstalledApps() }
                    "getAppIcon" -> {
                        val appId = call.argument<String>("appId")
                        if (appId == null) {
                            result.error("BAD_ARGS", "appId is required", null)
                        } else {
                            runInBackground(result) { helper.getAppIcon(appId) }
                        }
                    }
                    "getTodayScreenTime" -> withUsagePermission(helper, result) {
                        runInBackground(result) { helper.getTodayScreenTime() }
                    }
                    "getTodayUsageByApp" -> withUsagePermission(helper, result) {
                        runInBackground(result) { helper.getTodayUsageByApp() }
                    }
                    "getInstalledAppsWithUsage" -> withUsagePermission(helper, result) {
                        runInBackground(result) { helper.getInstalledAppsWithUsage() }
                    }
                    "getDailyScreenTime" -> withUsagePermission(helper, result) {
                        val days = call.argument<Int>("days") ?: 7
                        runInBackground(result) { helper.getDailyScreenTime(days) }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        pushEvents = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** This phone's FCM token, or null (no Google Play services, no network…). */
    private fun pushToken(result: MethodChannel.Result) {
        try {
            FirebaseMessaging.getInstance().token.addOnCompleteListener { task ->
                result.success(if (task.isSuccessful) task.result else null)
            }
        } catch (e: Exception) {
            // Firebase isn't set up in this build.
            result.success(null)
        }
    }

    private fun withUsagePermission(
        helper: ScreenTimeHelper,
        result: MethodChannel.Result,
        action: () -> Unit,
    ) {
        if (helper.hasUsagePermission()) {
            action()
        } else {
            result.error("NO_PERMISSION", "Usage access not granted", null)
        }
    }

    /**
     * The name the user gave the phone in Settings ("Sam's Galaxy"), or
     * "Manufacturer Model" when none is set. Neither needs a permission.
     */
    private fun deviceName(): String {
        val userSet = Settings.Global.getString(contentResolver, "device_name")
        if (!userSet.isNullOrBlank()) return userSet.trim()
        val manufacturer = Build.MANUFACTURER.replaceFirstChar { it.uppercase() }
        val model = Build.MODEL
        return if (model.startsWith(Build.MANUFACTURER, ignoreCase = true)) {
            model.replaceFirstChar { it.uppercase() }
        } else {
            "$manufacturer $model"
        }
    }

    /** Reading packages and usage events can be slow, so keep it off the UI thread. */
    private fun runInBackground(result: MethodChannel.Result, work: () -> Any?) {
        executor.execute {
            try {
                val value = work()
                runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                runOnUiThread { result.error("FAILED", e.message, null) }
            }
        }
    }

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }

    companion object {
        private const val PUSH_CHANNEL = "screenora/push"
        private val mainHandler = Handler(Looper.getMainLooper())

        /** Set while a Flutter engine is attached, i.e. while the app is running. */
        @Volatile private var pushEvents: MethodChannel? = null

        /**
         * Passes a push message to Flutter, which refreshes what's on screen.
         * Dropped when the app isn't running: it loads fresh data on start.
         */
        fun sendPushEvent(data: Map<String, String>) {
            mainHandler.post { pushEvents?.invokeMethod("onPush", data) }
        }
    }
}
