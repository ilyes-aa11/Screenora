// Validation shared by the parental rule routes that the app calls.

function parseProfileId(raw) {
    if (!/^[1-9][0-9]{0,18}$/.test(String(raw))) return null;
    return Number(raw);
}

// Android package names: letters, digits, dots, underscores.
function isPackageName(value) {
    return typeof value === 'string' && value.length > 0 && value.length <= 255
        && /^[a-zA-Z0-9._]+$/.test(value);
}

// Minutes per day. 0 is allowed: for an app it means blocked, for the daily
// goal it means unlimited (the route clears the row).
function isMinutes(value) {
    return Number.isInteger(value) && value >= 0 && value <= 1440;
}

const TIME_RE = /^([01]\d|2[0-3]):[0-5]\d$/;

// The app's Schedule JSON: { name, start: 'HH:mm', end: 'HH:mm',
// weekdays: [0..6] (0 = Sunday), enabled }. The phone blocks every app while
// one is running. Overnight windows (start > end) are allowed; weekdays are
// the days they start on. Returns an error message, or null when valid.
function scheduleListError(schedules) {
    if (!Array.isArray(schedules) || schedules.length > 50) {
        return 'schedules must be an array of at most 50 items';
    }
    const names = new Set();
    for (const item of schedules) {
        if (item === null || typeof item !== 'object') return 'Each schedule must be an object';
        const { name, start, end, weekdays, enabled } = item;
        if (typeof name !== 'string' || name.trim() === '' || name.trim().length > 100) {
            return 'Each schedule needs a name of at most 100 characters';
        }
        // The database compares labels without case.
        const key = name.trim().toLowerCase();
        if (names.has(key)) return 'Schedule names must be unique';
        names.add(key);
        if (!TIME_RE.test(start) || !TIME_RE.test(end)) return "Times must use the 'HH:mm' format";
        if (start === end) return 'A schedule must start and end at different times';
        if (!Array.isArray(weekdays) || weekdays.length === 0 || weekdays.length > 7
            || !weekdays.every((d) => Number.isInteger(d) && d >= 0 && d <= 6)
            || new Set(weekdays).size !== weekdays.length) {
            return 'weekdays must list between 1 and 7 different days from 0 (Sunday) to 6 (Saturday)';
        }
        if (enabled !== undefined && typeof enabled !== 'boolean') return 'enabled must be a boolean';
    }
    return null;
}

module.exports = { parseProfileId, isPackageName, isMinutes, scheduleListError };
