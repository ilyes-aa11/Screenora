package com.example.screenora

import android.accessibilityservice.AccessibilityService
import android.app.KeyguardManager
import android.os.PowerManager
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.accessibility.AccessibilityEvent
import android.widget.Toast
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URI
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

class ScreenGuard : AccessibilityService() {
    private val handler = Handler(Looper.getMainLooper())
    private var app = ""
    private var entered = 0L
    private var sample = 0L
    private var report = JSONObject()
    private var reportToken: String? = null
    private var warned = mutableSetOf<String>()
    private val enforceLoop = object : Runnable {
        override fun run() {
            enforce()
            handler.postDelayed(this, 2000)
        }
    }
    private val syncLoop = object : Runnable {
        override fun run() {
            sync()
            handler.postDelayed(this, 15000)
        }
    }

    override fun onServiceConnected() {
        handler.removeCallbacksAndMessages(null)
        handler.post(syncLoop)
        handler.post(enforceLoop)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent) {
        val next = event.packageName?.toString() ?: return
        if (next == app || next == "com.android.systemui") return
        app = next
        entered = SystemClock.elapsedRealtime()
        enforce()
    }

    override fun onInterrupt() = Unit

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }

    private fun sync() {
        val prefs = screenoraPrefs()
        val token = prefs.getString("token", null) ?: return
        val url = prefs.getString("url", null) ?: return
        Thread {
            try {
                val measured = measureDevice()
                val measuredAt = SystemClock.elapsedRealtime()
                handler.post {
                    report = measured
                    reportToken = token
                    sample = measuredAt
                    enforce()
                }
                val connection = URI.create("${url}/report").toURL().openConnection() as HttpURLConnection
                try {
                    connection.requestMethod = "PUT"
                    connection.instanceFollowRedirects = false
                    connection.connectTimeout = 4000
                    connection.readTimeout = 4000
                    connection.setRequestProperty("Authorization", "Bearer $token")
                    connection.setRequestProperty("Content-Type", "application/json")
                    connection.doOutput = true
                    connection.outputStream.use { it.write(measured.toString().toByteArray()) }
                    val status = connection.responseCode
                    if (prefs.getString("token", null) == token && status == 401) {
                        prefs.edit().remove("token").remove("policy").apply()
                    } else if (status == 200) {
                        val device = JSONObject(connection.inputStream.bufferedReader().use { it.readText() })
                        val policy = device.getJSONObject("policy").toString()
                        handler.post {
                            if (prefs.getString("token", null) == token) {
                                prefs.cachePolicy(policy)
                                enforce()
                            }
                        }
                    }
                } finally {
                    connection.disconnect()
                }
            } catch (_: Exception) {
                // Cached rules stay active while the server is unreachable.
            }
        }.start()
    }

    private fun enforce() {
        if (!getSystemService(PowerManager::class.java).isInteractive ||
            getSystemService(KeyguardManager::class.java).isKeyguardLocked) return
        val prefs = screenoraPrefs()
        val token = prefs.getString("token", null) ?: return
        if (token != reportToken) return
        val info = report.objects("apps").firstOrNull { it.getString("id") == app } ?: return
        val policy = prefs.getString("policy", null)?.let(::JSONObject) ?: return
        val now = Calendar.getInstance()
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(now.time)
        val weekday = (now.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1
        val minute = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
        fun contains(rule: JSONObject, key: String, value: Any): Boolean {
            val list = rule.optJSONArray(key) ?: return false
            return (0 until list.length()).any { list.get(it) == value }
        }
        fun windowActive(rule: JSONObject, day: Int, time: Int): Boolean {
            val yesterday = if (day == 1) 7 else day - 1
            val start = rule.getInt("start")
            val end = rule.getInt("end")
            return if (start < end) contains(rule, "days", day) && time in start until end
            else (contains(rule, "days", day) && time >= start) ||
                (contains(rule, "days", yesterday) && time < end)
        }
        val windows = policy.objects("windows").filter {
            it.getBoolean("enabled") && contains(it, "apps", app)
        }
        val daily = policy.getJSONObject("limits").optJSONObject(app)
        val applies = daily != null && contains(daily, "days", weekday)
        val usage = report.getBoolean("usage")
        val sameDay = report.getString("date") == today
        val elapsed = if (sameDay) (SystemClock.elapsedRealtime() - maxOf(entered, sample)) / 1000 else 0
        val used = (if (sameDay) info.getInt("seconds") else 0) + elapsed
        val total = (if (sameDay) report.optJSONArray("history")?.optInt(6) ?: 0 else 0) + elapsed
        val bonus = if (policy.optString("bonusDate") == today) policy.getInt("bonus") else 0
        val appBonus = if (policy.optString("bonusDate") == today) policy.optJSONObject("appBonuses")?.optInt(app) ?: 0 else 0
        val left = ((daily?.optInt("minutes") ?: 0) + appBonus) * 60L - used
        val quota = policy.getInt("quota")
        if (policy.getBoolean("paused") || daily?.optBoolean("blocked") == true ||
            windows.any { windowActive(it, weekday, minute) } ||
            (usage && quota > 0 && total >= (quota + bonus) * 60L) ||
            (usage && applies && daily?.optBoolean("lock") == true && left <= 0)) {
            performGlobalAction(GLOBAL_ACTION_HOME)
            Toast.makeText(this, "Screenora · This app is paused", Toast.LENGTH_SHORT).show()
            app = ""
            return
        }
        val warningMinute = (minute + 5) % 1440
        val warningDay = if (minute < 1435) weekday else weekday % 7 + 1
        if ((usage && applies && daily?.optBoolean("warning") == true && left in 1..300) ||
            windows.any { it.getBoolean("warning") && windowActive(it, warningDay, warningMinute) }) {
            if (warned.add("$today:$app")) {
                Toast.makeText(this, "Screenora · About five minutes left", Toast.LENGTH_SHORT).show()
            }
        }
    }
}
