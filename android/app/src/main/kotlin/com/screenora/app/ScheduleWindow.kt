package com.screenora.app

import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/** A moment on the phone's clock: [weekday] 0 = Monday … 6 = Sunday, [minute] since midnight. */
data class ClockTime(val weekday: Int, val minute: Int) {
    companion object {
        fun now(): ClockTime = Calendar.getInstance().let {
            ClockTime(
                // Calendar counts from Sunday = 1.
                weekday = (it.get(Calendar.DAY_OF_WEEK) + 5) % 7,
                minute = it.get(Calendar.HOUR_OF_DAY) * 60 + it.get(Calendar.MINUTE),
            )
        }
    }
}

/**
 * A weekly window during which every app is blocked, like when the daily
 * screen limit is reached.
 *
 * It covers [startMinute] up to, not including, [endMinute]. With a start
 * later than its end it runs past midnight; [weekdays] (0 = Monday) are the
 * days it *starts* on, so a Friday 22:00–07:00 window ends on Saturday morning.
 */
data class ScheduleWindow(
    val name: String,
    val startMinute: Int,
    val endMinute: Int,
    val weekdays: Set<Int>,
) {
    /** Minutes until the window closes, or `null` when it isn't open at [time]. */
    fun minutesLeft(time: ClockTime): Int? {
        val (day, minute) = time
        val yesterday = (day + 6) % 7
        return when {
            startMinute < endMinute ->
                if (day in weekdays && minute in startMinute until endMinute) endMinute - minute else null
            startMinute == endMinute -> null
            day in weekdays && minute >= startMinute -> DAY_MINUTES - minute + endMinute
            yesterday in weekdays && minute < endMinute -> endMinute - minute
            else -> null
        }
    }

    fun toJson(): JSONObject = JSONObject()
        .put("name", name)
        .put("start", formatTime(startMinute))
        .put("end", formatTime(endMinute))
        .put("weekdays", JSONArray(weekdays.sorted()))

    companion object {
        private const val DAY_MINUTES = 24 * 60

        /**
         * Reads the app's Schedule JSON (the same shape comes from Flutter and
         * from the server). Paused and unreadable ones are left out.
         */
        fun listFrom(json: JSONArray?): List<ScheduleWindow> {
            if (json == null) return emptyList()
            return (0 until json.length()).mapNotNull { index ->
                json.optJSONObject(index)
                    ?.takeIf { it.optBoolean("enabled", true) }
                    ?.let { runCatching { from(it) }.getOrNull() }
            }
        }

        private fun from(json: JSONObject): ScheduleWindow? {
            val days = json.getJSONArray("weekdays")
            return ScheduleWindow(
                name = json.optString("name"),
                startMinute = parseTime(json.getString("start")),
                endMinute = parseTime(json.getString("end")),
                weekdays = (0 until days.length()).map { days.getInt(it) }.toSet(),
            ).takeIf { it.weekdays.isNotEmpty() && it.startMinute != it.endMinute }
        }

        /** `"22:30"` → `1350`. */
        private fun parseTime(value: String): Int {
            val (hours, minutes) = value.split(':').map { it.toInt() }
            return hours * 60 + minutes
        }

        private fun formatTime(minute: Int): String =
            "${(minute / 60).toString().padStart(2, '0')}:${(minute % 60).toString().padStart(2, '0')}"
    }
}
