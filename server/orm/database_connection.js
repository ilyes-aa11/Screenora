const mysql = require('mysql2/promise');

function databaseOptions() {
    const url = process.env.DATABASE_URL;
    if (!url) {
        return {
            host: process.env.DATABASE_HOST,
            user: process.env.DATABASE_USER,
            password: process.env.DATABASE_PASSWORD,
            database: process.env.DATABASE_NAME
        };
    }

    let parsed;
    try {
        parsed = new URL(url);
    } catch {
        throw new Error('DATABASE_URL must be a valid MySQL URL');
    }
    if (parsed.protocol !== 'mysql:') {
        throw new Error('DATABASE_URL must use mysql://');
    }

    const mode = parsed.searchParams.get('ssl-mode') || 'VERIFY_IDENTITY';
    if (!['REQUIRED', 'VERIFY_IDENTITY'].includes(mode)) {
        throw new Error('DATABASE_URL ssl-mode must be REQUIRED or VERIFY_IDENTITY');
    }
    const ca = process.env.DATABASE_SSL_CA;
    return {
        host: parsed.hostname,
        port: parsed.port ? Number(parsed.port) : 3306,
        user: decodeURIComponent(parsed.username),
        password: decodeURIComponent(parsed.password),
        database: decodeURIComponent(parsed.pathname.slice(1)),
        ssl: {
            ca,
            rejectUnauthorized: Boolean(ca) || mode === 'VERIFY_IDENTITY',
            verifyIdentity: Boolean(ca) || mode === 'VERIFY_IDENTITY'
        }
    };
}

const connection = mysql.createPool({
    ...databaseOptions(),
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});

module.exports = connection;
