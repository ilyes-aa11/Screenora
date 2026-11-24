const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const accountManager = require('../orm/account_manager');
const { authenticateToken } = require('../middlewares/authentication');
const { ValidateSignUpBody } = require('../middlewares/data_validation');
const router = express.Router();

router.post('/register', ValidateSignUpBody, async (req, res) => {
    const { username, email, password } = req.body;
    // hash the password
    const hashedPassword = await bcrypt.hash(password, 10);
    const result = await accountManager.createAccount(username, email, hashedPassword);

    if (result === -1) {
        return res.status(500).json({ message: 'Error creating account' });
    }
    if (result >= 0) {
        res.status(201).json({ message: 'Account created successfully' });
    }
});

router.post('/login', async (req, res) => {
    const { email, password } = req.body;
    // check that email is valid
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        res.status(400).json({ message: 'Email is not valid' });
        return;
    }
    // check that mode is either "personal" or "parental"
    if (mode !== 'personal' && mode !== 'parental') {
        res.status(400).json({ message: 'Mode must be either "personal" or "parental"' });
        return;
    }
    
    const account = await accountManager.getAccountByEmail(email);
    if (!account) {
        res.status(404).json({ message: 'No account with the provided email exists' });
        return;
    }

    let mode = await accountManager.getAccountModeByEmail(email);
    mode = mode === 1 ? 'parental' : 'personal';

    // compare the provided password with the stored hash
    const passwordMatch = await bcrypt.compare(password, account.password_hash);
    if (!passwordMatch) {
        res.status(401).json({ message: 'Incorrect password' });
        return;
    }

    // generate a JWT token
    const token = jwt.sign({ id: account.account_id, mode: mode }, process.env.JWT_SECRET || 'default_secret',);
    res.status(200).json({ message: 'Login successful', token });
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
    const token = jwt.sign({ id: req.userId, mode: mode }, process.env.JWT_SECRET || 'default_secret');
    res.status(200).json({ message: 'Account mode updated successfully', token });
});


module.exports = router;