package com.screenora.app

import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ScheduleWindowTest {
    private val sun = 0
    private val mon = 1
    private val tue = 2
    private val fri = 5
    private val sat = 6

    private fun at(day: Int, hour: Int, minute: Int = 0) = ClockTime(day, hour * 60 + minute)

    private fun window(name: String, start: Int, end: Int, vararg days: Int) =
        ScheduleWindow(name, start * 60, end * 60, days.toSet())

    @Test
    fun `same-day window covers start up to but not including end`() {
        val homework = window("Homework", 17, 19, mon)
        assertNull(homework.minutesLeft(at(mon, 16, 59)))
        assertEquals(120, homework.minutesLeft(at(mon, 17)))
        assertEquals(1, homework.minutesLeft(at(mon, 18, 59)))
        assertNull(homework.minutesLeft(at(mon, 19)))
        assertNull(homework.minutesLeft(at(fri, 18)))
    }

    @Test
    fun `overnight window belongs to the day it starts on`() {
        val night = window("Night", 22, 7, fri)
        assertNull("Friday morning", night.minutesLeft(at(fri, 6)))
        assertEquals(9 * 60, night.minutesLeft(at(fri, 22)))
        assertEquals(60, night.minutesLeft(at(sat, 6)))
        assertNull(night.minutesLeft(at(sat, 7)))
        assertNull("Saturday night", night.minutesLeft(at(sat, 23)))
    }

    @Test
    fun `overnight window wraps from Saturday to Sunday`() {
        assertEquals(60, window("Night", 22, 7, sat).minutesLeft(at(sun, 6)))
    }

    @Test
    fun `window ending at midnight`() {
        val evening = window("Evening", 20, 0, mon)
        assertEquals(1, evening.minutesLeft(at(mon, 23, 59)))
        assertNull(evening.minutesLeft(at(tue, 0)))
    }

    @Test
    fun `an open schedule blocks every app except exempt ones`() {
        val rules = BlockingRules(
            limits = mapOf("com.game" to 0),
            dailyGoal = 0,
            schedules = listOf(window("Short", 17, 18, mon), window("Long", 16, 20, mon)),
        )
        fun decide(app: String, time: ClockTime) =
            BlockReason.decide(rules, emptyMap(), app, setOf("com.dialer"), time)

        assertEquals(BlockReason.Scheduled("com.chat", "Long", 20 * 60), decide("com.chat", at(mon, 17)))
        assertEquals(BlockReason.AppBlocked("com.game"), decide("com.game", at(mon, 17)))
        assertNull(decide("com.dialer", at(mon, 17)))
        assertNull(decide("com.chat", at(mon, 20)))
    }

    @Test
    fun `reads the app's JSON, leaving out paused and unreadable schedules`() {
        val json = """{"dailyGoal": 0, "limits": {}, "schedules": [
            {"id": "1", "name": "Night", "start": "22:30", "end": "07:05", "weekdays": [0, 6], "enabled": true},
            {"id": "2", "name": "Paused", "start": "10:00", "end": "11:00", "weekdays": [0], "enabled": false},
            {"id": "3", "name": "No days", "start": "10:00", "end": "11:00", "weekdays": []},
            {"id": "4", "name": "Broken", "start": "soon", "end": "11:00", "weekdays": [0]}]}"""
        val rules = BlockingRules.fromJson(JSONObject(json))

        val night = ScheduleWindow("Night", 22 * 60 + 30, 7 * 60 + 5, setOf(sun, sat))
        assertEquals(listOf(night), rules.schedules)
        assertTrue("schedules alone keep the blocker running", !rules.isEmpty)
        assertEquals(listOf(night), ScheduleWindow.listFrom(JSONArray(listOf(night.toJson()))))
    }
}
