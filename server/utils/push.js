const path = require('path');
const accountManager = require('../orm/account_manager');
const childOperationsManager = require('../orm/child_operations_manager');

// Firebase Cloud Messaging: tells the apps that something changed, so they
// don't have to poll. Messages are data-only ({ type, ... }); the app fetches
// the actual data itself. Without FIREBASE_SERVICE_ACCOUNT every send is a
// no-op and the apps fall back to refreshing when they open.
//
// Types:
//   rules_changed   to a child device: the parent changed its rules
//   unlinked        to a child device: the parent unlinked or removed it
//   child_updated   to a parent: a child linked or reported its apps

// Tokens FCM will never deliver to again (app uninstalled, token rotated).
const DEAD_TOKEN_CODES = new Set([
    'messaging/registration-token-not-registered',
    'messaging/invalid-registration-token',
    'messaging/invalid-argument',
]);

let messaging; // undefined = not tried yet, null = disabled

function getMessaging() {
    if (messaging !== undefined) return messaging;
    const keyPath = process.env.FIREBASE_SERVICE_ACCOUNT;
    if (!keyPath) {
        console.warn('FIREBASE_SERVICE_ACCOUNT is not set: push messages are disabled');
        messaging = null;
        return messaging;
    }
    try {
        const { initializeApp, cert } = require('firebase-admin/app');
        const { getMessaging } = require('firebase-admin/messaging');
        const serviceAccount = require(path.resolve(__dirname, '..', keyPath));
        messaging = getMessaging(initializeApp({ credential: cert(serviceAccount) }));
    }
    catch (error) {
        console.error('Could not start Firebase messaging, push is disabled:', error.message);
        messaging = null;
    }
    return messaging;
}

// Sends `data` to every token and returns the tokens FCM rejected for good.
async function sendData(tokens, data) {
    const client = getMessaging();
    if (!client || tokens.length === 0) return [];

    // FCM data values must be strings.
    const payload = Object.fromEntries(
        Object.entries(data).map(([key, value]) => [key, String(value)])
    );
    const response = await client.sendEachForMulticast({
        tokens,
        data: payload,
        android: {
            // High priority wakes a dozing phone and lets the child app restart
            // its blocker from the background.
            priority: 'high',
            // Several quick edits collapse into one "go fetch" message.
            collapseKey: payload.type,
            ttl: 24 * 60 * 60 * 1000,
        },
    });

    const dead = [];
    response.responses.forEach((result, index) => {
        if (result.success) return;
        if (DEAD_TOKEN_CODES.has(result.error?.code)) {
            dead.push(tokens[index]);
        } else {
            console.error('Push failed:', result.error?.code, result.error?.message);
        }
    });
    return dead;
}

// Fire-and-forget wrapper: a push must never fail or slow down the request.
function background(task) {
    task().catch((error) => console.error('Push error:', error));
}

// To the device linked to a child profile. Pass `token` when the device is
// about to be deleted (unlink), since it can't be looked up afterwards.
function notifyChildDevice(profileId, type, token) {
    background(async () => {
        const fcmToken = token !== undefined
            ? token
            : await childOperationsManager.getDevicePushToken(profileId);
        if (!fcmToken) return;
        const dead = await sendData([fcmToken], { type });
        if (dead.length > 0) await childOperationsManager.clearDevicePushToken(fcmToken);
    });
}

// To every phone the parent is signed in on.
function notifyParent(parentId, type, extra = {}) {
    background(async () => {
        const tokens = await accountManager.getPushTokens(parentId);
        if (tokens.length === 0) return;
        const dead = await sendData(tokens, { type, ...extra });
        for (const token of dead) await accountManager.deletePushToken(token);
    });
}

// FCM registration tokens are ASCII (letters, digits, ':', '_', '-').
function isPushToken(token) {
    return typeof token === 'string'
        && token.length > 0
        && token.length <= 255
        && /^[A-Za-z0-9:_.-]+$/.test(token);
}

module.exports = { notifyChildDevice, notifyParent, isPushToken };
