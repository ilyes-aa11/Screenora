const database = require('./database_connection');
const { weekdaysToMask } = require('../utils/rule_format');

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

    // Replaces all of the account's own windows in one transaction. Each item
    // is the app's Schedule JSON (weekdays 0 = Monday ... 6 = Sunday).
    async replacePersonalScheduledWindows(userId, schedules) {
        let connection;
        try {
            connection = await database.getConnection();
            await connection.beginTransaction();
            await connection.execute(
                'DELETE FROM personal_scheduled_windows WHERE account_id = ?',
                [userId]
            );
            for (const item of schedules) {
                await connection.execute(
                    `INSERT INTO personal_scheduled_windows
                       (account_id, label, start_time, end_time, days_of_week, enabled)
                     VALUES (?, ?, ?, ?, ?, ?)`,
                    [userId, item.name.trim(), item.start, item.end, weekdaysToMask(item.weekdays), item.enabled === false ? 0 : 1]
                );
            }
            await connection.commit();
            return schedules.length;
        }
        catch (error) {
            console.error('Error replacing personal scheduled windows:', error);
            if (connection) await connection.rollback().catch(() => {});
            return -1;
        }
        finally {
            if (connection) connection.release();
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

    // Replaces all of a profile's windows in one transaction. Each item is the
    // app's Schedule JSON (weekdays 0 = Monday ... 6 = Sunday).
    async replaceParentalScheduledWindows(parentId, profileId, schedules) {
        let connection;
        try {
            connection = await database.getConnection();
            await connection.beginTransaction();

            const [profiles] = await connection.execute(
                'SELECT profile_id FROM child_profile WHERE parent_id = ? AND profile_id = ? FOR UPDATE',
                [parentId, profileId]
            );
            if (profiles.length === 0) {
                await connection.rollback();
                return -2;
            }

            await connection.execute(
                'DELETE FROM parental_scheduled_windows WHERE profile_id = ?',
                [profileId]
            );
            for (const item of schedules) {
                const mask = weekdaysToMask(item.weekdays);
                await connection.execute(
                    `INSERT INTO parental_scheduled_windows
                       (profile_id, label, start_time, end_time, days_of_week, enabled)
                     VALUES (?, ?, ?, ?, ?, ?)`,
                    [profileId, item.name.trim(), item.start, item.end, mask, item.enabled === false ? 0 : 1]
                );
            }

            await connection.commit();
            return schedules.length;
        }
        catch (error) {
            console.error('Error replacing parental scheduled windows:', error);
            if (connection) await connection.rollback().catch(() => {});
            return -1;
        }
        finally {
            if (connection) connection.release();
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