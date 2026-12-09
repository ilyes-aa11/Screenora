const { OAuth2Client } = require('google-auth-library');

// Verifies Google ID tokens sent by the app after "Continue with Google".
// GOOGLE_CLIENT_ID is the OAuth *Web* client ID from Google Cloud: the app
// passes it as serverClientId, so Google issues ID tokens with it as the
// audience. Several IDs may be given, comma-separated.
const client = new OAuth2Client();

function googleClientIds() {
    return (process.env.GOOGLE_CLIENT_ID || '')
        .split(',')
        .map((id) => id.trim())
        .filter((id) => id !== '');
}

function googleConfigured() {
    return googleClientIds().length > 0;
}

// Returns { sub, email, name } for a valid token with a verified email, else
// null. Signature, expiry, issuer and audience are checked by the library.
async function verifyGoogleIdToken(idToken) {
    if (typeof idToken !== 'string' || idToken === '' || idToken.length > 4096) return null;
    try {
        const ticket = await client.verifyIdToken({ idToken, audience: googleClientIds() });
        const payload = ticket.getPayload();
        if (!payload || !payload.sub || !payload.email || payload.email_verified !== true) {
            return null;
        }
        return {
            sub: payload.sub,
            email: payload.email,
            name: typeof payload.name === 'string' ? payload.name.slice(0, 100) : null,
        };
    }
    catch (error) {
        console.error('Google ID token rejected:', error.message);
        return null;
    }
}

module.exports = { googleConfigured, verifyGoogleIdToken };
