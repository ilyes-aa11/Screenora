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
}

module.exports = AccountManager();