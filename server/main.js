require('dotenv').config();
const express = require('express');
const app = express();
const port = process.env.PORT;

// Every token is signed with this; refuse to start with a guessable default.
if (!process.env.JWT_SECRET) {
    console.error('JWT_SECRET is not set (see server/.env)');
    process.exit(1);
}

app.use(express.json());

// ROUTERS
app.use('/account', require('./routers/account'));
app.use('/app_limit', require('./routers/app_limit'));
app.use('/screen_limit', require('./routers/screen_limit'));
app.use('/scheduled_window', require('./routers/scheduled_window'));
app.use('/child', require('./routers/child'));

// HEALTH CHECK ROUTE
app.get('/health-check', (req, res) => res.status(200).send('ok'));

app.listen(port, '0.0.0.0', () => {
    console.log(`Server is running on port ${port}`);
});