const express = require('express');
const jwt = require('jsonwebtoken');
const scheduledWindowsManager = require('../orm/scheduled_windows_manager');
const { authenticateToken } = require('../middlewares/authentication');
const router = express.Router();

router.post('/personal', authenticateToken, async (req, res) => {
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

router.delete('/personal', authenticateToken, async (req, res) => {
    const { windowId } = req.body;

    const result = await scheduledWindowsManager.deletePersonalScheduledWindow(req.userId, windowId);
    if (result === -1) {
        return res.status(500).json({ message: 'Error deleting personal scheduled window' });
    }
    res.status(200).json({ message: 'Personal scheduled window deleted successfully' });
});

module.exports = router;