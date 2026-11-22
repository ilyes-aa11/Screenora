package com.example.screenora

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "screenora/device").setMethodCallHandler { call, result ->
            val prefs = screenoraPrefs()
            when (call.method) {
                "session" -> result.success(prefs.getString("token", null).takeIf {
                    prefs.getString("url", null) == call.arguments
                })
                "configure" -> {
                    val token = call.argument<String>("token")
                    val url = call.argument<String>("url")
                    val editor = prefs.edit()
                    if (token != prefs.getString("token", null)) editor.remove("policy")
                    editor.putString("token", token).putString("url", url).apply()
                    result.success(null)
                }
                "policy" -> {
                    prefs.cachePolicy(call.arguments as String)
                    result.success(null)
                }
                "report" -> {
                    Thread {
                        try {
                            val report = measureDevice()
                            runOnUiThread { result.success(report.toString()) }
                        } catch (error: Exception) {
                            runOnUiThread { result.error("report", error.message, null) }
                        }
                    }.start()
                }
                "shareCode" -> {
                    val message = "Open Screenora, select Child and enter this pairing code: ${call.arguments}"
                    val send = Intent(Intent.ACTION_SEND)
                        .setType("text/plain")
                        .putExtra(Intent.EXTRA_TEXT, message)
                    startActivity(Intent.createChooser(send, "Share Screenora pairing code"))
                    result.success(null)
                }
                "usageSettings" -> {
                    startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                    result.success(null)
                }
                "guardSettings" -> {
                    startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
