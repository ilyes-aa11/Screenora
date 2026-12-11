const crypto = require('crypto');
const database = require('./database_connection');
const { scheduleFromRow } = require('../utils/rule_format');

// Pairing codes: 8 chars from a 32-char alphabet with no I/O/0/1, so a parent
// can read the code out loud without ambiguity. 32^8 ~= 1.1e12 combinations.
const PAIRING_CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const PAIRING_CODE_LENGTH = 8;
const PAIRING_CODE_TTL_MINUTES = 15;

// Don't write last_seen_at on every single child request.
const HEARTBEAT_THROTTLE_MINUTES = 5;

// Rows per INSERT when the child uploads its installed-app list.
const PACKAGE_INSERT_CHUNK = 200;

// Every method returns { status, ...data }. The router maps status -> HTTP code.
const RESULT = {
    OK: 0,
    ERROR: -1,
    NOT_FOUND: -2,       // no such profile, or it belongs to another parent
    DUPLICATE: -3,       // uq_parent_child_name
    INVALID_CODE: -4,    // pairing code unknown or expired
};

function generatePairingCode() {
    let code = '';
    for (let i = 0; i < PAIRING_CODE_LENGTH; i++) {
        code += PAIRING_CODE_ALPHABET[crypto.randomInt(PAIRING_CODE_ALPHABET.length)];
    }
    return code;
}

class ChildOperationsManager {

    async recordLimitEvent(deviceId, usageDay, packageName) {
        await database.execute(
            `INSERT INTO child_limit_event (profile_id, usage_day, package_name)
             SELECT cp.profile_id, ?, ?
               FROM child_profile cp
              WHERE cp.child_id = ?
                AND (
                    (? = '' AND EXISTS (
                        SELECT 1 FROM parental_screen_limits sl
                         WHERE sl.profile_id = cp.profile_id AND sl.enabled = 1
                    ))
                    OR (? <> '' AND EXISTS (
                        SELECT 1 FROM parental_app_limits al
                         WHERE al.profile_id = cp.profile_id AND al.enabled = 1
                           AND al.package_name = ? AND al.limit_minutes > 0
                    ))
                )
             ON DUPLICATE KEY UPDATE event_id = child_limit_event.event_id`,
            [usageDay, packageName, deviceId, packageName, packageName, packageName]
        );
    }

    async listLimitEvents(parentId) {
        const [rows] = await database.execute(
            `SELECT CAST(e.event_id AS CHAR) AS id, CAST(cp.profile_id AS CHAR) AS profileId,
                    cp.child_name AS childName, e.created_at AS createdAt,
                    CASE WHEN e.package_name = '' THEN NULL
                         ELSE COALESCE(p.app_label, e.package_name) END AS appName
               FROM child_limit_event e
               JOIN child_profile cp ON cp.profile_id = e.profile_id
               LEFT JOIN child_packages p ON p.child_id = cp.child_id AND p.package_name = e.package_name
              WHERE cp.parent_id = ? AND e.created_at >= NOW() - INTERVAL 1 DAY
              ORDER BY e.event_id DESC
              LIMIT 50`,
            [parentId]
        );
        return rows;
    }

    async listInactiveDevices(parentId) {
        const [rows] = await database.execute(
            `SELECT CAST(cp.profile_id AS CHAR) AS profileId, cp.child_name AS childName,
                    CAST(UNIX_TIMESTAMP(cd.last_seen_at) AS CHAR) AS lastSeen
               FROM child_profile cp
               JOIN child_device cd ON cd.child_device_id = cp.child_id
              WHERE cp.parent_id = ? AND cd.last_seen_at < NOW() - INTERVAL 1 HOUR`,
            [parentId]
        );
        return rows;
    }

    // -----------------------------------------------------------------------
    // Parent side: profiles
    // -----------------------------------------------------------------------

    async createChildProfile(parentId, childName) {
        try {
            const [result] = await database.execute(
                'INSERT INTO child_profile (parent_id, child_name) VALUES (?, ?)',
                [parentId, childName]
            );
            return { status: RESULT.OK, profileId: result.insertId };
        }
        catch (error) {
            if (error.code === 'ER_DUP_ENTRY') {
                // uq_parent_child_name: this parent already has a child with this name
                return { status: RESULT.DUPLICATE };
            }
            console.error('Error creating child profile:', error);
            return { status: RESULT.ERROR };
        }
    }

    // One row per profile, with the currently linked device (if any) joined in.
    async listChildProfiles(parentId) {
        try {
            const [rows] = await database.execute(
                `SELECT cp.profile_id,
                        cp.child_name,
                        cp.child_id,
                        cp.pairing_code,
                        cp.pairing_expires_at,
                        cd.device_name,
                        cd.last_seen_at
                   FROM child_profile cp
                   LEFT JOIN child_device cd ON cd.child_device_id = cp.child_id
                  WHERE cp.parent_id = ?
                  ORDER BY cp.child_name`,
                [parentId]
            );

            const now = Date.now();
            const profiles = rows.map((row) => {
                const codeIsLive = row.pairing_code !== null
                    && row.pairing_expires_at !== null
                    && new Date(row.pairing_expires_at).getTime() > now;

                return {
                    profileId: row.profile_id,
                    childName: row.child_name,
                    linked: row.child_id !== null,
                    deviceName: row.device_name,
                    lastSeenAt: row.last_seen_at,
                    // An expired code is dead weight; don't show it to the parent.
                    pairingCode: codeIsLive ? row.pairing_code : null,
                    pairingExpiresAt: codeIsLive ? row.pairing_expires_at : null,
                };
            });

            const rules = await this.getRulesForProfiles(profiles.map((p) => p.profileId));
            for (const profile of profiles) {
                Object.assign(profile, rules.get(profile.profileId));
            }

            return { status: RESULT.OK, profiles };
        }
        catch (error) {
            console.error('Error listing child profiles:', error);
            return { status: RESULT.ERROR };
        }
    }

    // Deleting the profile cascades to the parental_* rules. The linked device
    // row is NOT cascaded (fk_profile_child is on the profile side), so remove
    // it here or it is orphaned forever.
    async deleteChildProfile(parentId, profileId) {
        let connection;
        try {
            connection = await database.getConnection();
            await connection.beginTransaction();

            const [rows] = await connection.execute(
                `SELECT child_id FROM child_profile
                  WHERE profile_id = ? AND parent_id = ? FOR UPDATE`,
                [profileId, parentId]
            );
            if (rows.length === 0) {
                await connection.rollback();
                return { status: RESULT.NOT_FOUND };
            }

            const deviceId = rows[0].child_id;

            await connection.execute(
                'DELETE FROM child_profile WHERE profile_id = ?',
                [profileId]
            );
            if (deviceId !== null) {
                // Cascades child_packages.
                await connection.execute(
                    'DELETE FROM child_device WHERE child_device_id = ?',
                    [deviceId]
                );
            }

            await connection.commit();
            return { status: RESULT.OK };
        }
        catch (error) {
            console.error('Error deleting child profile:', error);
            if (connection) await connection.rollback().catch(() => {});
            return { status: RESULT.ERROR };
        }
        finally {
            if (connection) connection.release();
        }
    }

    // -----------------------------------------------------------------------
    // Parent side: pairing codes
    // -----------------------------------------------------------------------

    // Used both for the first link and for a re-link after the child reinstalls.
    // Issuing a new code replaces any pending one.
    async createPairingCode(parentId, profileId) {
        for (let attempt = 0; attempt < 5; attempt++) {
            const code = generatePairingCode();
            try {
                const [result] = await database.execute(
                    `UPDATE child_profile
                        SET pairing_code = ?,
                            pairing_expires_at = NOW() + INTERVAL ${PAIRING_CODE_TTL_MINUTES} MINUTE
                      WHERE profile_id = ? AND parent_id = ?`,
                    [code, profileId, parentId]
                );

                // The code is random, so a matched row is always a changed row.
                if (result.affectedRows === 0) {
                    return { status: RESULT.NOT_FOUND };
                }

                return {
                    status: RESULT.OK,
                    pairingCode: code,
                    expiresInMinutes: PAIRING_CODE_TTL_MINUTES,
                };
            }
            catch (error) {
                // uq_pairing_code collided with another pending code: try again.
                if (error.code === 'ER_DUP_ENTRY') continue;
                console.error('Error creating pairing code:', error);
                return { status: RESULT.ERROR };
            }
        }

        console.error('Error creating pairing code: too many code collisions');
        return { status: RESULT.ERROR };
    }

    // chk_pairing_pair requires code and expiry to be set or cleared together.
    async revokePairingCode(parentId, profileId) {
        try {
            const [result] = await database.execute(
                `UPDATE child_profile
                    SET pairing_code = NULL, pairing_expires_at = NULL
                  WHERE profile_id = ? AND parent_id = ? AND pairing_code IS NOT NULL`,
                [profileId, parentId]
            );
            // affectedRows 0 also means "there was no pending code", which is
            // the state the caller asked for, so treat it as success.
            return { status: RESULT.OK, revoked: result.affectedRows > 0 };
        }
        catch (error) {
            console.error('Error revoking pairing code:', error);
            return { status: RESULT.ERROR };
        }
    }

    // -----------------------------------------------------------------------
    // Child side: linking
    // -----------------------------------------------------------------------

    // Creates the child_device row and attaches it to the profile that owns the
    // code. If the profile already had a device (reinstall, new phone), the old
    // device row is deleted, which cascades its child_packages. All the
    // parental_* rules hang off profile_id, so they survive untouched.
    async linkChildDevice(pairingCode, androidId, deviceName) {
        let connection;
        try {
            connection = await database.getConnection();
            await connection.beginTransaction();

            const [rows] = await connection.execute(
                `SELECT profile_id, child_name, child_id
                   FROM child_profile
                  WHERE pairing_code = ? AND pairing_expires_at > NOW()
                  FOR UPDATE`,
                [pairingCode]
            );
            if (rows.length === 0) {
                await connection.rollback();
                return { status: RESULT.INVALID_CODE };
            }

            const profile = rows[0];
            const newDeviceId = crypto.randomUUID();

            await connection.execute(
                `INSERT INTO child_device (child_device_id, android_id, device_name, last_seen_at)
                 VALUES (?, ?, ?, NOW())`,
                [newDeviceId, androidId, deviceName]
            );

            // Point the profile at the new device and burn the code in one step
            // (chk_pairing_pair wants both pairing columns cleared together).
            await connection.execute(
                `UPDATE child_profile
                    SET child_id = ?, pairing_code = NULL, pairing_expires_at = NULL
                  WHERE profile_id = ?`,
                [newDeviceId, profile.profile_id]
            );

            if (profile.child_id !== null) {
                await connection.execute(
                    'DELETE FROM child_device WHERE child_device_id = ?',
                    [profile.child_id]
                );
            }

            await connection.commit();
            return {
                status: RESULT.OK,
                deviceId: newDeviceId,
                profileId: profile.profile_id,
                childName: profile.child_name,
                replacedDeviceId: profile.child_id,
            };
        }
        catch (error) {
            console.error('Error linking child device:', error);
            if (connection) await connection.rollback().catch(() => {});
            return { status: RESULT.ERROR };
        }
        finally {
            if (connection) connection.release();
        }
    }

    // Parent-initiated only. Deleting the device row is what invalidates the
    // child's JWT, because every child request checks that a profile still
    // points at its device id.
    async unlinkChildDevice(parentId, profileId) {
        let connection;
        try {
            connection = await database.getConnection();
            await connection.beginTransaction();

            const [rows] = await connection.execute(
                `SELECT child_id FROM child_profile
                  WHERE profile_id = ? AND parent_id = ? FOR UPDATE`,
                [profileId, parentId]
            );
            if (rows.length === 0) {
                await connection.rollback();
                return { status: RESULT.NOT_FOUND };
            }

            const deviceId = rows[0].child_id;
            if (deviceId === null) {
                await connection.rollback();
                return { status: RESULT.OK, wasLinked: false };
            }

            await connection.execute(
                'UPDATE child_profile SET child_id = NULL WHERE profile_id = ?',
                [profileId]
            );
            await connection.execute(
                'DELETE FROM child_device WHERE child_device_id = ?',
                [deviceId]
            );

            await connection.commit();
            return { status: RESULT.OK, wasLinked: true };
        }
        catch (error) {
            console.error('Error unlinking child device:', error);
            if (connection) await connection.rollback().catch(() => {});
            return { status: RESULT.ERROR };
        }
        finally {
            if (connection) connection.release();
        }
    }

    // -----------------------------------------------------------------------
    // Child side: identity and state
    // -----------------------------------------------------------------------

    // The revocation check for child JWTs: a token is only good while some
    // profile still claims this device.
    async getProfileByDeviceId(childDeviceId) {
        try {
            const [rows] = await database.execute(
                `SELECT profile_id, parent_id, child_name
                   FROM child_profile
                  WHERE child_id = ?`,
                [childDeviceId]
            );
            if (rows.length === 0) {
                return { status: RESULT.NOT_FOUND };
            }
            return {
                status: RESULT.OK,
                profileId: rows[0].profile_id,
                parentId: rows[0].parent_id,
                childName: rows[0].child_name,
            };
        }
        catch (error) {
            console.error('Error loading profile by device id:', error);
            return { status: RESULT.ERROR };
        }
    }

    // Heartbeat, plus the push token and device name when the child sends them.
    async touchDevice(childDeviceId, fcmToken, deviceName) {
        try {
            const hasPayload = fcmToken !== undefined || deviceName !== undefined;

            if (!hasPayload) {
                // Plain heartbeat: skip the write if we stored one recently.
                await database.execute(
                    `UPDATE child_device
                        SET last_seen_at = NOW()
                      WHERE child_device_id = ?
                        AND (last_seen_at IS NULL
                             OR last_seen_at < NOW() - INTERVAL ${HEARTBEAT_THROTTLE_MINUTES} MINUTE)`,
                    [childDeviceId]
                );
                return { status: RESULT.OK };
            }

            await database.execute(
                `UPDATE child_device
                    SET last_seen_at = NOW(),
                        fcm_token   = COALESCE(?, fcm_token),
                        device_name = COALESCE(?, device_name)
                  WHERE child_device_id = ?`,
                [
                    fcmToken === undefined ? null : fcmToken,
                    deviceName === undefined ? null : deviceName,
                    childDeviceId,
                ]
            );
            return { status: RESULT.OK };
        }
        catch (error) {
            console.error('Error updating child device:', error);
            return { status: RESULT.ERROR };
        }
    }

    // Full replacement of the installed-app list. Delete-then-insert inside one
    // transaction: the parent's app-limits screen reads this table, and a
    // partial list would make apps look uninstalled.
    // Note there is no FK from parental_app_limits to child_packages, so limits
    // for an app the child uninstalls stay dormant and apply again on reinstall.
    async replaceChildPackages(childDeviceId, packages) {
        let connection;
        try {
            // Last one wins if the child sends the same package twice.
            const unique = new Map();
            for (const item of packages) {
                unique.set(item.packageName, item.appLabel);
            }
            const entries = [...unique.entries()];

            connection = await database.getConnection();
            await connection.beginTransaction();

            await connection.execute(
                'DELETE FROM child_packages WHERE child_id = ?',
                [childDeviceId]
            );

            for (let i = 0; i < entries.length; i += PACKAGE_INSERT_CHUNK) {
                const chunk = entries.slice(i, i + PACKAGE_INSERT_CHUNK);
                const placeholders = chunk.map(() => '(?, ?, ?)').join(', ');
                const values = [];
                for (const [packageName, appLabel] of chunk) {
                    values.push(childDeviceId, packageName, appLabel);
                }
                await connection.execute(
                    `INSERT INTO child_packages (child_id, package_name, app_label)
                     VALUES ${placeholders}
                     ON DUPLICATE KEY UPDATE app_label = VALUES(app_label)`,
                    values
                );
            }

            await connection.commit();
            return { status: RESULT.OK, count: entries.length };
        }
        catch (error) {
            console.error('Error replacing child packages:', error);
            if (connection) await connection.rollback().catch(() => {});
            return { status: RESULT.ERROR };
        }
        finally {
            if (connection) connection.release();
        }
    }
    // -----------------------------------------------------------------------
    // Rules (what the child device enforces)
    // -----------------------------------------------------------------------

    // Map profileId -> { dailyGoal, limits, schedules }, in the shapes the app
    // stores: dailyGoal 0 = unlimited, limits { packageName: minutes } with
    // 0 = blocked, schedules like the app's Schedule JSON. Disabled rows are
    // left out. Throws on database errors; callers catch.
    async getRulesForProfiles(profileIds) {
        const rules = new Map();
        for (const id of profileIds) {
            rules.set(id, { dailyGoal: 0, limits: {}, schedules: [] });
        }
        if (profileIds.length === 0) return rules;

        const placeholders = profileIds.map(() => '?').join(', ');

        const [goals] = await database.query(
            `SELECT profile_id, limit_minutes FROM parental_screen_limits
              WHERE enabled = 1 AND profile_id IN (${placeholders})`,
            profileIds
        );
        for (const row of goals) {
            rules.get(row.profile_id).dailyGoal = row.limit_minutes;
        }

        const [limits] = await database.query(
            `SELECT profile_id, package_name, limit_minutes FROM parental_app_limits
              WHERE enabled = 1 AND profile_id IN (${placeholders})`,
            profileIds
        );
        for (const row of limits) {
            rules.get(row.profile_id).limits[row.package_name] = row.limit_minutes;
        }

        const [windows] = await database.query(
            `SELECT window_id, profile_id, label, start_time, end_time, days_of_week, enabled
               FROM parental_scheduled_windows
              WHERE profile_id IN (${placeholders})
              ORDER BY window_id`,
            profileIds
        );
        for (const row of windows) {
            rules.get(row.profile_id).schedules.push(scheduleFromRow(row));
        }

        return rules;
    }

    // The rules for the profile a child device is linked to.
    async getRulesForProfile(profileId) {
        try {
            const rules = await this.getRulesForProfiles([profileId]);
            return { status: RESULT.OK, ...rules.get(profileId) };
        }
        catch (error) {
            console.error('Error loading child rules:', error);
            return { status: RESULT.ERROR };
        }
    }

    // The apps installed on the device linked to a parent's profile, for the
    // parent's app-limits screen. Empty when no device is linked yet.
    async listChildPackages(parentId, profileId) {
        try {
            const [profiles] = await database.execute(
                'SELECT child_id FROM child_profile WHERE profile_id = ? AND parent_id = ?',
                [profileId, parentId]
            );
            if (profiles.length === 0) {
                return { status: RESULT.NOT_FOUND };
            }
            if (profiles[0].child_id === null) {
                return { status: RESULT.OK, packages: [] };
            }

            const [rows] = await database.execute(
                `SELECT package_name, app_label FROM child_packages
                  WHERE child_id = ? ORDER BY app_label`,
                [profiles[0].child_id]
            );
            return {
                status: RESULT.OK,
                packages: rows.map((row) => ({ packageName: row.package_name, appLabel: row.app_label })),
            };
        }
        catch (error) {
            console.error('Error listing child packages:', error);
            return { status: RESULT.ERROR };
        }
    }

}

const childOperationsManager = new ChildOperationsManager();
childOperationsManager.RESULT = RESULT;

module.exports = childOperationsManager;
