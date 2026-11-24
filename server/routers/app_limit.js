const express = require('express');
const appLimitsManager = require('../orm/app_limits_manager');
const { authenticateToken, authenticateMode } = require('../middlewares/authentication');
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

router.get('/personal/:packageName', authenticateToken, async (req, res) => {
    const result = await appLimitsManager.getPersonalAppLimits(req.userId, req.params.packageName);
    if (result === -1) {
        return res.status(500).json({ message: 'Error getting app limits' });
    }
    if (!result) {
        return res.status(404).json({ message: 'App limit not found' });
    }
    res.status(200).json({ appLimits: result });
});

router.delete('/personal/:appLimitId', authenticateToken, async (req, res) => {
    const { appLimitId } = req.params;

    const result = await appLimitsManager.deletePersonalAppLimit(req.userId, appLimitId);
    if (result === -1) {
        return res.status(500).json({ message: 'Error deleting app limit' });
    }
    res.status(200).json({ message: 'App limit deleted successfully' });
});

router.post('/parental', authenticateToken, authenticateMode, async (req, res) => {
    // packageName is the string used by android to identify the app, 
    // limit is the number of minutes the app can be used per day
    const { profileId, packageName, limit } = req.body;

    const result = await appLimitsManager.setParentalAppLimit(req.userId, profileId, packageName, limit);
    if (result === -3) {
        return res.status(400).json({ message: 'Package not linked to child' });
    }
    else if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    else if (result === -1) {
        return res.status(500).json({ message: 'Error setting app limit' });
    }
    res.status(200).json({ message: 'App limit set successfully' });
});

router.get('/parental/:profileId', authenticateToken, authenticateMode, async (req, res) => {
    const result = await appLimitsManager.getParentalAppLimits(req.userId, req.params.profileId);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result === -1) {
        return res.status(500).json({ message: 'Error getting parental app limits' });
    }
    res.status(200).json({ parentalAppLimits: result });
});

router.delete('/parental', authenticateToken, async (req, res) => {
    if (req.mode !== 'parental') {
        return res.status(403).json({ message: 'Forbidden' });
    }
    const { profileId, appLimitId } = req.body;

    const result = await appLimitsManager.deleteParentalAppLimit(req.userId, profileId, appLimitId);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    else if (result === -1) {
        return res.status(500).json({ message: 'Error deleting app limit' });
    }
    res.status(200).json({ message: 'App limit deleted successfully' });
});

module.exports = router;