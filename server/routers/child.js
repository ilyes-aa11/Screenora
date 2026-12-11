const express = require('express');
const jwt = require('jsonwebtoken');
const { authenticateToken, authenticateMode } = require('../middlewares/authentication');
const { authenticateChildDevice } = require('../middlewares/child_authentication');
const { rateLimit } = require('../middlewares/rate_limit');
const childOperationsManager = require('../orm/child_operations_manager');
const { notifyChildDevice, notifyParent, isPushToken } = require('../utils/push');

const RESULT = childOperationsManager.RESULT;
const router = express.Router();

// The pairing code is the only credential for /link, so slow down guessing.
const linkRateLimit = rateLimit({ windowMs: 60 * 60 * 1000, max: 10 });

// ---------------------------------------------------------------------------
// Validation helpers
// ---------------------------------------------------------------------------

// Letters from any script (the app is used in Arabic and French: "Amélie",
// "ليلى"), combining marks, digits, spaces, apostrophes and hyphens.
function invalidChildName(childName) {
    return typeof childName !== 'string'
        || childName.trim() === ''
        || childName.trim().length > 100
        || !/^[\p{L}\p{M}\p{N} '’-]+$/u.test(childName.trim());
}

function parseId(raw) {
    if (!/^[1-9][0-9]{0,18}$/.test(String(raw))) return null;
    return Number(raw);
}

function invalidDeviceName(deviceName) {
    return typeof deviceName !== 'string'
        || deviceName.trim() === ''
        || deviceName.trim().length > 100;
}

// Android package names: letters, digits, dots, underscores.
function invalidPackageList(packages) {
    if (!Array.isArray(packages) || packages.length > 1000) return true;
    return packages.some((item) =>
        item === null
        || typeof item !== 'object'
        || typeof item.packageName !== 'string'
        || item.packageName.length === 0
        || item.packageName.length > 255
        || !/^[a-zA-Z0-9._]+$/.test(item.packageName)
        || typeof item.appLabel !== 'string'
        || item.appLabel.trim() === ''
        || item.appLabel.length > 255
    );
}

// ---------------------------------------------------------------------------
// Parent mode: child profiles
// ---------------------------------------------------------------------------

router.post('/profile', authenticateToken, authenticateMode, async (req, res) => {
    const { childName } = req.body;
    if (invalidChildName(childName)) {
        return res.status(400).json({ message: 'Child name must be 1 to 100 letters, digits, spaces, apostrophes or hyphens' });
    }

    const result = await childOperationsManager.createChildProfile(req.userId, childName.trim());

    if (result.status === RESULT.DUPLICATE) {
        return res.status(409).json({ message: 'You already have a child profile with this name' });
    }
    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error creating child profile' });
    }
    return res.status(201).json({
        message: 'Child profile created successfully',
        childProfileId: result.profileId,
    });
});

router.get('/profiles', authenticateToken, authenticateMode, async (req, res) => {
    const result = await childOperationsManager.listChildProfiles(req.userId);

    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error loading child profiles' });
    }
    return res.status(200).json({ profiles: result.profiles });
});

router.delete('/profile/:profileId', authenticateToken, authenticateMode, async (req, res) => {
    const profileId = parseId(req.params.profileId);
    if (profileId === null) {
        return res.status(400).json({ message: 'Invalid profile id' });
    }

    // Read the device's push token first: the device row goes with the profile.
    const pushToken = await childOperationsManager.getDevicePushToken(profileId);
    const result = await childOperationsManager.deleteChildProfile(req.userId, profileId);

    if (result.status === RESULT.NOT_FOUND) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error deleting child profile' });
    }
    notifyChildDevice(profileId, 'unlinked', pushToken);
    return res.status(200).json({ message: 'Child profile deleted successfully' });
});

// ---------------------------------------------------------------------------
// Parent mode: pairing and unlinking
// ---------------------------------------------------------------------------

// Apps installed on the profile's linked device, for the parent's app-limits
// screen. Limits are keyed by these package names.
router.get('/profile/:profileId/packages', authenticateToken, authenticateMode, async (req, res) => {
    const profileId = parseId(req.params.profileId);
    if (profileId === null) {
        return res.status(400).json({ message: 'Invalid profile id' });
    }

    const result = await childOperationsManager.listChildPackages(req.userId, profileId);

    if (result.status === RESULT.NOT_FOUND) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error loading installed packages' });
    }
    return res.status(200).json({ packages: result.packages });
});

// Same endpoint for the first link and for a re-link after the child reinstalls
// the app. A new code replaces any pending one.
router.post('/profile/:profileId/pairing-code', authenticateToken, authenticateMode, async (req, res) => {
    const profileId = parseId(req.params.profileId);
    if (profileId === null) {
        return res.status(400).json({ message: 'Invalid profile id' });
    }

    const result = await childOperationsManager.createPairingCode(req.userId, profileId);

    if (result.status === RESULT.NOT_FOUND) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error creating pairing code' });
    }
    return res.status(201).json({
        pairingCode: result.pairingCode,
        expiresInMinutes: result.expiresInMinutes,
    });
});

router.delete('/profile/:profileId/pairing-code', authenticateToken, authenticateMode, async (req, res) => {
    const profileId = parseId(req.params.profileId);
    if (profileId === null) {
        return res.status(400).json({ message: 'Invalid profile id' });
    }

    const result = await childOperationsManager.revokePairingCode(req.userId, profileId);

    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error revoking pairing code' });
    }
    return res.status(200).json({ message: 'Pairing code revoked', revoked: result.revoked });
});

// Unlink is parent-only on purpose. If the child could unlink itself, uninstall
// plus unlink would be a way around every limit.
router.delete('/profile/:profileId/device', authenticateToken, authenticateMode, async (req, res) => {
    const profileId = parseId(req.params.profileId);
    if (profileId === null) {
        return res.status(400).json({ message: 'Invalid profile id' });
    }

    // Read the device's push token first: unlinking deletes the device row.
    const pushToken = await childOperationsManager.getDevicePushToken(profileId);
    const result = await childOperationsManager.unlinkChildDevice(req.userId, profileId);

    if (result.status === RESULT.NOT_FOUND) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error unlinking child device' });
    }
    if (result.wasLinked) notifyChildDevice(profileId, 'unlinked', pushToken);
    return res.status(200).json({
        message: result.wasLinked ? 'Child device unlinked successfully' : 'No device was linked',
    });
});

// ---------------------------------------------------------------------------
// Child mode: linking
// ---------------------------------------------------------------------------

// No authentication: the child app has no token yet. The pairing code is the
// credential, which is why it is single use and short lived. Put a rate limit
// in front of this route (for example 10 attempts per IP per hour).
router.post('/link', linkRateLimit, async (req, res) => {
    const { pairingCode, androidId, deviceName } = req.body;

    if(!pairingCode || typeof pairingCode !== 'string' || pairingCode.trim() === '') {
        return res.status(400).json({ message: 'Error, pairing code is required' });
    }

    if (!androidId) {
        return res.status(400).json({ message: 'Error, Android ID is required' });
    }

    if (typeof pairingCode !== 'string' || !/^[A-Za-z0-9]{8}$/.test(pairingCode.trim())) {
        return res.status(400).json({ message: 'Invalid pairing code' });
    }
    if (androidId !== undefined && androidId !== null
        && (typeof androidId !== 'string' || androidId.length > 64)) {
        return res.status(400).json({ message: 'Invalid android id' });
    }
    if (deviceName !== undefined && deviceName !== null && invalidDeviceName(deviceName)) {
        return res.status(400).json({ message: 'Invalid device name' });
    }

    const result = await childOperationsManager.linkChildDevice(
        pairingCode.trim().toUpperCase(),
        androidId === undefined ? null : androidId,
        ( deviceName === undefined || deviceName === null ) ? null : deviceName.trim()
    );

    if (result.status === RESULT.INVALID_CODE) {
        // Same message for unknown and expired: don't help someone guessing.
        return res.status(404).json({ message: 'Pairing code is invalid or has expired' });
    }
    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error linking child device' });
    }

    let deviceToken;
    try {
        deviceToken = jwt.sign(
            { id: result.deviceId, mode: 'child' },
            process.env.JWT_SECRET,
            { algorithm: 'HS256', audience: 'child' }
        );
    }
    catch (error) {
        console.error('Error signing child device token:', error);
        return res.status(500).json({ message: 'Error linking child device' });
    }

    // The parent's pairing card switches to "linked" straight away.
    notifyParent(result.parentId, 'child_updated', { profileId: result.profileId });
    return res.status(201).json({
        message: 'Child device linked successfully',
        deviceToken,
        deviceId: result.deviceId,
        profileId: result.profileId,
        childName: result.childName,
    });
});

// ---------------------------------------------------------------------------
// Child mode: device state
// ---------------------------------------------------------------------------

// Lets the child app confirm on startup that it is still linked. A 403 here
// means the parent unlinked it and the app should show the pairing screen.
router.get('/device/me', authenticateChildDevice, async (req, res) => {
    await childOperationsManager.touchDevice(req.childDeviceId);
    return res.status(200).json({
        deviceId: req.childDeviceId,
        profileId: req.childProfileId,
        childName: req.childName,
        parentEmail: req.parentEmail,
    });
});

// The rules the parent set: { dailyGoal, limits: { packageName: minutes },
// schedules }. dailyGoal 0 = unlimited, a limit of 0 = blocked.
router.get('/device/rules', authenticateChildDevice, async (req, res) => {
    const result = await childOperationsManager.getRulesForProfile(req.childProfileId);

    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error loading rules' });
    }
    return res.status(200).json({
        dailyGoal: result.dailyGoal,
        limits: result.limits,
        schedules: result.schedules,
    });
});

// Heartbeat, FCM token refresh, device rename. Send it with no body as a
// plain heartbeat; the write is throttled to once every few minutes.
router.patch('/device', authenticateChildDevice, async (req, res) => {
    const { fcmToken, deviceName } = req.body || {};

    if (fcmToken !== undefined && (typeof fcmToken !== 'string' || fcmToken.trim() === '' || fcmToken.length > 255)) {
        return res.status(400).json({ message: 'Invalid fcm token' });
    }
    if (deviceName !== undefined && invalidDeviceName(deviceName)) {
        return res.status(400).json({ message: 'Invalid device name' });
    }

    const result = await childOperationsManager.touchDevice(
        req.childDeviceId,
        fcmToken === undefined ? undefined : fcmToken.trim(),
        deviceName === undefined ? undefined : deviceName.trim()
    );

    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error updating child device' });
    }
    return res.status(200).json({ message: 'Child device updated successfully' });
});

// The device's push (FCM) token, so a rule change reaches it at once, even
// while the app is closed. Same effect as PATCH /device { fcmToken }, as a PUT
// because Android's native HTTP client (used when the token changes while the
// app is closed) doesn't reliably support PATCH.
router.put('/device/push-token', authenticateChildDevice, async (req, res) => {
    const { token } = req.body || {};
    if (!isPushToken(token)) {
        return res.status(400).json({ message: 'Invalid push token' });
    }
    const result = await childOperationsManager.touchDevice(req.childDeviceId, token, undefined);
    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error saving push token' });
    }
    return res.status(200).json({ message: 'Push token saved' });
});

// Full replacement of the installed-app list, sent after linking and whenever
// apps are installed or removed. This is what the parent's app-limits screen
// reads through the profile.
router.put('/device/packages', authenticateChildDevice, async (req, res) => {
    const { packages } = req.body || {};

    if (invalidPackageList(packages)) {
        return res.status(400).json({ message: 'Packages must be an array of { packageName, appLabel }' });
    }

    const result = await childOperationsManager.replaceChildPackages(
        req.childDeviceId,
        packages.map((item) => ({
            packageName: item.packageName,
            appLabel: item.appLabel.trim(),
        }))
    );

    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error saving installed packages' });
    }
    notifyParent(req.parentId, 'child_updated', { profileId: req.childProfileId });
    return res.status(200).json({ message: 'Installed packages saved', count: result.count });
});

module.exports = router;