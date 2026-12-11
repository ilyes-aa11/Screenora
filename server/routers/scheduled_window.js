const express = require('express');
const scheduledWindowsManager = require('../orm/scheduled_windows_manager');
const { authenticateToken,authenticateMode } = require('../middlewares/authentication');
const { parseProfileId, scheduleListError } = require('../middlewares/rule_validation');
const { ValidateScheduledWindowBody } = require('../middlewares/data_validation');
const { notifyChildDevice } = require('../utils/push');
const router = express.Router();

// Used by the app: replaces all of the account's own windows with
// { schedules: [{ name, start, end, weekdays, enabled }] }.
router.put('/personal', authenticateToken, async (req, res) => {
    const { schedules } = req.body || {};
    const error = scheduleListError(schedules);
    if (error) return res.status(400).json({ message: error });

    const result = await scheduledWindowsManager.replacePersonalScheduledWindows(req.userId, schedules);
    if (result === -1) {
        return res.status(500).json({ message: 'Error saving schedules' });
    }
    res.status(200).json({ message: 'Schedules saved', count: result });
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
    notifyChildDevice(profileId, 'rules_changed');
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
    notifyChildDevice(profileId, 'rules_changed');
    res.status(200).json({ message: 'Parental scheduled window deleted successfully' });
});

// Used by the app: replaces every window of the profile with
// { schedules: [{ name, start, end, weekdays, enabled }] }.
router.put('/parental/:profileId', authenticateToken, authenticateMode, async (req, res) => {
    const profileId = parseProfileId(req.params.profileId);
    const { schedules } = req.body || {};
    if (profileId === null) return res.status(400).json({ message: 'Invalid profile id' });
    const error = scheduleListError(schedules);
    if (error) return res.status(400).json({ message: error });

    const result = await scheduledWindowsManager.replaceParentalScheduledWindows(req.userId, profileId, schedules);
    if (result === -2) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result === -1) {
        return res.status(500).json({ message: 'Error saving schedules' });
    }
    notifyChildDevice(profileId, 'rules_changed');
    res.status(200).json({ message: 'Schedules saved', count: result });
});

module.exports = router;