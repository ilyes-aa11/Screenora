const express = require('express');
const scheduledWindowsManager = require('../orm/scheduled_windows_manager');
const { authenticateToken,authenticateMode } = require('../middlewares/authentication');
const { ValidateScheduledWindowBody } = require('../middlewares/data_validation');
const router = express.Router();

router.post('/personal', authenticateToken, ValidateScheduledWindowBody, async (req, res) => {
    const { label, startTime, endTime, weekdays } = req.body;

    const result = await scheduledWindowsManager.setPersonalScheduledWindow(req.userId, label, startTime, endTime, weekdays);
    if (result === -1) {
        return res.status(500).json({ message: 'Error setting personal scheduled window' });
    }
    res.status(200).json({ message: 'Personal scheduled window set successfully' });
});

router.get('/personal', authenticateToken, async (req, res) => {
    const result = await scheduledWindowsManager.getPersonalScheduledWindows(req.userId);
    if (result === -1) {
        return res.status(500).json({ message: 'Error getting personal scheduled windows' });
    }
    res.status(200).json({ personalScheduledWindows: result });
});

router.delete('/personal/:windowId', authenticateToken, async (req, res) => {
    const { windowId } = req.params;

    const result = await scheduledWindowsManager.deletePersonalScheduledWindow(req.userId, windowId);
    if (result === -1) {
        return res.status(500).json({ message: 'Error deleting personal scheduled window' });
    }
    res.status(200).json({ message: 'Personal scheduled window deleted successfully' });
});

router.post('/parental', authenticateToken, authenticateMode, ValidateScheduledWindowBody, async (req, res) => {
    const { profileId, label, startTime, endTime, weekdays } = req.body;

    const result = await scheduledWindowsManager.setParentalScheduledWindow(req.userId, profileId, label, startTime, endTime, weekdays);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    else if (result === -1) {
        return res.status(500).json({ message: 'Error setting parental scheduled window' });
    }
    res.status(200).json({ message: 'Parental scheduled window set successfully' });
});

router.get('/parental/:profileId', authenticateToken, authenticateMode, async (req, res) => {
    const { profileId } = req.params;

    const result = await scheduledWindowsManager.getParentalScheduledWindows(req.userId, profileId);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result === -1) {
        return res.status(500).json({ message: 'Error getting parental scheduled windows' });
    }
    res.status(200).json({ parentalScheduledWindows: result });
});

router.delete('/parental/:profileId/:windowId', authenticateToken, authenticateMode, async (req, res) => {
    const { profileId, windowId } = req.params;

    const result = await scheduledWindowsManager.deleteParentalScheduledWindow(req.userId, profileId, windowId);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    else if (result === -1) {
        return res.status(500).json({ message: 'Error deleting parental scheduled window' });
    }
    res.status(200).json({ message: 'Parental scheduled window deleted successfully' });
});

module.exports = router;