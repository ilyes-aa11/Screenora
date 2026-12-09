package com.screenora.app

import android.Manifest
import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.os.Build
import android.os.Process
import android.provider.Settings
import java.io.ByteArrayOutputStream
import java.util.Calendar

class ScreenTimeHelper(private val context: Context) {

    fun getInstalledApps(): List<Map<String, String>> {
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val packageManager = context.packageManager
        val apps = packageManager.queryIntentActivities(intent, 0)

        return apps
            .map { resolveInfo ->
                val applicationInfo = resolveInfo.activityInfo.applicationInfo
                mapOf(
                    "appId" to applicationInfo.packageName,
                    "name" to packageManager.getApplicationLabel(applicationInfo).toString(),
                    "category" to appCategory(applicationInfo),
                )
            }
            .distinctBy { it["appId"] }
            .filter { it["appId"] != context.packageName } // don't track Screenora itself
            .sortedBy { it["name"]?.lowercase() }
    }

    /** Installed apps plus today's foreground time for each, as "usageMs". */
    fun getInstalledAppsWithUsage(): List<Map<String, Any>> {
        val usage = getTodayUsageByApp()
        return getInstalledApps().map { app ->
            app + ("usageMs" to (usage[app["appId"]] ?: 0L))
        }
    }

    /**
     * The app's launcher icon as a square PNG, or null if the package isn't installed.
     * Adaptive icons are drawn with their full background layer.
     */
    fun getAppIcon(packageName: String, sizePx: Int = ICON_SIZE_PX): ByteArray? {
        val drawable = try {
            context.packageManager.getApplicationIcon(packageName)
        } catch (e: PackageManager.NameNotFoundException) {
            return null
        }
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        drawable.mutate().apply {
            setBounds(0, 0, sizePx, sizePx)
            draw(Canvas(bitmap))
        }
        return try {
            ByteArrayOutputStream().use { out ->
                bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
                out.toByteArray()
            }
        } finally {
            bitmap.recycle()
        }
    }

    /** Whether Screenora may draw the block screen over other apps. */
    fun canDrawOverlays(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(context)

    fun hasUsagePermission(): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName
            )
        }
        return if (mode == AppOpsManager.MODE_DEFAULT) {
            context.checkCallingOrSelfPermission(Manifest.permission.PACKAGE_USAGE_STATS) ==
                PackageManager.PERMISSION_GRANTED
        } else {
            mode == AppOpsManager.MODE_ALLOWED
        }
    }

    /** Total app foreground time since local midnight, in milliseconds. */
    fun getTodayScreenTime(): Long = getTodayUsageByApp().values.sum()

    /** Per-app foreground time since local midnight, in milliseconds. */
    fun getTodayUsageByApp(): Map<String, Long> = usageSnapshot().totals

    /** Today's per-app totals plus the app on screen right now, if any. */
    data class UsageSnapshot(val totals: Map<String, Long>, val foregroundPackage: String?)

    fun usageSnapshot(): UsageSnapshot {
        val now = System.currentTimeMillis()
        val midnight = startOfDay(0)
        // Start earlier to catch apps that were already open at midnight
        val scan = scanForeground(midnight - LOOKBACK_MS, now)

        val totals = mutableMapOf<String, Long>()
        for (session in scan.sessions) {
            val duration = overlap(session, midnight, now)
            if (duration > 0) totals[session.pkg] = (totals[session.pkg] ?: 0L) + duration
        }
        val launcher = launcherPackage()
        launcher?.let { totals.remove(it) }
        return UsageSnapshot(totals, scan.foreground?.takeIf { it != launcher })
    }

    /**
     * The app that came to the front last between [from] and [to], or null if
     * none did. Reads only that window of events, so it's cheap enough to call
     * several times a second.
     */
    fun latestForeground(from: Long, to: Long): String? {
        val manager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val events = manager.queryEvents(from, to)
        val event = UsageEvents.Event()
        var latest: String? = null
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.eventType == UsageEvents.Event.ACTIVITY_RESUMED) latest = event.packageName
        }
        return latest
    }

    /**
     * Total foreground time for each of the last [days] days, oldest first and
     * ending with today, in milliseconds.
     *
     * Counts the same apps as today's total in the app (launchable apps, minus
     * Screenora and the home screen). A day is `null` when it ended before the
     * oldest usage event Android still keeps, so missing history isn't shown as 0.
     */
    fun getDailyScreenTime(days: Int): List<Long?> {
        if (days <= 0) return emptyList()
        val now = System.currentTimeMillis()
        // dayStarts[i] is the start of day i; one extra entry ends the last day
        val dayStarts = (days - 1 downTo -1).map { startOfDay(-it) }
        val scan = scanForeground(dayStarts.first() - LOOKBACK_MS, now)

        val counted = getInstalledApps().mapNotNull { it["appId"] }.toMutableSet()
        launcherPackage()?.let { counted.remove(it) }

        return (0 until days).map { i ->
            val dayStart = dayStarts[i]
            val dayEnd = minOf(dayStarts[i + 1], now)
            val firstEvent = scan.firstEventAt
            if (firstEvent == null || dayEnd <= firstEvent) {
                null
            } else {
                scan.sessions
                    .filter { it.pkg in counted }
                    .sumOf { overlap(it, dayStart, dayEnd) }
            }
        }
    }

    /** One stretch of time an app was on screen. */
    private data class ForegroundSession(val pkg: String, val start: Long, val end: Long)

    private class ForegroundScan(
        val sessions: List<ForegroundSession>,
        /** The app on screen right now, if any (may be the launcher). */
        val foreground: String?,
        /** Timestamp of the oldest event returned, or null if there were none. */
        val firstEventAt: Long?,
    )

    /** Rebuilds foreground sessions from the usage events between [from] and [now]. */
    private fun scanForeground(from: Long, now: Long): ForegroundScan {
        val manager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val sessions = mutableListOf<ForegroundSession>()
        val activeScreens = mutableMapOf<String, MutableSet<String>>()
        val startTimes = mutableMapOf<String, Long>()
        var firstEventAt: Long? = null

        fun closeSession(pkg: String, end: Long) {
            val start = startTimes.remove(pkg) ?: return
            if (end > start) sessions.add(ForegroundSession(pkg, start, end))
        }

        fun closeAll(end: Long) {
            startTimes.keys.toList().forEach { closeSession(it, end) }
            activeScreens.clear()
        }

        val events = manager.queryEvents(from, now)
        val event = UsageEvents.Event()

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (firstEventAt == null) firstEventAt = event.timeStamp
            val pkg = event.packageName
            val screen = event.className ?: ""

            when (event.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED -> {
                    activeScreens.getOrPut(pkg) { mutableSetOf() }.add(screen)
                    startTimes.getOrPut(pkg) { event.timeStamp }
                }
                UsageEvents.Event.ACTIVITY_PAUSED,
                UsageEvents.Event.ACTIVITY_STOPPED -> {
                    val screens = activeScreens[pkg]
                    screens?.remove(screen)
                    if (screens.isNullOrEmpty()) closeSession(pkg, event.timeStamp)
                }
                UsageEvents.Event.SCREEN_NON_INTERACTIVE,
                UsageEvents.Event.DEVICE_SHUTDOWN -> closeAll(event.timeStamp)
                UsageEvents.Event.DEVICE_STARTUP -> {
                    // Unclosed sessions from before a crash can't be trusted
                    startTimes.clear()
                    activeScreens.clear()
                }
            }
        }

        // The app still open with the latest start is the one on screen.
        val foreground = startTimes.maxByOrNull { it.value }?.key
        closeAll(now) // apps still open right now
        return ForegroundScan(sessions, foreground, firstEventAt)
    }

    /** How much of [session] falls between [from] and [to]. */
    private fun overlap(session: ForegroundSession, from: Long, to: Long): Long =
        maxOf(0L, minOf(session.end, to) - maxOf(session.start, from))

    /** Local midnight [offsetDays] from today (negative = past). */
    private fun startOfDay(offsetDays: Int): Long = Calendar.getInstance().apply {
        set(Calendar.HOUR_OF_DAY, 0)
        set(Calendar.MINUTE, 0)
        set(Calendar.SECOND, 0)
        set(Calendar.MILLISECOND, 0)
        add(Calendar.DAY_OF_MONTH, offsetDays)
    }.timeInMillis

    /** The home screen app, or null if none is set. */
    fun launcherPackage(): String? {
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        return context.packageManager
            .resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY)
            ?.activityInfo?.packageName
    }

    private fun appCategory(applicationInfo: ApplicationInfo): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return "Other"

        return when (applicationInfo.category) {
            ApplicationInfo.CATEGORY_GAME -> "Games"
            ApplicationInfo.CATEGORY_AUDIO -> "Music"
            ApplicationInfo.CATEGORY_VIDEO -> "Video"
            ApplicationInfo.CATEGORY_IMAGE -> "Photography"
            ApplicationInfo.CATEGORY_SOCIAL -> "Social"
            ApplicationInfo.CATEGORY_NEWS -> "News"
            ApplicationInfo.CATEGORY_MAPS -> "Maps"
            ApplicationInfo.CATEGORY_PRODUCTIVITY -> "Productivity"
            else -> "Other"
        }
    }

    private companion object {
        /** 48dp at xxxhdpi, sharp enough for every badge size in the UI. */
        const val ICON_SIZE_PX = 192

        /** How far before a range to read events, to catch apps already open. */
        const val LOOKBACK_MS = 12 * 60 * 60 * 1000L
    }
}
