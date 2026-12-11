const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const accountManager = require('../orm/account_manager');
const { authenticateToken } = require('../middlewares/authentication');
const { ValidateSignUpBody } = require('../middlewares/data_validation');
const { rateLimit } = require('../middlewares/rate_limit');
const { googleConfigured, verifyGoogleIdToken } = require('../utils/google_auth');
const { isPushToken } = require('../utils/push');
const router = express.Router();

const googleRateLimit = rateLimit({ windowMs: 15 * 60 * 1000, max: 30 });

// The token the app keeps for an adult account; the mode is part of it.
function accountToken(account) {
    const mode = account['parental_mode_enabled'] ? 'parental' : 'personal';
    return jwt.sign({ id: account['account_id'], mode }, process.env.JWT_SECRET);
}

router.post('/register', ValidateSignUpBody, async (req, res) => {
    const { username, email, password } = req.body;

    // check if an account with the provided email already exists
    const existingAccount = await accountManager.getAccountByEmail(email);
    if (existingAccount) {
        return res.status(409).json({ message: 'An account with this email already exists' });
    }

    if (existingAccount === null) {
        return res.status(500).json({ message: 'Error checking existing account please try again later' });
    }

    // hash the password
    const hashedPassword = await bcrypt.hash(password, 10);
    const result = await accountManager.createAccount(username, email, hashedPassword);

    if (result === -1) {
        return res.status(500).json({ message: 'Error creating account' });
    }
    if (result >= 0) {
        const account = await accountManager.getAccountByEmail(email);
        if (account === undefined) {
            return res.status(404).json({ message: 'Account not found after creation' });
        }
        if (account === null) {
            return res.status(500).json({ message: 'Error fetching account after creation please try again later' });
        }
        const mode = account['parental_mode_enabled'] ? true:false;
        const token = jwt.sign({ id: account['account_id'], mode: (mode ? 'parental' : 'personal') }, process.env.JWT_SECRET);
        res.status(201).json({ message: 'Account created successfully', token });
    }
});

router.post('/login', async (req, res) => {
    const { email, password } = req.body;
    // check that email is valid
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        res.status(400).json({ message: 'Email is not valid' });
        return;
    }
    
    const account = await accountManager.getAccountByEmail(email);
    if (account === undefined) {
        res.status(404).json({ message: 'No account with the provided email exists' });
        return;
    }

    if (account === null) {
        res.status(500).json({ message: 'Error fetching account please try again later' });
        return;
    }

    if (typeof password !== 'string' || !password) {
        res.status(400).json({ message: "Missing required field 'password'" });
        return;
    }
    // Created with Google and no password set yet.
    if (!account.password_hash) {
        res.status(401).json({ message: 'This account uses Google sign-in. Continue with Google instead.' });
        return;
    }

    // compare the provided password with the stored hash
    const passwordMatch = await bcrypt.compare(password, account.password_hash);
    if (!passwordMatch) {
        res.status(401).json({ message: 'Incorrect password' });
        return;
    }

    // generate a JWT token
    const mode = account['parental_mode_enabled'] ? true:false;
    const token = jwt.sign({ id: account.account_id, mode: ( mode ? 'parental' : 'personal' ) }, process.env.JWT_SECRET,);
    const name = account['display_name'];
    res.status(200).json({ message: 'Login successful', token, mode, name, hasPassword: true });
});

// "Continue with Google": signs in, links Google to an existing account with
// the same (Google-verified) email, or creates a password-less account.
router.post('/google', googleRateLimit, async (req, res) => {
    if (!googleConfigured()) {
        return res.status(503).json({ message: 'Google sign-in is not set up on this server' });
    }
    const google = await verifyGoogleIdToken((req.body || {}).idToken);
    if (!google) {
        return res.status(401).json({ message: 'Google sign-in failed, please try again' });
    }

    let account = await accountManager.getAccountByGoogleSub(google.sub);
    if (account === null) {
        return res.status(500).json({ message: 'Error fetching account please try again later' });
    }

    if (account === undefined) {
        const existing = await accountManager.getAccountByEmail(google.email);
        if (existing === null) {
            return res.status(500).json({ message: 'Error fetching account please try again later' });
        }
        if (existing) {
            if (existing.google_sub) {
                return res.status(409).json({ message: 'This email is linked to a different Google account' });
            }
            if (await accountManager.linkGoogleAccount(existing.account_id, google.sub) !== 1) {
                return res.status(500).json({ message: 'Error linking Google account' });
            }
        }
        else if (await accountManager.createGoogleAccount(google.name, google.email, google.sub) === -1) {
            return res.status(500).json({ message: 'Error creating account' });
        }
        account = await accountManager.getAccountByGoogleSub(google.sub);
        if (!account) {
            return res.status(500).json({ message: 'Error fetching account please try again later' });
        }
    }

    res.status(200).json({
        message: 'Login successful',
        token: accountToken(account),
        mode: account['parental_mode_enabled'] ? true : false,
        name: account['display_name'] || google.name || account['email'],
        email: account['email'],
        hasPassword: Boolean(account['password_hash']),
    });
});

router.put('/update-password', authenticateToken, async (req, res) => {
    const { oldPassword, newPassword } = req.body ?? {};

    // bcrypt throws on non-string input, so validate before using it
    if (typeof newPassword !== 'string' || !newPassword) {
        res.status(400).json({ message: "Missing required field 'newPassword'" });
        return;
    }
    // same rule as sign-up (ValidateSignUpBody)
    if (newPassword.length < 8) {
        res.status(400).json({ message: 'Password must be at least 8 characters long' });
        return;
    }

    // fetch the account using the userId from the token
    const account = await accountManager.getAccountById(req.userId);
    if (account === undefined) {
        res.status(404).json({ message: 'Account not found' });
        return;
    }

    if (account === null) {
        res.status(500).json({ message: 'Error fetching account please try again later' });
        return;
    }

    // An account created with Google has no password yet: this sets the
    // first one. Otherwise the current password is required.
    if (account.password_hash) {
        if (typeof oldPassword !== 'string' || !oldPassword) {
            res.status(400).json({ message: "Missing required field 'oldPassword'" });
            return;
        }
        const passwordMatch = await bcrypt.compare(oldPassword, account.password_hash);
        if (!passwordMatch) {
            res.status(401).json({ message: 'Incorrect old password' });
            return;
        }
    }

    // hash the new password and update it in the database
    const hashedNewPassword = await bcrypt.hash(newPassword, 10);
    const result = await accountManager.updateAccountPassword(req.userId, hashedNewPassword);
    if (result === -1) {
        res.status(500).json({ message: 'Error updating password' });
        return;
    }
    else if (result === 0) {
        res.status(404).json({ message: 'Account not found' });
        return;
    }

    res.status(200).json({ message: 'Password updated successfully' });
});

router.put('/update-mode', authenticateToken, async (req, res) => {
    const { mode } = req.body;
    if (mode !== 'personal' && mode !== 'parental') {
        res.status(400).json({ message: 'Mode must be either "personal" or "parental"' });
        return;
    }

    const result = await accountManager.updateAccountMode(req.userId, mode);
    if (result === -1) {
        return res.status(500).json({ message: 'Error updating account mode' });
    }
    else if (result === 0) {
        return res.status(404).json({ message: 'Account not found' });
    }
    const token = jwt.sign({ id: req.userId, mode: mode }, process.env.JWT_SECRET);
    res.status(200).json({ token });
});

// The phone's push (FCM) token, so the server can tell the app when a child
// links or reports its apps. Sent after every sign-in and when it changes;
// removed at sign-out.
router.put('/push-token', authenticateToken, async (req, res) => {
    const { token } = req.body || {};
    if (!isPushToken(token)) {
        return res.status(400).json({ message: 'Invalid push token' });
    }
    if (await accountManager.savePushToken(req.userId, token) === -1) {
        return res.status(500).json({ message: 'Error saving push token' });
    }
    res.status(200).json({ message: 'Push token saved' });
});

router.delete('/push-token', authenticateToken, async (req, res) => {
    const { token } = req.body || {};
    if (!isPushToken(token)) {
        return res.status(400).json({ message: 'Invalid push token' });
    }
    if (await accountManager.deletePushToken(token, req.userId) === -1) {
        return res.status(500).json({ message: 'Error removing push token' });
    }
    res.status(200).json({ message: 'Push token removed' });
});

// Confirmed with the password, or for an account without one, with a fresh
// Google ID token (`idToken`) of the linked Google user.
// The account's own rules (daily goal, app limits, schedules) in the app's
// JSON shapes, so a reinstalled or second phone can restore them.
router.get('/rules', authenticateToken, async (req, res) => {
    const rules = await accountManager.getPersonalRules(req.userId);
    if (rules === -1) {
        return res.status(500).json({ message: 'Error getting rules' });
    }
    res.status(200).json(rules);
});

router.delete('/delete', authenticateToken, async (req, res) => {
    const { password, idToken } = req.body || {};

    const account = await accountManager.getAccountById(req.userId);
    if (account === undefined) {
        res.status(404).json({ message: 'Account not found' });
        return;
    }

    if (account === null) {
        res.status(500).json({ message: 'Error fetching account please try again later' });
        return;
    }

    if (account.password_hash) {
        if (typeof password !== 'string' || !password) {
            res.status(400).json({ message: "Missing required field 'password'" });
            return;
        }
        // compare the provided password with the stored hash
        const passwordMatch = await bcrypt.compare(password, account.password_hash);
        if (!passwordMatch) {
            res.status(401).json({ message: 'Incorrect password' });
            return;
        }
    }
    else {
        const google = googleConfigured() ? await verifyGoogleIdToken(idToken) : null;
        if (!google || google.sub !== account.google_sub) {
            res.status(401).json({ message: 'Sign in with the Google account of this profile to delete it' });
            return;
        }
    }

    const result = await accountManager.deleteAccount(req.userId);
    if (result === -1) {
        res.status(500).json({ message: 'Error deleting account' });
        return;
    }
    else if (result === 0) {
        res.status(404).json({ message: 'Account not found' });
        return;
    }

    res.status(200).json({ message: 'Account deleted successfully' });
});


module.exports = router;