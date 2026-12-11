package com.screenora.app

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "screenora/screen_time"
    private val executor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val helper = ScreenTimeHelper(applicationContext)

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
                        )
                        rules.save(applicationContext)
                        if (rules.isEmpty) {
                            BlockerService.stop(applicationContext)
                        } else {
                            BlockerService.start(applicationContext)
                        }
                        result.success(null)
                    }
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
                        FamilyAlertWorker.clear(applicationContext)
                        BlockingRules.clear(applicationContext)
                        BlockerService.stop(applicationContext)
                        result.success(null)
                    }
                    "configureFamilyAlerts" -> {
                        val url = call.argument<String>("url")
                        val role = call.argument<String>("role")
                        val token = call.argument<String>("token")
                        if (url == null || role == null || token == null) {
                            FamilyAlertWorker.clear(applicationContext)
                        } else {
                            val disconnectIds = call.argument<List<String>>("disconnectIds").orEmpty()
                            FamilyAlertWorker.configure(applicationContext, url, role, token, disconnectIds)
                            if (role == "parent") FamilyAlertWorker.requestPermission(this)
                        }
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
}
