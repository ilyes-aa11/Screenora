const fs = require('fs');
const mysql = require('mysql2/promise');

var connection;

if(process.env.DATABASE_SSL_CA) { // deployment version of database connection
    connection = mysql.createPool({
        host: process.env.DATABASE_HOST,
        port: process.env.DATABASE_PORT,
        user: process.env.DATABASE_USER,
        password: process.env.DATABASE_PASSWORD,
        database: process.env.DATABASE_NAME,
        ssl: {
            ca: fs.readFileSync(process.env.DATABASE_SSL_CA),
            rejectUnauthorized: true,
        },
        waitForConnections: true,
        connectionLimit: 10,
        queueLimit: 0
    });
}

else { // local version of database connection
    connection = mysql.createPool({
        host: process.env.DATABASE_HOST,
        port: process.env.DATABASE_PORT,
        user: process.env.DATABASE_USER,
        password: process.env.DATABASE_PASSWORD,
        database: process.env.DATABASE_NAME,
        waitForConnections: true,
        connectionLimit: 10,
        queueLimit: 0
    });
}


module.exports = connection;