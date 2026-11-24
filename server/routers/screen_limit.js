const express = require('express');
const screenLimitsManager = require('../orm/screen_limits_manager');
const { authenticateToken, authenticateMode } = require('../middlewares/authentication');
const router = express.Router();

router.post('/personal', authenticateToken, async (req, res) => {
    const { limit } = req.body;

    const result = await screenLimitsManager.setPersonalScreenLimit(req.userId, limit);
    if (result === -1) {
        return res.status(500).json({ message: 'Error setting personal screen limit' });
    }
    res.status(200).json({ message: 'Personal screen limit set successfully' });
});

router.get('/personal', authenticateToken, async (req, res) => {
    const result = await screenLimitsManager.getPersonalScreenLimit(req.userId);
    if (result === -1) {
        return res.status(500).json({ message: 'Error getting personal screen limit' });
    }
    res.status(200).json({ personalScreenLimit: result });
});

router.delete('/personal', authenticateToken, async (req, res) => {
    const { screenLimitId } = req.body;

    const result = await screenLimitsManager.deletePersonalScreenLimit(req.userId, screenLimitId);
    if (result === -1) {
        return res.status(500).json({ message: 'Error deleting personal screen limit' });
    }
    res.status(200).json({ message: 'Personal screen limit deleted successfully' });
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
    res.status(200).json({ message: 'Parental screen limit deleted successfully' });
});



module.exports = router;
