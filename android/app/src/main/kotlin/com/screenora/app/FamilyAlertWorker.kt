package com.screenora.app

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import androidx.work.workDataOf
import org.json.JSONObject
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest
import java.util.concurrent.TimeUnit

/** Checks the family API even when the activity is closed. */
class FamilyAlertWorker(
    context: Context,
    parameters: WorkerParameters,
) : Worker(context, parameters) {
    private val prefs = preferences(context)

    override fun doWork(): Result {
        val token = prefs.getString("token", null) ?: return Result.success()
        val baseUrl = prefs.getString("url", null) ?: return Result.success()
        val role = prefs.getString("role", null)
        val day = inputData.getString("day")
        if (day != null && (role != "child" || inputData.getString("session") != fingerprint(token))) {
            return Result.success()
        }
        val path = when {
            day != null -> "/child/device/limit-events"
            role == "child" -> "/child/device/me"
            role == "parent" -> "/child/alerts"
            else -> return Result.success()
        }
        return try {
            val connection = URL(baseUrl + path).openConnection() as HttpURLConnection
            try {
                connection.instanceFollowRedirects = false
                connection.connectTimeout = 15_000
                connection.readTimeout = 15_000
                connection.setRequestProperty("Authorization", "Bearer " + token)
                if (day != null) {
                    connection.requestMethod = "POST"
                    connection.doOutput = true
                    connection.setRequestProperty("Content-Type", "application/json")
                    val body = JSONObject().put("usageDay", day)
                        .put("packageName", inputData.getString("packageName").orEmpty())
                    connection.outputStream.use { it.write(body.toString().toByteArray(Charsets.UTF_8)) }
                }
                when (val status = connection.responseCode) {
                    in 200..299 -> {
                        if (role == "parent" && !isStopped) {
                            val body = connection.inputStream.bufferedReader().use { it.readText() }
                            notifyParent(token, JSONObject(body))
                        }
                        Result.success()
                    }
                    408, 429, in 500..599 -> Result.retry()
                    401, 403 -> {
                        if (prefs.getString("token", null) == token) clear(applicationContext)
                        Result.success()
                    }
                    else -> Result.failure(workDataOf("status" to status))
                }
            } finally {
                connection.disconnect()
            }
        } catch (_: IOException) {
            Result.retry()
        } catch (_: org.json.JSONException) {
            Log.w("FamilyAlertWorker", "Family API returned invalid alert data")
            Result.retry()
        }
    }

    private fun notifyParent(token: String, payload: JSONObject) {
        val context = applicationContext
        val manager = context.getSystemService(NotificationManager::class.java)
        if (!manager.areNotificationsEnabled() || prefs.getString("token", null) != token) return
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(NotificationChannel(
                CHANNEL, context.getString(R.string.family_alert_channel), NotificationManager.IMPORTANCE_DEFAULT,
            ))
            if (manager.getNotificationChannel(CHANNEL).importance == NotificationManager.IMPORTANCE_NONE) return
        }
        val openApp = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        fun post(key: String, body: String) {
            if (prefs.getString("token", null) != token || isStopped) return
            @Suppress("DEPRECATION")
            val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, CHANNEL)
                else Notification.Builder(context)
            manager.notify(key, 0, builder
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentTitle(context.getString(R.string.family_alert_channel))
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setContentIntent(openApp)
                .setVisibility(Notification.VISIBILITY_PRIVATE)
                .setAutoCancel(true)
                .build())
        }

        val limits = payload.getJSONArray("limits")
        val lastLimitId = prefs.getLong("lastLimitId", 0)
        var newestLimitId = lastLimitId
        for (i in limits.length() - 1 downTo 0) {
            val item = limits.getJSONObject(i)
            val id = item.getString("id").toLong()
            if (id <= lastLimitId) continue
            val child = item.getString("childName")
            val body = if (item.isNull("appName")) context.getString(R.string.family_alert_daily, child)
                else context.getString(R.string.family_alert_app, child, item.getString("appName"))
            post("family-alert-limit-" + id, body)
            newestLimitId = maxOf(newestLimitId, id)
        }

        val inactive = payload.getJSONArray("inactiveDevices")
        val enabled = prefs.getStringSet("disconnectIds", emptySet()).orEmpty()
        val previouslyInactive = prefs.getStringSet("notifiedInactive", emptySet()).orEmpty()
        val currentlyInactive = mutableSetOf<String>()
        for (i in 0 until inactive.length()) {
            val item = inactive.getJSONObject(i)
            val id = item.getString("profileId")
            if (id !in enabled) continue
            val key = id + ":" + item.getString("lastSeen")
            currentlyInactive.add(key)
            if (key !in previouslyInactive) {
                post("family-alert-inactive-" + id, context.getString(
                    R.string.family_alert_inactive, item.getString("childName"),
                ))
            }
        }
        if (prefs.getString("token", null) == token && !isStopped) {
            prefs.edit().putLong("lastLimitId", newestLimitId)
                .putStringSet("notifiedInactive", currentlyInactive).apply()
        }
    }

    companion object {
        private const val PREFS = "screenora_family_notifications"
        private const val WORK = "screenora-family-alerts"
        private const val EVENT = "screenora-child-limit-event"
        private const val CHANNEL = "screenora_family_alerts"
        private val network = Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build()

        private fun preferences(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

        fun configure(context: Context, url: String, role: String, token: String, disconnectIds: List<String>) {
            val prefs = preferences(context)
            if (prefs.getString("role", null) != role || prefs.getString("token", null) != token ||
                prefs.getString("url", null) != url.trimEnd('/')) {
                clear(context)
            }
            prefs.edit().putString("url", url.trimEnd('/')).putString("role", role)
                .putString("token", token).putStringSet("disconnectIds", disconnectIds.toSet()).apply()
            val work = PeriodicWorkRequestBuilder<FamilyAlertWorker>(15, TimeUnit.MINUTES)
                .setConstraints(network).build()
            WorkManager.getInstance(context).enqueueUniquePeriodicWork(WORK, ExistingPeriodicWorkPolicy.KEEP, work)
        }

        fun requestPermission(activity: MainActivity) {
            if (Build.VERSION.SDK_INT < 33 ||
                activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) return
            val prefs = activity.getSharedPreferences("screenora_notification_permission", Context.MODE_PRIVATE)
            if (prefs.getBoolean("requested", false)) return
            prefs.edit().putBoolean("requested", true).apply()
            activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 103)
        }

        fun clear(context: Context) {
            val prefs = preferences(context)
            if (!prefs.contains("token")) return
            prefs.edit().clear().apply()
            val manager = context.getSystemService(NotificationManager::class.java)
            for (notification in manager.activeNotifications) {
                if (notification.tag?.startsWith("family-alert-") == true) {
                    manager.cancel(notification.tag, notification.id)
                }
            }
            val work = WorkManager.getInstance(context)
            work.cancelUniqueWork(WORK)
            work.cancelAllWorkByTag(EVENT)
        }

        fun reportLimit(context: Context, day: String, packageName: String): Boolean {
            val prefs = preferences(context)
            if (prefs.getString("role", null) != "child") return false
            val token = prefs.getString("token", null) ?: return false
            val session = fingerprint(token)
            val event = OneTimeWorkRequestBuilder<FamilyAlertWorker>()
                .setConstraints(network)
                .setInputData(workDataOf("day" to day, "packageName" to packageName, "session" to session))
                .addTag(EVENT)
                .build()
            WorkManager.getInstance(context).enqueueUniqueWork(
                "$EVENT/$session/$day/$packageName", ExistingWorkPolicy.KEEP, event,
            )
            return true
        }

        private fun fingerprint(token: String): String = MessageDigest.getInstance("SHA-256")
            .digest(token.toByteArray(Charsets.UTF_8)).joinToString("") { "%02x".format(it) }
    }
}
