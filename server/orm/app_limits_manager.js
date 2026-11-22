const database = require('./database_connection');

class AppLimitsManager {
    async setPersonalAppLimit(userId, packageName, limit) {
        try {
            const [result] = await database.execute(
                'INSERT INTO personal_app_limits (account_id, package_name, limit_minutes) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE limit_minutes = ?',
                [userId, packageName, limit, limit]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error setting app limit:', error);
            return -1;
        }
    }

    async getPersonalAppLimits(userId) {
        try {
            const [rows] = await database.execute(
                'SELECT app_limit_id, package_name, limit_minutes as limit, enabled FROM personal_app_limits WHERE account_id = ?',
                [userId]
            );
            return rows;
        }
        catch (error) {
            console.error('Error getting app limits:', error);
            return -1;
        }
    }

    async deletePersonalAppLimit(userId, appLimitId) {
        try {
            const [result] = await database.execute(
                'DELETE FROM personal_app_limits WHERE account_id = ? AND app_limit_id = ?',
                [userId, appLimitId]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error deleting app limit:', error);
            return -1;
        }
    }

    async setParentalAppLimit(parentId, childId, packageName, limit) {
        try {
            const [result] = await database.execute(
                'SELECT * FROM family_links WHERE parent_id = ? AND child_id = ?',
                [parentId, childId]
            );
            if (result.length === 0) {
                return -2; // Not linked
            }
            const [insertResult] = await database.execute(
                'INSERT INTO parental_app_limits (parent_id, child_id, package_name, limit_minutes) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE parent_id = ?,limit_minutes = ?',
                [parentId, childId, packageName, limit, parentId, limit]
            );
            return insertResult.affectedRows;
        }
        catch (error) {
            console.error('Error setting parental app limit:', error);
            return -1;
        }
    }

    
    async deleteParentalAppLimit(parentId, childId, appLimitId) {
        try {
            const [result] = await database.execute(
                'SELECT * FROM family_links WHERE parent_id = ? AND child_id = ?',
                [parentId, childId]
            );
            if (result.length === 0) {
                return -2; // Not linked
            }
            const [deleteResult] = await database.execute(
                'DELETE FROM parental_app_limits WHERE parent_id = ? AND child_id = ? AND app_limit_id = ?',
                [parentId, childId, appLimitId]
            );
            return deleteResult.affectedRows;
        }
        catch (error) {
            console.error('Error deleting parental app limit:', error);
            return -1;
        }
    }
}