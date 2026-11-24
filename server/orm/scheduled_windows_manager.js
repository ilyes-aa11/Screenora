const database = require('./database_connection');

class ScheduledWindowsManager {
    // weekdays is Sunday-first; the schema uses Mon=1 through Sun=64.
    getWeekdaysMask(weekdays) {
        let mask = 0;
        for (let i = 0; i < weekdays.length; i++) {
            if (weekdays[i]) {
                mask |= i === 0 ? 64 : (1 << (i - 1));
            }
        }
        return mask;
    }

    async setPersonalScheduledWindow(userId, label, startTime, endTime, weekdays) {
        try {
            const mask = this.getWeekdaysMask(weekdays);
            const [result] = await database.execute(
                'INSERT INTO personal_scheduled_windows (account_id, label, start_time, end_time, days_of_week) VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE start_time = ?, end_time = ?, days_of_week = ?',
                [userId, label, startTime, endTime, mask, startTime, endTime, mask]
            );
            return result.affectedRows;
        } catch (error) {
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

    async setParentalScheduledWindow(parentId, profileId, label, startTime, endTime, weekdays) {
        try {
            const [profiles] = await database.execute(
                'SELECT profile_id FROM child_profile WHERE parent_id = ? AND profile_id = ?',
                [parentId, profileId]
            );
            if (profiles.length === 0) {
                return -2; // Not linked
            }

            const mask = this.getWeekdaysMask(weekdays);
            const [insertResult] = await database.execute(
                'INSERT INTO parental_scheduled_windows (profile_id, label, start_time, end_time, days_of_week) VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE start_time = VALUES(start_time), end_time = VALUES(end_time), days_of_week = VALUES(days_of_week)',
                [profileId, label, startTime, endTime, mask]
            );
            return insertResult.affectedRows;
        }
        catch (error) {
            console.error('Error setting parental scheduled window:', error);
            return -1;
        }
    }

    async getParentalScheduledWindows(parentId, profileId) {
        try {
            const [profiles] = await database.execute(
                'SELECT profile_id FROM child_profile WHERE parent_id = ? AND profile_id = ?',
                [parentId, profileId]
            );
            if (profiles.length === 0) {
                return -2; // Not linked
            }

            const [rows] = await database.execute(
                'SELECT window_id, label, start_time, end_time, days_of_week, enabled FROM parental_scheduled_windows WHERE profile_id = ?',
                [profileId]
            );
            return rows;
        }
        catch (error) {
            console.error('Error getting parental scheduled windows:', error);
            return -1;
        }
    }

    async deleteParentalScheduledWindow(parentId, profileId, windowId) {
        try {
            const [profiles] = await database.execute(
                'SELECT profile_id FROM child_profile WHERE parent_id = ? AND profile_id = ?',
                [parentId, profileId]
            );
            if (profiles.length === 0) {
                return -2; // Not linked
            }

            const [deleteResult] = await database.execute(
                'DELETE FROM parental_scheduled_windows WHERE profile_id = ? AND window_id = ?',
                [profileId, windowId]
            );
            return deleteResult.affectedRows;
        }
        catch (error) {
            console.error('Error deleting parental scheduled window:', error);
            return -1;
        }
    }
}

module.exports = new ScheduledWindowsManager();