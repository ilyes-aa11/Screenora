require('dotenv').config();
const express = require('express');
const app = express();
const port = process.env.PORT;

app.use(express.json());

// ROUTERS
app.use('/account', require('./routers/account'));
app.use('/app_limit', require('./routers/app_limit'));
app.use('/screen_limit', require('./routers/screen_limit'));
app.use('/scheduled_window', require('./routers/scheduled_window'));
app.use('/child', require('./routers/child'));

app.listen(port, '0.0.0.0', () => {
    console.log(`Server is running on port ${port}`);
});