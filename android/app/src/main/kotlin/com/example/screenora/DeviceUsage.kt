package com.example.screenora

import android.accessibilityservice.AccessibilityServiceInfo
import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.os.Process
import android.telecom.TelecomManager
import android.view.accessibility.AccessibilityManager
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

internal fun Context.screenoraPrefs() = getSharedPreferences("screenora", Context.MODE_PRIVATE)
internal fun SharedPreferences.cachePolicy(value: String) {
    val current = getString("policy", null)?.let(::JSONObject)
    if (current == null || JSONObject(value).optInt("revision") >= current.optInt("revision")) {
        edit().putString("policy", value).apply()
    }
}

internal fun JSONObject.objects(key: String): List<JSONObject> {
    val array = optJSONArray(key) ?: return emptyList()
    return (0 until array.length()).map { array.getJSONObject(it) }
}

internal fun Context.measureDevice(): JSONObject {
    val launch = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
    val launcher = packageManager.resolveActivity(
        Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME), PackageManager.MATCH_DEFAULT_ONLY
    )?.activityInfo?.packageName
    val dialer = getSystemService(TelecomManager::class.java)?.defaultDialerPackage
    val apps = packageManager.queryIntentActivities(launch, 0)
        .filter { it.activityInfo.packageName !in listOf(packageName, launcher, dialer, "com.android.settings") }
        .distinctBy { it.activityInfo.packageName }
        .filter { it.activityInfo.packageName.contains('.') }
        .take(500)
        .associate {
            val id = it.activityInfo.packageName
            val name = it.loadLabel(packageManager).toString().trim().take(60).ifEmpty { id.take(60) }
            id to (name to it.activityInfo.applicationInfo.category)
        }

    val ops = getSystemService(AppOpsManager::class.java)
    @Suppress("DEPRECATION")
    val usage = ops.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName) == AppOpsManager.MODE_ALLOWED
    val accessibility = getSystemService(AccessibilityManager::class.java)
    val guard = accessibility.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_ALL_MASK)
        .any { it.resolveInfo.serviceInfo.name == ScreenGuard::class.java.name }

    val now = Calendar.getInstance()
    val midnight = (now.clone() as Calendar).apply {
        set(Calendar.HOUR_OF_DAY, 0)
        set(Calendar.MINUTE, 0)
        set(Calendar.SECOND, 0)
        set(Calendar.MILLISECOND, 0)
    }
    val boundaries = (-6..0).map { offset ->
        (midnight.clone() as Calendar).apply { add(Calendar.DATE, offset) }.timeInMillis
    } + now.timeInMillis
    val history = LongArray(7)
    val today = mutableMapOf<String, Long>()
    if (usage) {
        val stats = getSystemService(UsageStatsManager::class.java)
        val events = stats.queryEvents(boundaries.first() - 86_400_000, now.timeInMillis)
        val event = UsageEvents.Event()
        var app: String? = null
        var since = boundaries.first()
        fun record(end: Long) {
            val id = app ?: return
            if (id !in apps) return
            for (day in history.indices) {
                val elapsed = minOf(end, boundaries[day + 1]) - maxOf(since, boundaries[day])
                if (elapsed <= 0) continue
                history[day] += elapsed
                if (day == 6) today[id] = (today[id] ?: 0) + elapsed
            }
        }
        while (events?.hasNextEvent() == true && events.getNextEvent(event)) {
            when (event.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED -> {
                    record(event.timeStamp)
                    app = event.packageName
                    since = event.timeStamp
                }
                UsageEvents.Event.ACTIVITY_PAUSED,
                UsageEvents.Event.ACTIVITY_STOPPED -> if (event.packageName == app) {
                    record(event.timeStamp)
                    app = null
                }
                UsageEvents.Event.SCREEN_NON_INTERACTIVE, UsageEvents.Event.DEVICE_SHUTDOWN -> {
                    record(event.timeStamp)
                    app = null
                }
            }
        }
        record(now.timeInMillis)
    }
    return JSONObject()
        .put("apps", JSONArray(apps.map { (id, details) ->
            JSONObject().put("id", id).put("name", details.first).put("category", details.second).put("seconds", ((today[id] ?: 0) / 1000).coerceAtMost(86400))
        }))
        .put("history", JSONArray(history.map { (it / 1000).coerceAtMost(86400) }))
        .put("date", SimpleDateFormat("yyyy-MM-dd", Locale.US).format(now.time))
        .put("weekday", (now.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1)
        .put("minute", now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE))
        .put("usage", usage)
        .put("guard", guard)
}
