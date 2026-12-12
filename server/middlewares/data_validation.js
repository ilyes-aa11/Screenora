function ValidateSignUpBody(req, res, next) {
    const { username, email, password } = req.body;
    // the username is the user's full name: letters (any script) and spaces only
    if (typeof username !== 'string' || !/^[\p{L}\p{M} ]+$/u.test(username) || username.trim().length < 4) {
        res.status(400).json({ message: 'Full name can only contain letters and spaces' });
        return;
    }
    // check that email is valid
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        res.status(400).json({ message: 'Email is not valid' });
        return;
    }
    // check that password is at least 8 characters long
    if (password.length < 8) {
        res.status(400).json({ message: 'Password must be at least 8 characters long' });
        return;
    }
    next();
}

function ValidateScheduledWindowBody(req, res, next) {
    const { label, startTime, endTime, weekdays } = req.body;

    if (!label || !startTime || !endTime || !weekdays) {
        return res.status(400).json({ message: "Missing required fields 'label', 'startTime', 'endTime', and 'weekdays'" });
    }

    const timeRe = /^([01]\d|2[0-3]):[0-5]\d$/;

    if (!timeRe.test(startTime) || !timeRe.test(endTime)) {
        return res.status(400).json({ message: "Invalid time format. Use 'HH:mm' format." });
    }

    // startTime > endTime is an overnight window.
    if (startTime === endTime) {
        return res.status(400).json({ message: "Invalid time range. 'startTime' and 'endTime' must be different." });
    }

    if (!Array.isArray(weekdays) || weekdays.length !== 7 || !weekdays.every(day => typeof day === 'boolean')) {
        return res.status(400).json({ message: "Invalid weekdays format. Use an array of 7 booleans." });
    }

    next();
}

module.exports = { ValidateSignUpBody, ValidateScheduledWindowBody };