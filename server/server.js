import { createServer } from 'node:http';
import { randomBytes, randomUUID, createHash, scryptSync, timingSafeEqual } from 'node:crypto';
import { DatabaseSync } from 'node:sqlite';
import { fileURLToPath, pathToFileURL } from 'node:url';

const emptyReport = { apps: [], history: [], date: '', weekday: 1, minute: 0, usage: false, guard: false };
const emptyPolicy = { revision: 0, quota: 270, paused: false, bonus: 0, bonusDate: '', appBonuses: {}, limits: {}, windows: [] };
const hash = value => createHash('sha256').update(value).digest('hex');
const key = () => randomBytes(32).toString('hex');
const integer = (value, min, max) => Number.isInteger(value) && value >= min && value <= max;
const label = value => typeof value === 'string' && value.trim().length > 0 && value.trim().length <= 60;
const appId = value => typeof value === 'string' && /^[a-zA-Z0-9_]+(?:\.[a-zA-Z0-9_]+)+$/.test(value) && value.length <= 255;
const date = value => typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value);
const days = value => Array.isArray(value) && value.length >= 1 && value.length <= 7 &&
  value.every(day => integer(day, 1, 7)) && new Set(value).size === value.length;
const bool = value => typeof value === 'boolean';

function require(condition, message = 'Invalid request', status = 400) {
  if (!condition) throw Object.assign(new Error(message), { status });
}

async function readBody(req) {
  let length = 0;
  const chunks = [];
  for await (const chunk of req) {
    length += chunk.length;
    require(length <= 512 * 1024, 'Request too large', 413);
    chunks.push(chunk);
  }
  try {
    const value = JSON.parse(Buffer.concat(chunks));
    if (value && typeof value === 'object' && !Array.isArray(value)) return value;
  } catch {
    // Send the same response for malformed and non-object JSON.
  }
  require(false, 'Expected a JSON object');
}

function active(window, report) {
  if (!window.enabled) return false;
  const { weekday, minute } = report;
  const yesterday = weekday === 1 ? 7 : weekday - 1;
  if (window.start < window.end) {
    return window.days.includes(weekday) && minute >= window.start && minute < window.end;
  }
  return (window.days.includes(weekday) && minute >= window.start) ||
    (window.days.includes(yesterday) && minute < window.end);
}

export function screenora(database) {
  const db = new DatabaseSync(database);
  db.exec(`
    PRAGMA foreign_keys = ON;
    CREATE TABLE IF NOT EXISTS devices (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, role TEXT NOT NULL,
      email TEXT UNIQUE, password TEXT, parent TEXT REFERENCES devices(id) ON DELETE CASCADE,
      policy TEXT NOT NULL, report TEXT NOT NULL, seen INTEGER, extension TEXT
    );
    CREATE TABLE IF NOT EXISTS sessions (
      token TEXT PRIMARY KEY, device TEXT NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
      expires INTEGER NOT NULL
    );
    CREATE TABLE IF NOT EXISTS invites (
      code TEXT PRIMARY KEY, parent TEXT NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
      name TEXT NOT NULL, expires INTEGER NOT NULL
    );
  `);
  const find = db.prepare('SELECT * FROM devices WHERE id = ?');
  const children = db.prepare('SELECT * FROM devices WHERE parent = ? ORDER BY name');
  const save = db.prepare('UPDATE devices SET policy = ? WHERE id = ?');
  const insert = db.prepare('INSERT INTO devices (id,name,role,email,password,parent,policy,report) VALUES (?,?,?,?,?,?,?,?)');
  const publicInfo = row => ({
    id: row.id, name: row.name, role: row.role, seen: row.seen,
    policy: JSON.parse(row.policy), report: JSON.parse(row.report),
    extension: row.extension && JSON.parse(row.extension),
  });
  function createDevice(name, role, email, password, parent) {
    const id = randomUUID();
    insert.run(id, name, role, email, password, parent, JSON.stringify(emptyPolicy), JSON.stringify(emptyReport));
    return find.get(id);
  }
  function session(row) {
    const token = key();
    db.prepare('DELETE FROM sessions WHERE expires <= ?').run(Date.now());
    db.prepare('INSERT INTO sessions VALUES (?, ?, ?)').run(hash(token), row.id, row.role === 'child' ? 253402300799999 : Date.now() + 90 * 86400000);
    return { token, device: publicInfo(row) };
  }
  const auth = db.prepare(`
    SELECT devices.* FROM sessions JOIN devices ON devices.id = sessions.device
    WHERE token = ? AND expires > ?
  `);
  const attempts = new Map();
  const server = createServer(async (req, res) => {
    const send = (status, data) => {
      res.writeHead(status, { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' });
      res.end(JSON.stringify(data));
    };
    try {
      const method = req.method;
      const path = req.url;
      if (method === 'POST' && ['/signup', '/login', '/join'].includes(path)) {
        const now = Date.now();
        const ip = req.socket.remoteAddress;
        for (const [address, count] of attempts) if (count.until <= now) attempts.delete(address);
        const count = attempts.get(ip) ?? { used: 0, until: now + 60000 };
        require(++count.used <= 15, 'Too many attempts. Try again in a minute.', 429);
        attempts.set(ip, count);
        const body = await readBody(req);
        if (path === '/join') {
          require(typeof body.code === 'string' && /^[0-9A-F]{8}$/.test(body.code));
          const invite = db.prepare('SELECT * FROM invites WHERE code = ? AND expires > ?').get(hash(body.code), now);
          require(invite, 'Pairing code is invalid or expired', 401);
          db.exec('BEGIN');
          try {
            const result = session(createDevice(invite.name, 'child', null, null, invite.parent));
            db.prepare('DELETE FROM invites WHERE code = ?').run(hash(body.code));
            db.exec('COMMIT');
            return send(201, result);
          } catch (error) {
            db.exec('ROLLBACK');
            throw error;
          }
        }
        require(['personal', 'parent'].includes(body.role));
        require(typeof body.email === 'string' && body.email.length <= 254 && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(body.email), 'Enter a valid email address');
        require(typeof body.password === 'string' && body.password.length <= 128, 'Invalid password');
        const email = body.email.toLowerCase();
        const row = db.prepare('SELECT * FROM devices WHERE email = ?').get(email);
        if (path === '/signup') {
          require(label(body.name), 'Enter your name');
          require(body.password.length >= 8 && /[a-z]/i.test(body.password) && /\d/.test(body.password), 'Use at least 8 characters with a letter and a number');
          require(!row, 'An account already exists for this email', 409);
          const salt = key();
          const password = salt + ':' + scryptSync(body.password, salt, 64).toString('hex');
          return send(201, session(createDevice(body.name.trim(), body.role, email, password, null)));
        }
        const [salt, expected] = (row?.password ?? 'invalid:' + '0'.repeat(128)).split(':');
        const valid = timingSafeEqual(scryptSync(body.password, salt, 64), Buffer.from(expected, 'hex'));
        require(valid && row?.role === body.role, 'Check your email, password and account mode', 401);
        return send(200, session(row));
      }

      // Read the body before looking up access so deletion during a request cannot leave stale authority.
      const body = (['POST', 'PUT'].includes(method) || (method === 'DELETE' && path?.endsWith('/link'))) ? await readBody(req) : {};
      const header = req.headers.authorization ?? '';
      require(/^Bearer [0-9a-f]{64}$/.test(header), 'Sign in to continue', 401);
      const token = hash(header.slice(7));
      const user = auth.get(token, Date.now());
      require(user, 'Session expired or device unlinked', 401);
      if (method === 'GET' && path === '/me') return send(200, publicInfo(user));
      if (method === 'DELETE' && path === '/session') {
        db.prepare('DELETE FROM sessions WHERE token = ?').run(token);
        return send(200, {});
      }
      if (method === 'PUT' && path === '/report') {
        require(date(body.date) && integer(body.weekday, 1, 7) && integer(body.minute, 0, 1439));
        require(bool(body.usage) && bool(body.guard));
        require(Array.isArray(body.apps) && body.apps.length <= 500 && body.apps.every(app =>
          app && appId(app.id) && label(app.name) && integer(app.category, -1, 100) && integer(app.seconds, 0, 86400)));
        require(Array.isArray(body.history) && body.history.length === 7 &&
          body.history.every(seconds => integer(seconds, 0, 86400)));
        const { date: day, weekday, minute, usage, guard, apps, history } = body;
        db.prepare('UPDATE devices SET report = ?, seen = ? WHERE id = ?')
          .run(JSON.stringify({ date: day, weekday, minute, usage, guard, apps, history }), Date.now(), user.id);
        return send(200, publicInfo(find.get(user.id)));
      }
      if (path === '/family' && method === 'GET') {
        require(user.role === 'parent', 'Parent account required', 403);
        return send(200, { devices: children.all(user.id).map(publicInfo) });
      }
      if (path === '/invite' && method === 'POST') {
        require(user.role === 'parent', 'Parent account required', 403);
        require(label(body.name), 'Enter a child name');
        db.prepare('DELETE FROM invites WHERE expires <= ? OR parent = ?').run(Date.now(), user.id);
        const code = randomBytes(4).toString('hex').toUpperCase();
        db.prepare('INSERT INTO invites VALUES (?,?,?,?)').run(hash(code), user.id, body.name.trim(), Date.now() + 600000);
        return send(201, { code });
      }
      if (path === '/family/pause' && method === 'PUT') {
        require(user.role === 'parent', 'Parent account required', 403);
        require(bool(body.paused));
        db.prepare("UPDATE devices SET policy = json_set(policy, '$.paused', json(?), '$.revision', coalesce(json_extract(policy, '$.revision'), 0) + 1) WHERE parent = ?")
          .run(JSON.stringify(body.paused), user.id);
        return send(200, { devices: children.all(user.id).map(publicInfo) });
      }
      const route = /^\/devices\/([a-f0-9-]+)\/(quota|pause|bonus|limits|windows|link|extension)(?:\/([\w.-]+))?$/.exec(path);
      require(route, 'Route not found', 404);
      const [, id, section, item] = route;
      const target = find.get(id);
      require(target && (target.id === user.id || target.parent === user.id), 'Device not found', 404);
      if (section === 'extension' && !item && user.role === 'child' && method === 'POST') {
        const report = JSON.parse(target.report);
        require(report.date, 'Sync the device first', 409);
        const app = body.app ?? null;
        const policy = JSON.parse(target.policy);
        require(app === null || (appId(app) && policy.limits[app] && !policy.limits[app].blocked), 'This app is not eligible for an extension', 409);
        const existing = target.extension && JSON.parse(target.extension);
        require(!existing || existing.date !== report.date, 'An extension has already been requested today', 409);
        db.prepare('UPDATE devices SET extension = ? WHERE id = ?')
          .run(JSON.stringify({ date: report.date, status: 'pending', app }), id);
        return send(200, publicInfo(find.get(id)));
      }
      require(user.role !== 'child', 'Only a parent can edit child settings', 403);
      if (section === 'link' && method === 'DELETE' && target.parent === user.id && !item) {
        require(typeof body.password === 'string' && body.password.length <= 128, 'Parent password required');
        const [salt, expected] = user.password.split(':');
        require(timingSafeEqual(scryptSync(body.password, salt, 64), Buffer.from(expected, 'hex')), 'Incorrect parent password', 403);
        db.prepare('DELETE FROM devices WHERE id = ?').run(id);
        return send(200, {});
      }
      const policy = JSON.parse(target.policy);
      const report = JSON.parse(target.report);
      if (section === 'quota' && method === 'PUT' && !item) {
        require(integer(body.minutes, 0, 1440), 'Use 0–1440 minutes');
        policy.quota = body.minutes;
      } else if (section === 'pause' && method === 'PUT' && !item && target.parent === user.id) {
        require(bool(body.paused));
        policy.paused = body.paused;
      } else if (['bonus', 'extension'].includes(section) && !item && method === 'PUT' && target.parent === user.id) {
        require(report.date, 'Sync the child device first', 409);
        let app = null;
        if (section === 'extension') {
          const request = target.extension && JSON.parse(target.extension);
          require(request?.date === report.date && request.status === 'pending' && bool(body.approved), 'No pending request', 409);
          app = request.app ?? null;
          request.status = body.approved ? 'approved' : 'declined';
          db.prepare('UPDATE devices SET extension = ? WHERE id = ?').run(JSON.stringify(request), id);
        }
        if (section === 'bonus' || body.approved) {
          policy.appBonuses ??= {};
          if (policy.bonusDate !== report.date) {
            policy.bonus = 0;
            policy.appBonuses = {};
          }
          if (app) policy.appBonuses[app] = Math.min(1440, (policy.appBonuses[app] ?? 0) + 15);
          else policy.bonus = Math.min(1440, policy.bonus + 15);
          policy.bonusDate = report.date;
        }
      } else if (section === 'limits' && appId(item) && ['PUT', 'DELETE'].includes(method)) {
        if (method === 'DELETE') delete policy.limits[item];
        else {
          require(report.apps.some(app => app.id === item), 'Application is no longer installed', 404);
          require(integer(body.minutes, 0, 1440) && days(body.days) && bool(body.lock) && bool(body.warning) && bool(body.blocked));
          const { minutes, days: selected, lock, warning, blocked } = body;
          policy.limits[item] = { minutes, days: selected, lock, warning, blocked };
        }
      } else if (section === 'windows' && ((!item && method === 'POST') || (item && ['PUT', 'DELETE'].includes(method)))) {
        const before = policy.windows.find(window => window.id === item);
        require(!item || before, 'Window not found', 404);
        const estimated = new Date(Date.UTC(2020, 0, 6 + report.weekday - 1, 0, report.minute) + Math.max(0, Date.now() - (target.seen ?? Date.now())));
        const local = { weekday: estimated.getUTCDay() || 7, minute: estimated.getUTCHours() * 60 + estimated.getUTCMinutes() };
        require(!before?.strict || !active(before, local), 'Wait for the strict window to end before editing it', 409);
        if (method === 'DELETE') policy.windows = policy.windows.filter(window => window.id !== item);
        else {
          require(label(body.name) && integer(body.start, 0, 1439) && integer(body.end, 0, 1439) &&
            body.start !== body.end && days(body.days) && bool(body.enabled) && bool(body.strict) && bool(body.warning));
          require(Array.isArray(body.apps) && body.apps.length > 0 && body.apps.length <= 500 &&
            body.apps.every(appId), 'Select at least one application');
          require(item || policy.windows.length < 50, 'Window limit reached', 409);
          const { name, start, end, days: selected, apps, enabled, strict, warning } = body;
          const window = { id: item ?? randomUUID(), name: name.trim(), start, end, days: selected, apps: [...new Set(apps)], enabled, strict, warning };
          policy.windows = before ? policy.windows.map(old => old.id === item ? window : old) : [...policy.windows, window];
        }
      } else require(false, 'Route not found', 404);
      policy.revision = (policy.revision ?? 0) + 1;
      save.run(JSON.stringify(policy), id);
      return send(200, publicInfo(find.get(id)));
    } catch (error) {
      if (!error.status) console.error(error);
      send(error.status ?? 500, { error: error.status ? error.message : 'Server error' });
    }
  });
  server.requestTimeout = 15000;
  server.on('close', () => db.close());
  return server;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const port = Number(process.env.PORT ?? 3000);
  screenora(process.env.SCREENORA_DB ?? fileURLToPath(new URL('./screenora.sqlite', import.meta.url)))
    .listen(port, process.env.HOST ?? '127.0.0.1', () => console.log('Screenora API on port ' + port));
}
