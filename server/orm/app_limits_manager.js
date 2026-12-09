const database = require('./database_connection');

class AppLimitsManager {
    async setPersonalAppLimit(userId, packageName, limit) {
        try {
            const [result] = await database.execute(
                'INSERT INTO personal_app_limits (account_id, package_name, limit_minutes) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE limit_minutes = VALUES(limit_minutes)',
                [userId, packageName, limit]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error setting app limit:', error);
            return -1;
        }
    }

    // Removes the rule for one app; returns 0 if there was none.
    async deletePersonalAppLimit(userId, packageName) {
        try {
            const [result] = await database.execute(
                'DELETE FROM personal_app_limits WHERE account_id = ? AND package_name = ?',
                [userId, packageName]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error deleting app limit:', error);
            return -1;
        }
    }

    async setParentalAppLimit(parentId, profileId, packageName, limit) {
        try {
            const [profiles] = await database.execute(
                'SELECT child_id FROM child_profile WHERE profile_id = ? AND parent_id = ? AND child_id IS NOT NULL',
                [profileId, parentId]
            );
            if (profiles.length === 0) {
                return -2; // Profile not owned by parent or not linked to a device
            }

            const [packages] = await database.execute(
                'SELECT package_name FROM child_packages WHERE package_name = ? AND child_id = ?',
                [packageName, profiles[0].child_id]
            );
            if (packages.length === 0) {
                return -3; // Package not linked to child
            }

            const [insertResult] = await database.execute(
                'INSERT INTO parental_app_limits (profile_id, package_name, limit_minutes) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE limit_minutes = VALUES(limit_minutes)',
                [profileId, packageName, limit]
            );
            return insertResult.affectedRows;
        }
        catch (error) {
            console.error('Error setting parental app limit:', error);
            return -1;
        }
    }

    async getParentalAppLimits(parentId, profileId) {
        try {
            const [profiles] = await database.execute(
                'SELECT profile_id FROM child_profile WHERE profile_id = ? AND parent_id = ?',
                [profileId, parentId]
            );
            if (profiles.length === 0) {
                return -2;
            }

            const [rows] = await database.execute(
                'SELECT app_limit_id, package_name, limit_minutes AS `limit`, enabled FROM parental_app_limits WHERE profile_id = ?',
                [profileId]
            );
            return rows;
        }
        catch (error) {
            console.error('Error getting parental app limits:', error);
            return -1;
        }
    }

    // Removes the rule for one app; returns 0 if there was none.
    async deleteParentalAppLimitByPackage(parentId, profileId, packageName) {
        try {
            const [profiles] = await database.execute(
                'SELECT profile_id FROM child_profile WHERE parent_id = ? AND profile_id = ?',
                [parentId, profileId]
            );
            if (profiles.length === 0) {
                return -2;
            }

            const [deleteResult] = await database.execute(
                'DELETE FROM parental_app_limits WHERE profile_id = ? AND package_name = ?',
                [profileId, packageName]
            );
            return deleteResult.affectedRows;
        }
        catch (error) {
            console.error('Error deleting parental app limit:', error);
            return -1;
        }
    }

    async deleteParentalAppLimit(parentId, profileId, appLimitId) {
        try {
            const [profiles] = await database.execute(
                'SELECT profile_id FROM child_profile WHERE parent_id = ? AND profile_id = ?',
                [parentId, profileId]
            );
            if (profiles.length === 0) {
                return -2; // Not linked
            }

            const [deleteResult] = await database.execute(
                'DELETE FROM parental_app_limits WHERE profile_id = ? AND app_limit_id = ?',
                [profileId, appLimitId]
            );
            return deleteResult.affectedRows;
        }
        catch (error) {
            console.error('Error deleting parental app limit:', error);
            return -1;
        }
    }
}

module.exports = new AppLimitsManager();