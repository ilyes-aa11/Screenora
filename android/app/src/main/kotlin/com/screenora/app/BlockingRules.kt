package com.screenora.app

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/**
 * The rules the blocker enforces, sent from Flutter and saved so they still
 * apply when Screenora is closed or the phone restarts.
 *
 * [limits] maps package name to daily minutes (`0` = always blocked).
 * [dailyGoal] is the daily screen limit in minutes (`0` = none).
 * [schedules] are the weekly windows during which every app is blocked.
 */
data class BlockingRules(
    val limits: Map<String, Int>,
    val dailyGoal: Int,
    val schedules: List<ScheduleWindow> = emptyList(),
) {

    val isEmpty: Boolean get() = limits.isEmpty() && dailyGoal <= 0 && schedules.isEmpty()

    /** The schedule open at [time]; when several overlap, the one that ends last. */
    fun openSchedule(time: ClockTime): ScheduleWindow? = schedules
        .filter { it.minutesLeft(time) != null }
        .maxByOrNull { it.minutesLeft(time) ?: 0 }

    fun save(context: Context) {
        val json = JSONObject()
            .put(KEY_LIMITS, JSONObject(limits))
            .put(KEY_GOAL, dailyGoal)
            .put(KEY_SCHEDULES, JSONArray(schedules.map { it.toJson() }))
        prefs(context).edit().putString(KEY_RULES, json.toString()).apply()
    }

    /** Saves these rules and starts, refreshes or stops the blocker to match. */
    fun apply(context: Context) {
        save(context)
        if (isEmpty) BlockerService.stop(context) else BlockerService.refresh(context)
    }

    companion object {
        private const val PREFS = "screenora_blocker"
        private const val KEY_RULES = "rules"
        private const val KEY_LIMITS = "limits"
        private const val KEY_GOAL = "dailyGoal"
        private const val KEY_SCHEDULES = "schedules"

        val NONE = BlockingRules(emptyMap(), 0)

        fun load(context: Context): BlockingRules {
            val raw = prefs(context).getString(KEY_RULES, null) ?: return NONE
            return try {
                fromJson(JSONObject(raw))
            } catch (e: Exception) {
                NONE
            }
        }

        /** Reads `{limits, dailyGoal, schedules}`, as saved here and as sent by the server. */
        fun fromJson(json: JSONObject): BlockingRules {
            val limits = json.optJSONObject(KEY_LIMITS) ?: JSONObject()
            return BlockingRules(
                limits = limits.keys().asSequence().associateWith { limits.getInt(it) },
                dailyGoal = json.optInt(KEY_GOAL, 0),
                schedules = ScheduleWindow.listFrom(json.optJSONArray(KEY_SCHEDULES)),
            )
        }

        fun clear(context: Context) {
            prefs(context).edit().remove(KEY_RULES).apply()
        }

        private fun prefs(context: Context) =
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    }
}

/** Why the app on screen should be covered. */
sealed class BlockReason {
    abstract val packageName: String

    /** The app is blocked outright (limit 0). */
    data class AppBlocked(override val packageName: String) : BlockReason()

    /** A schedule is open: every app is blocked until [endMinute] (minutes since midnight). */
    data class Scheduled(
        override val packageName: String,
        val scheduleName: String,
        val endMinute: Int,
    ) : BlockReason()

    /** The app has used up its daily limit. */
    data class AppLimit(
        override val packageName: String,
        val usedMinutes: Int,
        val limitMinutes: Int,
    ) : BlockReason()

    /** Today's total screen time reached the daily limit. */
    data class DailyLimit(
        override val packageName: String,
        val usedMinutes: Int,
        val goalMinutes: Int,
    ) : BlockReason()

    companion object {
        /**
         * Decides whether [foreground] must be covered. Apps in [exempt]
         * (Screenora, the launcher, the dialer…) are never blocked.
         */
        fun decide(
            rules: BlockingRules,
            usageMs: Map<String, Long>,
            foreground: String?,
            exempt: Set<String>,
            time: ClockTime,
        ): BlockReason? {
            if (foreground == null || foreground in exempt) return null
            withoutUsage(rules, foreground, time)?.let { return it }

            val limit = rules.limits[foreground]
            val usedMinutes = toMinutes(usageMs[foreground])
            if (limit != null && usedMinutes >= limit) {
                return AppLimit(foreground, usedMinutes, limit)
            }

            if (rules.dailyGoal > 0) {
                val totalMinutes = toMinutes(usageMs.values.sum())
                if (totalMinutes >= rules.dailyGoal) {
                    return DailyLimit(foreground, totalMinutes, rules.dailyGoal)
                }
            }
            return null
        }

        /** The part of [decide] that doesn't need today's usage: blocked apps and schedules. */
        fun withoutUsage(rules: BlockingRules, foreground: String, time: ClockTime): BlockReason? {
            if (rules.limits[foreground] == 0) return AppBlocked(foreground)
            return rules.openSchedule(time)?.let { Scheduled(foreground, it.name, it.endMinute) }
        }

        private fun toMinutes(ms: Long?): Int = ((ms ?: 0L) / 60_000L).toInt()
    }
}
