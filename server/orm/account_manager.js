const database = require('./database_connection');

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
}

module.exports = new AccountManager();