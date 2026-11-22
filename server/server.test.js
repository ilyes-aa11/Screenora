import { once } from 'node:events';
import assert from 'node:assert/strict';
import test from 'node:test';
import { screenora } from './server.js';

test('limiting, overnight schedules, child pairing, remote controls and unlinking', async t => {
  const server = screenora(':memory:').listen(0, '127.0.0.1');
  t.after(() => server.close());
  await once(server, 'listening');
  async function request(method, path, status, body, token) {
    const response = await fetch('http://127.0.0.1:' + server.address().port + path, {
      method,
      headers: { 'Content-Type': 'application/json', ...(token && { Authorization: 'Bearer ' + token }) },
      body: body == null ? undefined : JSON.stringify(body),
    });
    const data = await response.json();
    assert.equal(response.status, status, JSON.stringify(data));
    return data;
  }

  const account = { name: 'Alex', role: 'parent', email: 'alex@example.com', password: 'pass1234' };
  const personal = { name: 'Other', role: 'personal', email: 'other@example.com', password: 'word9876' };
  const { token } = await request('POST', '/signup', 201, account);
  const { token: outsider } = await request('POST', '/signup', 201, personal);
  await request('POST', '/login', 401, { ...account, role: 'personal' });
  await request('POST', '/login', 200, account);
  await request('GET', '/family', 403, null, outsider);
  const { code } = await request('POST', '/invite', 201, { name: 'Leo' }, token);
  const { token: child, device } = await request('POST', '/join', 201, { code });
  await request('POST', '/join', 401, { code });

  const id = 'com.example.game';
  const path = '/devices/' + device.id;
  const report = {
    date: '2026-11-21', weekday: 6, minute: 60, usage: true, guard: true,
    history: [0, 0, 0, 0, 0, 0, 900], apps: [{ id, name: 'Game', category: 0, seconds: 900 }],
  };
  await request('PUT', '/report', 200, report, child);
  await request('PUT', path + '/pause', 403, { paused: true }, child);
  await request('PUT', path + '/pause', 404, { paused: true }, outsider);
  await request('PUT', path + '/limits/' + id, 200, { minutes: 45, days: [5], lock: true, warning: true, blocked: false }, token);
  await request('POST', path + '/extension', 200, { app: id }, child);
  const approved = await request('PUT', path + '/extension', 200, { approved: true }, token);
  assert.equal(approved.policy.appBonuses[id], 15);
  assert.equal(approved.policy.bonus, 0);

  const rule = { name: 'Sleep', start: 1320, end: 420, days: [5], apps: [id], enabled: true, strict: true, warning: true };
  const saved = await request('POST', path + '/windows', 200, rule, token);
  const windowPath = path + '/windows/' + saved.policy.windows[0].id;
  await request('PUT', windowPath, 409, { ...rule, enabled: false }, token);
  await request('PUT', '/report', 200, { ...report, minute: 480 }, child);
  await request('PUT', windowPath, 200, { ...rule, enabled: false }, token);
  await request('PUT', '/family/pause', 200, { paused: true }, token);
  const state = await request('GET', '/me', 200, null, child);
  assert.equal(state.policy.paused, true);
  await request('DELETE', path + '/link', 403, { password: 'wrong' }, token);
  await request('DELETE', path + '/link', 200, { password: account.password }, token);
  await request('GET', '/me', 401, null, child);
  assert.deepEqual((await request('GET', '/family', 200, null, token)).devices, []);
});
