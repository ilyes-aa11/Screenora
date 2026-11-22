const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

app.use(express.json());

// ROUTERS
app.use('/account', require('./routers/account'));
app.use('/app_limit', require('./routers/app_limit'));
app.use('/scheduled_window', require('./routers/scheduled_window'));

app.listen(port, () => {
    console.log(`Server is running on port ${port}`);
});