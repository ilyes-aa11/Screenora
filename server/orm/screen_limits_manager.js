const database = require('./database_connection');

class ScreenLimitsManager {
    async setPersonalScreenLimit(userId, limit) {
        try {
            const [result] = await database.execute(
                'INSERT INTO personal_screen_limits (account_id, limit_minutes) VALUES (?, ?) ON DUPLICATE KEY UPDATE limit_minutes = VALUES(limit_minutes)',
                [userId, limit]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error setting personal screen limit:', error);
            return -1;
        }
    }

    // Removes the daily goal (unlimited); returns 0 if there was none.
    async clearPersonalScreenLimit(userId) {
        try {
            const [result] = await database.execute(
                'DELETE FROM personal_screen_limits WHERE account_id = ?',
                [userId]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error clearing personal screen limit:', error);
            return -1;
        }
    }

    async setParentalScreenLimit(parentId, profileId, limit) {
        try {
            const [profiles] = await database.execute(
                'SELECT profile_id FROM child_profile WHERE parent_id = ? AND profile_id = ?',
                [parentId, profileId]
            );
            if (profiles.length === 0) {
                return -2; // Not linked
            }

            const [insertResult] = await database.execute(
                'INSERT INTO parental_screen_limits (profile_id, limit_minutes) VALUES (?, ?) ON DUPLICATE KEY UPDATE limit_minutes = VALUES(limit_minutes)',
                [profileId, limit]
            );
            return insertResult.affectedRows;
        }
        catch (error) {
            console.error('Error setting parental screen limit:', error);
            return -1;
        }
    }

    async getParentalScreenLimit(parentId, profileId) {
        try {
            const [profiles] = await database.execute(
                'SELECT profile_id FROM child_profile WHERE parent_id = ? AND profile_id = ?',
                [parentId, profileId]
            );
            if (profiles.length === 0) {
                return -2;
            }

            const [rows] = await database.execute(
                'SELECT screen_limit_id, limit_minutes AS `limit`, enabled FROM parental_screen_limits WHERE profile_id = ?',
                [profileId]
            );
            return rows[0];
        }
        catch (error) {
            console.error('Error getting parental screen limit:', error);
            return -1;
        }
    }

    // Removes the daily goal (unlimited); returns 0 if there was none.
    async clearParentalScreenLimit(parentId, profileId) {
        try {
            const [profiles] = await database.execute(
                'SELECT profile_id FROM child_profile WHERE parent_id = ? AND profile_id = ?',
                [parentId, profileId]
            );
            if (profiles.length === 0) {
                return -2;
            }

            const [deleteResult] = await database.execute(
                'DELETE FROM parental_screen_limits WHERE profile_id = ?',
                [profileId]
            );
            return deleteResult.affectedRows;
        }
        catch (error) {
            console.error('Error clearing parental screen limit:', error);
            return -1;
        }
    }

    async deleteParentalScreenLimit(parentId, profileId, screenLimitId) {
        try {
            const [profiles] = await database.execute(
                'SELECT profile_id FROM child_profile WHERE parent_id = ? AND profile_id = ?',
                [parentId, profileId]
            );
            if (profiles.length === 0) {
                return -2; // Not linked
            }

            const [deleteResult] = await database.execute(
                'DELETE FROM parental_screen_limits WHERE profile_id = ? AND screen_limit_id = ?',
                [profileId, screenLimitId]
            );
            return deleteResult.affectedRows;
        }
        catch (error) {
            console.error('Error deleting parental screen limit:', error);
            return -1;
        }
    }
}

module.exports = new ScreenLimitsManager();