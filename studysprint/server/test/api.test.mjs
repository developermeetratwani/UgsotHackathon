import assert from 'node:assert/strict';
import os from 'node:os';
import path from 'node:path';
import fs from 'node:fs/promises';
import test from 'node:test';

import { createApp, isValidCalendarDate, validateSessionInput } from '../app.mjs';
import { WorkspaceStore } from '../storage.mjs';

test('date & session validator rejects impossible and future dates', () => {
  assert.equal(isValidCalendarDate('2026-02-30'), false);
  assert.equal(isValidCalendarDate('2026-02-29'), false);
  assert.equal(isValidCalendarDate('2024-02-29'), true);

  assert.match(
    validateSessionInput({ date: '2026-02-30', subject: 'Maths', minutes: 30, confidence: 3 }, '2026-12-10'),
    /Invalid/,
  );
  assert.match(
    validateSessionInput({ date: '2026-12-15', subject: 'Maths', minutes: 30, confidence: 3 }, '2026-12-10'),
    /future/,
  );
  assert.match(
    validateSessionInput({ date: '2026-12-10', subject: 'Maths', minutes: -5, confidence: 3 }, '2026-12-10'),
    /Minutes/,
  );
  assert.equal(
    validateSessionInput({ date: '2026-12-10', subject: 'Science', minutes: 45, confidence: 4 }, '2026-12-10'),
    null,
  );
});

test('Express REST API persists sessions, validates input, and creates share links', async () => {
  const tmpDir = await fs.mkdtemp(path.join(os.tmpdir(), 'ss-api-'));
  const store = new WorkspaceStore(tmpDir);
  await store.init('');
  const app = createApp({ store, env: {} });

  const server = app.listen(0);
  const { port } = server.address();
  const base = `http://127.0.0.1:${port}`;
  const headers = { 'Content-Type': 'application/json', 'X-Workspace-Id': 'ws_test_1234' };

  try {
    const health = await fetch(`${base}/api/health`).then((r) => r.json());
    assert.equal(health.ok, true);
    assert.equal(health.database, 'Local JSON Store');

    const bad = await fetch(`${base}/api/sessions`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ date: '2026-02-30', subject: 'Science', minutes: 30, confidence: 3 }),
    });
    assert.equal(bad.status, 400);

    const created = await fetch(`${base}/api/sessions`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ date: '2026-12-10', subject: 'Science', minutes: 45, confidence: 4 }),
    });
    assert.equal(created.status, 201);

    const ws = await fetch(`${base}/api/workspace`, { headers }).then((r) => r.json());
    assert.equal(ws.workspace.sessions.length, 1);
    assert.equal(ws.workspace.sessions[0].subject, 'Science');

    const coach = await fetch(`${base}/api/coach/ask`, {
      method: 'POST',
      headers,
      body: JSON.stringify({
        question: 'What next?',
        summary: {
          remainingHours: 7,
          subjects: [{ subject: 'Science', avgConfidence: 2, daysSinceStudied: 3 }],
        },
      }),
    }).then((r) => r.json());
    assert.equal(coach.source, 'local');
    assert.match(coach.reply, /Science/);

    const share = await fetch(`${base}/api/share`, {
      method: 'POST',
      headers,
      body: JSON.stringify({
        alias: 'Riya',
        summary: { last7DaysHours: '3', weeklyGoalHours: '10', streakDays: 2, subjects: [] },
      }),
    }).then((r) => r.json());
    const snapRes = await fetch(`${base}/share/${share.shareId}`);
    assert.equal(snapRes.status, 200);
    const html = await snapRes.text();
    assert.match(html, /Riya/);

    const order = await fetch(`${base}/api/pledge/create-order`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ amountInr: 100 }),
    }).then((r) => r.json());
    assert.equal(order.mode, 'sandbox');
    assert.equal(order.amountPaise, 10000);

    const quizRes = await fetch(`${base}/api/quiz/generate`, {
      method: 'POST',
      headers,
      body: JSON.stringify({
        subject: 'Maths',
        topic: 'Algebra',
        studentClass: 'Class 10',
        boardOrExam: 'CBSE',
      }),
    }).then((r) => r.json());
    assert.equal(quizRes.source, 'local');

    const groupCreate = await fetch(`${base}/api/groups`, {
      method: 'POST',
      headers,
      body: JSON.stringify({
        name: 'Board Toppers',
        targetWeeklyMinutes: 1000,
        member: {
          id: 'ws_test_1234',
          name: 'Riya',
          studentClass: 'Class 10',
          boardOrExam: 'CBSE',
          weeklyMinutes: 180,
          quizAvgPercent: 90,
          streakDays: 3,
        },
      }),
    }).then((r) => r.json());
    assert.equal(groupCreate.group.name, 'Board Toppers');

    const msgRes = await fetch(`${base}/api/groups/${groupCreate.group.code}/message`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ author: 'Riya', text: 'Starting Maths sprint!' }),
    }).then((r) => r.json());
    assert.equal(msgRes.group.messages.length, 2);

    const signupRes = await fetch(`${base}/api/auth/signup`, {
      method: 'POST',
      headers,
      body: JSON.stringify({
        name: 'Aarav Sharma',
        email: 'aarav@example.com',
        password: 'password123',
        role: 'Student',
        studentClass: 'Class 12',
        boardOrExam: 'JEE (Main & Adv)',
      }),
    });
    assert.equal(signupRes.status, 201);
    const signupJson = await signupRes.json();
    assert.equal(signupJson.user.studentClass, 'Class 12');

    const loginRes = await fetch(`${base}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'aarav@example.com', password: 'password123' }),
    });
    assert.equal(loginRes.status, 200);
    const loginJson = await loginRes.json();
    assert.equal(loginJson.user.boardOrExam, 'JEE (Main & Adv)');

    const authHtmlRes = await fetch(`${base}/auth`);
    assert.equal(authHtmlRes.status, 200);
    const authHtml = await authHtmlRes.text();
    assert.match(authHtml, /autocomplete="username"/);
  } finally {
    server.close();
    await store.close();
    await fs.rm(tmpDir, { recursive: true, force: true });
  }
});
