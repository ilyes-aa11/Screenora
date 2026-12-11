const express = require('express');
const appLimitsManager = require('../orm/app_limits_manager');
const { authenticateToken, authenticateMode } = require('../middlewares/authentication');
const { parseProfileId, isPackageName, isMinutes } = require('../middlewares/rule_validation');
const { notifyChildDevice } = require('../utils/push');
const router = express.Router();



// Used by the app: the account's own limit for one app (0 = blocked).
router.put('/personal/:packageName', authenticateToken, async (req, res) => {
    const { packageName } = req.params;
    const { limit } = req.body || {};
    if (!isPackageName(packageName)) return res.status(400).json({ message: 'Invalid package name' });
    if (!isMinutes(limit)) return res.status(400).json({ message: 'limit must be a whole number of minutes from 0 to 1440' });

    const result = await appLimitsManager.setPersonalAppLimit(req.userId, packageName, limit);
    if (result === -1) {
        return res.status(500).json({ message: 'Error setting app limit' });
    }
    res.status(200).json({ message: 'App limit set successfully' });
});

router.delete('/personal/:packageName', authenticateToken, async (req, res) => {
    const { packageName } = req.params;
    if (!isPackageName(packageName)) return res.status(400).json({ message: 'Invalid package name' });

    const result = await appLimitsManager.deletePersonalAppLimit(req.userId, packageName);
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
    notifyChildDevice(profileId, 'rules_changed');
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

router.delete('/parental', authenticateToken, authenticateMode, async (req, res) => {
    const { profileId, appLimitId } = req.body;

    const result = await appLimitsManager.deleteParentalAppLimit(req.userId, profileId, appLimitId);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    else if (result === -1) {
        return res.status(500).json({ message: 'Error deleting app limit' });
    }
    notifyChildDevice(profileId, 'rules_changed');
    res.status(200).json({ message: 'App limit deleted successfully' });
});

// Package-keyed routes used by the app. limit: minutes per day, 0 = blocked.
// The child's device must be linked and have the app installed (409/400 otherwise).
router.put('/parental/:profileId/:packageName', authenticateToken, authenticateMode, async (req, res) => {
    const profileId = parseProfileId(req.params.profileId);
    const { packageName } = req.params;
    const { limit } = req.body || {};
    if (profileId === null) return res.status(400).json({ message: 'Invalid profile id' });
    if (!isPackageName(packageName)) return res.status(400).json({ message: 'Invalid package name' });
    if (!isMinutes(limit)) return res.status(400).json({ message: 'limit must be a whole number of minutes from 0 to 1440' });

    const result = await appLimitsManager.setParentalAppLimit(req.userId, profileId, packageName, limit);
    if (result === -3) {
        return res.status(400).json({ message: 'Package not linked to child' });
    }
    if (result === -2) {
        return res.status(409).json({ message: 'Child profile not found or no device is linked' });
    }
    if (result === -1) {
        return res.status(500).json({ message: 'Error setting app limit' });
    }
    notifyChildDevice(profileId, 'rules_changed');
    res.status(200).json({ message: 'App limit set successfully' });
});

router.delete('/parental/:profileId/:packageName', authenticateToken, authenticateMode, async (req, res) => {
    const profileId = parseProfileId(req.params.profileId);
    const { packageName } = req.params;
    if (profileId === null) return res.status(400).json({ message: 'Invalid profile id' });
    if (!isPackageName(packageName)) return res.status(400).json({ message: 'Invalid package name' });

    const result = await appLimitsManager.deleteParentalAppLimitByPackage(req.userId, profileId, packageName);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result === -1) {
        return res.status(500).json({ message: 'Error deleting app limit' });
    }
    notifyChildDevice(profileId, 'rules_changed');
    res.status(200).json({ message: 'App limit removed', removed: result > 0 });
});

module.exports = router;