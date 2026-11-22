const express = require('express');
const jwt = require('jsonwebtoken');
const appLimitsManager = require('../orm/app_limits_manager');
const { authenticateToken } = require('../middlewares/authentication');
const router = express.Router();



router.post('/personal', authenticateToken, async (req, res) => {
    // packageName is the string used by android to identify the app, 
    // limit is the number of minutes the app can be used per day
    const { packageName, limit } = req.body;

    const result = await appLimitsManager.setPersonalAppLimit(req.userId, packageName, limit);
    if (result === -1) {
        return res.status(500).json({ message: 'Error setting app limit' });
    }
    res.status(200).json({ message: 'App limit set successfully' });
});

router.get('/personal', authenticateToken, async (req, res) => {
    const result = await appLimitsManager.getPersonalAppLimits(req.userId);
    if (result === -1) {
        return res.status(500).json({ message: 'Error getting app limits' });
    }
    res.status(200).json({ appLimits: result });
});

router.delete('/personal', authenticateToken, async (req, res) => {
    const { appLimitId } = req.body;

    const result = await appLimitsManager.deletePersonalAppLimit(req.userId, appLimitId);
    if (result === -1) {
        return res.status(500).json({ message: 'Error deleting app limit' });
    }
    res.status(200).json({ message: 'App limit deleted successfully' });
});

router.post('/parental', authenticateToken, async (req, res) => {
    // packageName is the string used by android to identify the app, 
    // limit is the number of minutes the app can be used per day
    if (req.mode !== 'parental') {
        return res.status(403).json({ message: 'Forbidden' });
    }
    const { childId, packageName, limit } = req.body;

    const result = await appLimitsManager.setParentalAppLimit(req.userId, childId, packageName, limit);
    if (result === -2) {
        return res.status(400).json({ message: 'Parent and child are not linked' });
    }
    else if (result === -1) {
        return res.status(500).json({ message: 'Error setting app limit' });
    }
    res.status(200).json({ message: 'App limit set successfully' });
});

router.delete('/parental', authenticateToken, async (req, res) => {
    if (req.mode !== 'parental') {
        return res.status(403).json({ message: 'Forbidden' });
    }
    const { childId, appLimitId } = req.body;

    const result = await appLimitsManager.deleteParentalAppLimit(req.userId, childId, appLimitId);
    if (result === -2) {
        return res.status(400).json({ message: 'Parent and child are not linked' });
    }
    else if (result === -1) {
        return res.status(500).json({ message: 'Error deleting app limit' });
    }
    res.status(200).json({ message: 'App limit deleted successfully' });
});

module.exports = router;