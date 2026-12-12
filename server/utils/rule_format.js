// Conversions between the rule tables and the app's JSON shapes, shared by
// the parental (child_operations_manager) and personal (account_manager) rules.

// Bit i of days_of_week is weekday i, with 0 = Sunday ... 6 = Saturday (the
// app's numbering), so Sun=1 ... Sat=64 as documented in the schema.
function maskToWeekdays(mask) {
    const days = [];
    for (let day = 0; day < 7; day++) {
        if (mask & (1 << day)) days.push(day);
    }
    return days;
}

function weekdaysToMask(weekdays) {
    return weekdays.reduce((bits, day) => bits | (1 << day), 0);
}

// MySQL TIME comes back as 'HH:MM:SS'; the app uses 'HH:mm'.
function shortTime(value) {
    return String(value).slice(0, 5);
}

// A *_scheduled_windows row as the app's Schedule JSON.
function scheduleFromRow(row) {
    return {
        id: String(row.window_id),
        name: row.label,
        start: shortTime(row.start_time),
        end: shortTime(row.end_time),
        weekdays: maskToWeekdays(row.days_of_week),
        enabled: row.enabled === 1,
    };
}

module.exports = { maskToWeekdays, weekdaysToMask, shortTime, scheduleFromRow };
