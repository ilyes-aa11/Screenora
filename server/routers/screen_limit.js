const express = require('express');
const screenLimitsManager = require('../orm/screen_limits_manager');
const { authenticateToken, authenticateMode } = require('../middlewares/authentication');
const { parseProfileId, isMinutes } = require('../middlewares/rule_validation');
const { notifyChildDevice } = require('../utils/push');
const router = express.Router();

// Used by the app: the account's own daily goal (0 = unlimited, clears it).
router.put('/personal', authenticateToken, async (req, res) => {
    const { limit } = req.body || {};
    if (!isMinutes(limit)) return res.status(400).json({ message: 'limit must be a whole number of minutes from 0 to 1440' });

    const result = limit === 0
        ? await screenLimitsManager.clearPersonalScreenLimit(req.userId)
        : await screenLimitsManager.setPersonalScreenLimit(req.userId, limit);
    if (result === -1) {
        return res.status(500).json({ message: 'Error saving daily goal' });
    }
    res.status(200).json({ message: 'Daily goal saved' });
});

router.post('/parental', authenticateToken, authenticateMode, async (req, res) => {
    const { profileId, limit } = req.body;

    const result = await screenLimitsManager.setParentalScreenLimit(req.userId, profileId, limit);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    else if (result === -1) {
        return res.status(500).json({ message: 'Error setting parental screen limit' });
    }
    notifyChildDevice(profileId, 'rules_changed');
    res.status(200).json({ message: 'Parental screen limit set successfully' });
});

router.get('/parental/:profileId', authenticateToken, authenticateMode, async (req, res) => {
    const { profileId } = req.params;

    const result = await screenLimitsManager.getParentalScreenLimit(req.userId, profileId);

    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result === -1) {
        return res.status(500).json({ message: 'Error getting parental screen limit' });
    }
    if (!result) {
        return res.status(404).json({ message: 'Parental screen limit not found' });
    }
    res.status(200).json({ parentalScreenLimit: result });
});

router.delete('/parental', authenticateToken, authenticateMode, async (req, res) => {
    const { profileId, screenLimitId } = req.body;

    const result = await screenLimitsManager.deleteParentalScreenLimit(req.userId, profileId, screenLimitId);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    else if (result === -1) {
        return res.status(500).json({ message: 'Error deleting parental screen limit' });
    }
    notifyChildDevice(profileId, 'rules_changed');
    res.status(200).json({ message: 'Parental screen limit deleted successfully' });
});



// Used by the app. limit: daily goal in minutes; 0 = unlimited (removes it).
router.put('/parental/:profileId', authenticateToken, authenticateMode, async (req, res) => {
    const profileId = parseProfileId(req.params.profileId);
    const { limit } = req.body || {};
    if (profileId === null) return res.status(400).json({ message: 'Invalid profile id' });
    if (!isMinutes(limit)) return res.status(400).json({ message: 'limit must be a whole number of minutes from 0 to 1440' });

    const result = limit === 0
        ? await screenLimitsManager.clearParentalScreenLimit(req.userId, profileId)
        : await screenLimitsManager.setParentalScreenLimit(req.userId, profileId, limit);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result === -1) {
        return res.status(500).json({ message: 'Error saving daily goal' });
    }
    notifyChildDevice(profileId, 'rules_changed');
    res.status(200).json({ message: 'Daily goal saved' });
});

module.exports = router;
