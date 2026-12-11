package com.screenora.app

import android.content.Context
import android.util.Log
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

/**
 * On a child phone: fetches the rules the parent set straight from the server
 * and hands them to the blocker, without Flutter running.
 *
 * Flutter saves where to fetch them from ([setSource]: the server URL and the
 * device token) once the child is signed in, and clears it on sign-out
 * ([clearSource]). [PushService] calls [sync] when the server says the rules
 * changed; [BlockerService] calls [syncIfStale] when the screen comes on, in
 * case a push was missed. Network calls block: never call them on the main
 * thread.
 */
object RemoteRules {
    private const val TAG = "ScreenoraRemote"
    private const val PREFS = "screenora_remote"
    private const val KEY_URL = "apiUrl"
    private const val KEY_TOKEN = "deviceToken"
    private const val KEY_CHECKED_AT = "checkedAt"

    /** A screen-on sync runs only if nothing was fetched for this long. */
    private const val STALE_AFTER_MS = 15 * 60_000L

    private const val TIMEOUT_MS = 10_000

    private data class Source(val apiUrl: String, val token: String)

    private class Response(val code: Int, val body: String)

    fun setSource(context: Context, apiUrl: String, token: String) {
        prefs(context).edit()
            .putString(KEY_URL, apiUrl.trimEnd('/'))
            .putString(KEY_TOKEN, token)
            .apply()
    }

    fun clearSource(context: Context) {
        prefs(context).edit().clear().apply()
    }

    /**
     * Fetches the rules and enforces them. Returns whether they were applied.
     * A 401/403 means the parent unlinked this phone: blocking stops.
     */
    fun sync(context: Context): Boolean {
        val source = source(context) ?: return false
        markChecked(context)
        val response = request(source, "GET", "/child/device/rules") ?: return false
        if (response.code == 401 || response.code == 403) {
            unlinked(context, source)
            return false
        }
        if (response.code != 200) {
            Log.w(TAG, "Rules request failed: ${response.code}")
            return false
        }
        val rules = try {
            val json = JSONObject(response.body)
            val limits = json.optJSONObject("limits") ?: JSONObject()
            BlockingRules(
                limits = limits.keys().asSequence().associateWith { limits.getInt(it) },
                dailyGoal = json.optInt("dailyGoal", 0),
            )
        } catch (e: Exception) {
            Log.w(TAG, "Unreadable rules", e)
            return false
        }
        // Signed out (or signed in as someone else) while the request ran.
        if (source(context) != source) return false
        rules.apply(context)
        return true
    }

    /**
     * Checks in (so the parent sees the phone as active) and syncs, unless
     * that was done in the last [STALE_AFTER_MS].
     */
    fun syncIfStale(context: Context) {
        val source = source(context) ?: return
        val checkedAt = prefs(context).getLong(KEY_CHECKED_AT, 0L)
        if (System.currentTimeMillis() - checkedAt < STALE_AFTER_MS) return
        markChecked(context)
        // GET /device/me records the heartbeat (the server throttles it).
        val me = request(source, "GET", "/child/device/me") ?: return
        if (me.code == 401 || me.code == 403) {
            unlinked(context, source)
            return
        }
        sync(context)
    }

    /** Sends a new push token to the server (it changed while Flutter may be closed). */
    fun sendPushToken(context: Context, pushToken: String) {
        val source = source(context) ?: return
        request(source, "PUT", "/child/device/push-token", JSONObject().put("token", pushToken))
    }

    /** The parent unlinked this phone: stop enforcing their rules. */
    private fun unlinked(context: Context, source: Source) {
        if (source(context) != source) return
        Log.i(TAG, "Device unlinked by the parent: blocking stops")
        BlockingRules.clear(context)
        BlockerService.stop(context)
        clearSource(context)
    }

    private fun markChecked(context: Context) {
        prefs(context).edit().putLong(KEY_CHECKED_AT, System.currentTimeMillis()).apply()
    }

    private fun source(context: Context): Source? {
        val prefs = prefs(context)
        val url = prefs.getString(KEY_URL, null) ?: return null
        val token = prefs.getString(KEY_TOKEN, null) ?: return null
        return Source(url, token)
    }

    /** `null` when the server couldn't be reached. */
    private fun request(source: Source, method: String, path: String, body: JSONObject? = null): Response? {
        var connection: HttpURLConnection? = null
        return try {
            connection = (URL(source.apiUrl + path).openConnection() as HttpURLConnection).apply {
                requestMethod = method
                connectTimeout = TIMEOUT_MS
                readTimeout = TIMEOUT_MS
                setRequestProperty("Authorization", "Bearer ${source.token}")
                setRequestProperty("Accept", "application/json")
                if (body != null) {
                    doOutput = true
                    setRequestProperty("Content-Type", "application/json; charset=UTF-8")
                    outputStream.use { it.write(body.toString().toByteArray(Charsets.UTF_8)) }
                }
            }
            val code = connection.responseCode
            val stream = if (code in 200..299) connection.inputStream else connection.errorStream
            val text = stream?.bufferedReader()?.use { it.readText() }.orEmpty()
            Response(code, text)
        } catch (e: Exception) {
            Log.w(TAG, "$method $path failed: ${e.message}")
            null
        } finally {
            connection?.disconnect()
        }
    }

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
}
