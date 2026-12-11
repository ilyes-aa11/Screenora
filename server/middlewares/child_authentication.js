const jwt = require('jsonwebtoken');
const childOperationsManager = require('../orm/child_operations_manager');

const RESULT = childOperationsManager.RESULT;

// Authenticates the child device, not an account. The token carries the device
// uuid in `sub` and has no expiry, so the database is what revokes it: a child
// token is only valid while some child_profile row still points at that device.
// Unlinking or re-linking therefore kills the old token immediately.
//
// 401 = no usable token. 403 = valid signature but the device is no longer
// linked, which is the signal for the child app to show the pairing screen.
async function authenticateChildDevice(req, res, next) {
    const header = req.headers['authorization'];
    const token = header && header.startsWith('Bearer ') ? header.split(' ')[1] : null;

    if (!token) {
        return res.status(401).json({ message: 'Missing device token' });
    }

    let payload;
    try {
        payload = jwt.verify(token, process.env.JWT_SECRET, {
            algorithms: ['HS256'],
            audience: 'child',   // a parent or personal token can never be used here
        });
    }
    catch (error) {
        return res.status(401).json({ message: 'Invalid device token' });
    }

    if (payload.mode !== 'child' || typeof payload.id !== 'string') {
        return res.status(401).json({ message: 'Invalid device token' });
    }

    const profile = await childOperationsManager.getProfileByDeviceId(payload.id);

    if (profile.status === RESULT.NOT_FOUND) {
        return res.status(403).json({ message: 'This device is no longer linked to a parent' });
    }
    if (profile.status !== RESULT.OK) {
        return res.status(500).json({ message: 'Error verifying device' });
    }

    req.childDeviceId = payload.id;
    req.childProfileId = profile.profileId;
    req.parentId = profile.parentId;
    req.childName = profile.childName;
    req.parentEmail = profile.parentEmail;
    next();
}

module.exports = { authenticateChildDevice };