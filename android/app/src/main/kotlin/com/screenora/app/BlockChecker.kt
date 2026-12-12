package com.screenora.app

import java.util.Calendar

/**
 * Decides, several times a second, whether the app on screen must be covered,
 * without replaying a whole day of usage events each time.
 *
 * - The app on screen comes from the last few seconds of usage events
 *   ([ScreenTimeHelper.latestForeground]), which is cheap.
 * - Today's totals come from a full [ScreenTimeHelper.usageSnapshot], reused
 *   for up to [SNAPSHOT_MAX_AGE_MS] and topped up with the time the app on
 *   screen has stayed there since. Totals only grow during a day, so a cached
 *   snapshot that already says "block" is right straight away; one that says
 *   "allow" is re-read whenever a different app comes to the front.
 *
 * Not thread-safe: [BlockerService] only calls it from its worker thread.
 */
class BlockChecker(private val helper: ScreenTimeHelper) {

    /** The app on screen ([foreground], may be the launcher) and why to cover it, if at all. */
    data class Result(val foreground: String?, val reason: BlockReason?)

    private var snapshot: ScreenTimeHelper.UsageSnapshot? = null
    private var snapshotAt = 0L
    private var snapshotDay = -1

    private var foreground: String? = null
    private var foregroundKnown = false
    private var polledAt = 0L

    /** Forgets the app on screen, e.g. after the screen turned off. */
    fun reset() {
        foregroundKnown = false
    }

    fun check(rules: BlockingRules, exempt: Set<String>): Result {
        val now = System.currentTimeMillis()
        val previous = foreground
        var refreshed = false

        if (!foregroundKnown || now - polledAt > MAX_POLL_GAP_MS) {
            refreshSnapshot(now)
            refreshed = true
            foreground = snapshot?.foregroundPackage
            foregroundKnown = true
        } else {
            // Overlap the previous poll so events logged a bit late aren't missed.
            val window = (now - polledAt) + POLL_OVERLAP_MS
            helper.latestForeground(now - window, now)?.let { foreground = it }
        }
        polledAt = now

        val fg = foreground
        if (fg == null || fg in exempt) return Result(fg, null)
        val time = ClockTime.now()
        BlockReason.withoutUsage(rules, fg, time)?.let { return Result(fg, it) }
        if (rules.limits[fg] == null && rules.dailyGoal <= 0) return Result(fg, null) // no rule applies

        if (!refreshed && isStale(now)) {
            refreshSnapshot(now)
            refreshed = true
        }
        var reason = BlockReason.decide(rules, estimatedTotals(fg, now), fg, exempt, time)
        if (reason == null && fg != previous && !refreshed) {
            // A different app came up and the cache says it's fine: make sure.
            refreshSnapshot(now)
            reason = BlockReason.decide(rules, estimatedTotals(fg, now), fg, exempt, time)
        }
        return Result(fg, reason)
    }

    private fun isStale(now: Long): Boolean =
        snapshot == null || now - snapshotAt > SNAPSHOT_MAX_AGE_MS || today() != snapshotDay

    private fun refreshSnapshot(now: Long) {
        snapshot = helper.usageSnapshot()
        snapshotAt = now
        snapshotDay = today()
    }

    /**
     * Today's totals from the cached snapshot, plus the time [fg] has been on
     * screen since it was taken (if it was already on screen then).
     */
    private fun estimatedTotals(fg: String, now: Long): Map<String, Long> {
        val snap = snapshot ?: return emptyMap()
        if (snap.foregroundPackage != fg) return snap.totals
        val since = (now - snapshotAt).coerceAtLeast(0L)
        return snap.totals + (fg to ((snap.totals[fg] ?: 0L) + since))
    }

    private fun today(): Int = Calendar.getInstance().let {
        it.get(Calendar.YEAR) * 1000 + it.get(Calendar.DAY_OF_YEAR)
    }

    private companion object {
        /** How long a full usage snapshot is reused before it's read again. */
        const val SNAPSHOT_MAX_AGE_MS = 30_000L

        /** Extra time read before each poll, for events logged slightly late. */
        const val POLL_OVERLAP_MS = 2_000L

        /** After a gap this long between polls, start over from a full snapshot. */
        const val MAX_POLL_GAP_MS = 60_000L
    }
}
