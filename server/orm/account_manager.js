const database = require('./database_connection');
const { scheduleFromRow } = require('../utils/rule_format');

class AccountManager {
    async createAccount(username, email, passwordHash) {
        try {
            const [result] = await database.execute(
                'INSERT INTO account (email, display_name, password_hash) VALUES (?, ?, ?)',
                [email, username, passwordHash]
            );
            return result.insertId;
        }
        catch (error) {
            console.error('Error creating account:', error);
            return -1;
        }
    }

    // A Google account has no password; Google already verified the email.
    async createGoogleAccount(name, email, googleSub) {
        try {
            const [result] = await database.execute(
                'INSERT INTO account (email, display_name, password_hash, google_sub, email_verified) VALUES (?, ?, NULL, ?, 1)',
                [email, name, googleSub]
            );
            return result.insertId;
        }
        catch (error) {
            console.error('Error creating Google account:', error);
            return -1;
        }
    }

    // Links Google to an existing (password) account with the same email.
    async linkGoogleAccount(accountId, googleSub) {
        try {
            const [result] = await database.execute(
                'UPDATE account SET google_sub = ?, email_verified = 1 WHERE account_id = ? AND google_sub IS NULL',
                [googleSub, accountId]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error linking Google account:', error);
            return -1;
        }
    }

    async getAccountByGoogleSub(googleSub) {
        try {
            const [rows] = await database.execute(
                'SELECT * FROM account WHERE google_sub = ?',
                [googleSub]
            );
            return rows[0];
        }
        catch (error) {
            console.error('Error fetching account by Google id:', error);
            return null;
        }
    }

    async deleteAccount(accountId) {
        try {
            const [result] = await database.execute(
                'DELETE FROM account WHERE account_id = ?',
                [accountId]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error deleting account:', error);
            return -1;
        }
    }

    async getAccountByEmail(email) {
        try {
            const [rows] = await database.execute(
                'SELECT * FROM account WHERE email = ?',
                [email]
            );
            return rows[0];
        }
        catch (error) {
            console.error('Error fetching account by email:', error);
            return null;
        }
    }

    async getAccountById(accountId) {
        try {
            const [rows] = await database.execute(
                'SELECT * FROM account WHERE account_id = ?',
                [accountId]
            );
            return rows[0];
        }
        catch (error) {
            console.error('Error fetching account by ID:', error);
            return null;
        }
    }

    async getAccountModeByEmail(email) {
        try {
            const [rows] = await database.execute(
                'SELECT parental_mode_enabled FROM account WHERE email = ?',
                [email]
            );
            return rows[0] ? rows[0].parental_mode_enabled : null;
        }
        catch (error) {
            console.error('Error fetching account mode by email:', error);
            return null;
        }
    }

    async updateAccountMode(accountId, mode) {
        try {
            const [result] = await database.execute(
                'UPDATE account SET parental_mode_enabled = ? WHERE account_id = ?',
                [mode === 'parental' ? 1 : 0, accountId]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error updating account mode:', error);
            return -1;
        }
    }

    async updateAccountPassword(accountId, newPasswordHash) {
        try {
            const [result] = await database.execute(
                'UPDATE account SET password_hash = ? WHERE account_id = ?',
                [newPasswordHash, accountId]
            );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error updating account password:', error);
            return -1;
        }
    }

    // The account's own rules in the app's shapes: dailyGoal 0 = unlimited,
    // limits { packageName: minutes } with 0 = blocked, schedules like the
    // app's Schedule JSON. Disabled limits are left out. Returns -1 on error.
    async getPersonalRules(userId) {
        try {
            const [goals] = await database.execute(
                'SELECT limit_minutes FROM personal_screen_limits WHERE account_id = ? AND enabled = 1',
                [userId]
            );
            const [limits] = await database.execute(
                'SELECT package_name, limit_minutes FROM personal_app_limits WHERE account_id = ? AND enabled = 1',
                [userId]
            );
            const [windows] = await database.execute(
                `SELECT window_id, label, start_time, end_time, days_of_week, enabled
                   FROM personal_scheduled_windows WHERE account_id = ? ORDER BY window_id`,
                [userId]
            );
            return {
                dailyGoal: goals.length > 0 ? goals[0].limit_minutes : 0,
                limits: Object.fromEntries(limits.map((row) => [row.package_name, row.limit_minutes])),
                schedules: windows.map(scheduleFromRow),
            };
        }
        catch (error) {
            console.error('Error getting personal rules:', error);
            return -1;
        }
    }

    // Push tokens of the phones this account is signed in on (FCM). A token
    // belongs to one phone, so saving it under another account moves it.
    async savePushToken(accountId, token) {
        try {
            await database.execute(
                `INSERT INTO account_push_token (token, account_id) VALUES (?, ?)
                 ON DUPLICATE KEY UPDATE account_id = VALUES(account_id), updated_at = NOW()`,
                [token, accountId]
            );
            return 0;
        }
        catch (error) {
            console.error('Error saving push token:', error);
            return -1;
        }
    }

    // Removes a token; with accountId, only if it belongs to that account.
    async deletePushToken(token, accountId) {
        try {
            const [result] = accountId === undefined
                ? await database.execute('DELETE FROM account_push_token WHERE token = ?', [token])
                : await database.execute(
                    'DELETE FROM account_push_token WHERE token = ? AND account_id = ?',
                    [token, accountId]
                );
            return result.affectedRows;
        }
        catch (error) {
            console.error('Error deleting push token:', error);
            return -1;
        }
    }

    // Returns [] on error: a missed push is not worth failing a request for.
    async getPushTokens(accountId) {
        try {
            const [rows] = await database.execute(
                'SELECT token FROM account_push_token WHERE account_id = ?',
                [accountId]
            );
            return rows.map((row) => row.token);
        }
        catch (error) {
            console.error('Error loading push tokens:', error);
            return [];
        }
    }
}

module.exports = new AccountManager();