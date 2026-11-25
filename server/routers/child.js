const express = require('express');
const jwt = require('jsonwebtoken');
const { authenticateToken, authenticateMode } = require('../middlewares/authentication');
const { authenticateChildDevice } = require('../middlewares/child_authentication');
const childOperationsManager = require('../orm/child_operations_manager');

const RESULT = childOperationsManager.RESULT;
const router = express.Router();

// ---------------------------------------------------------------------------
// Validation helpers
// ---------------------------------------------------------------------------

// Kept from your original check. Note it rejects accented letters, so "Amélie"
// or an Arabic name fails: switch to /\p{L}/u if you want those.
function invalidChildName(childName) {
    return typeof childName !== 'string'
        || childName.trim() === ''
        || childName.trim().length > 100
        || /[^a-zA-Z0-9 ]/.test(childName);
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
        return res.status(400).json({ message: 'Child name must be a non-empty string with no special characters and no longer than 100 characters' });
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

    const result = await childOperationsManager.deleteChildProfile(req.userId, profileId);

    if (result.status === RESULT.NOT_FOUND) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error deleting child profile' });
    }
    return res.status(200).json({ message: 'Child profile deleted successfully' });
});

// ---------------------------------------------------------------------------
// Parent mode: pairing and unlinking
// ---------------------------------------------------------------------------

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

    const result = await childOperationsManager.unlinkChildDevice(req.userId, profileId);

    if (result.status === RESULT.NOT_FOUND) {
        return res.status(404).json({ message: 'Child profile not found' });
    }
    if (result.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error unlinking child device' });
    }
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
router.post('/link', async (req, res) => {
    const { pairingCode, androidId, deviceName } = req.body;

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
        deviceName === undefined || deviceName === null ? null : deviceName.trim()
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

    return res.status(201).json({
        message: 'Child device linked successfully',
        deviceToken,
        deviceId: result.deviceId,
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
    return res.status(200).json({ message: 'Installed packages saved', count: result.count });
});

module.exports = router;