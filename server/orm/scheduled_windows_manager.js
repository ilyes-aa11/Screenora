const database = require('./database_connection');

class ScheduledWindowsManager {
    // weekdays is an array of booleans representing the days of the week in which the start of the window is active, starting with Sunday to Saturday.
    //  For example, [true, false, true, false, false, false, false] means the window is active on Sunday and Tuesday.
    async setPersonalScheduledWindow(userId, label, startTime, endTime, weekdays) {
        try {
            let mask = 0;
            for (let i = 0; i < weekdays.length; i++) {
                if (weekdays[i]) {
                    mask |= (1 << i);
                }
            }
            const [result] = await database.execute(
                'INSERT INTO personal_scheduled_windows (account_id, label, start_time, end_time, days_of_week) VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE start_time = ?, end_time = ?, days_of_week = ?',
                [userId, label, startTime, endTime, mask, startTime, endTime, mask]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error setting personal scheduled window:', error);
            return -1;
        }
    }

    async getPersonalScheduledWindows(userId) {
        try {
            const [rows] = await database.execute(
                'SELECT window_id, label, start_time, end_time, days_of_week, enabled FROM personal_scheduled_windows WHERE account_id = ?',
                [userId]
            );
            return rows;
        }
        catch (error) {
            console.error('Error getting personal scheduled windows:', error);
            return -1;
        }
    }

    async deletePersonalScheduledWindow(userId, windowId) {
        try {
            const [result] = await database.execute(
                'DELETE FROM personal_scheduled_windows WHERE account_id = ? AND window_id = ?',
                [userId, windowId]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error deleting personal scheduled window:', error);
            return -1;
        }
    }
}