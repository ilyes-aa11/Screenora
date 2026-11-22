const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const accountManager = require('../orm/account_manager');
const router = express.Router();

router.post('/register', async (req, res) => {
    const { username, email, password } = req.body;
    // check that username has no special characters
    if (!/^[a-zA-Z0-9_ ]+$/.test(username)) {
        res.status(400).json({ message: 'Username must not contain special characters' });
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
    
    // hash the password
    const hashedPassword = await bcrypt.hash(password, 10);
    const result = accountManager.createAccount(username, email, hashedPassword);

    if (result === -1) {
        res.status(500).json({ message: 'Error creating account' });
    }
    if (result >= 0) {
        res.status(201).json({ message: 'Account created successfully' });
    }
});

router.post('/login', async (req, res) => {
    const { email, password, mode } = req.body;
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

    // compare the provided password with the stored hash
    const passwordMatch = await bcrypt.compare(password, account.password_hash);
    if (!passwordMatch) {
        res.status(401).json({ message: 'Incorrect password' });
        return;
    }

    // generate a JWT token
    const token = jwt.sign({ id: account.id, mode: mode }, process.env.JWT_SECRET || 'default_secret',);
    res.status(200).json({ message: 'Login successful', token });
});


module.exports = router;