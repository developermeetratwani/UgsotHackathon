import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import express from 'express';

const ISO_RE = /^(\d{4})-(\d{2})-(\d{2})$/;

export function isValidCalendarDate(raw) {
  if (typeof raw !== 'string') return false;
  const m = ISO_RE.exec(raw.trim());
  if (!m) return false;
  const y = Number(m[1]);
  const mo = Number(m[2]);
  const d = Number(m[3]);
  if (y < 2000 || y > 2100 || mo < 1 || mo > 12 || d < 1 || d > 31) return false;
  const dt = new Date(Date.UTC(y, mo - 1, d));
  return dt.getUTCFullYear() === y && dt.getUTCMonth() === mo - 1 && dt.getUTCDate() === d;
}

export function localTodayIso() {
  // Allow up to UTC+14:00 so hosted servers in UTC accept "today" in any client timezone.
  return new Date(Date.now() + 14 * 60 * 60 * 1000).toISOString().slice(0, 10);
}

export function validateSessionInput(body, todayIso = localTodayIso()) {
  if (!body || typeof body !== 'object') return 'Invalid JSON payload.';
  const date = typeof body.date === 'string' ? body.date.trim() : '';
  const subject = typeof body.subject === 'string' ? body.subject.trim() : '';
  const minutes = Number(body.minutes);
  const confidence = Number(body.confidence);

  if (!isValidCalendarDate(date)) return 'Invalid or impossible calendar date.';
  if (date > todayIso) return 'Study date cannot be in the future.';
  if (subject.length < 2 || subject.length > 50) {
    return 'Subject must be between 2 and 50 characters.';
  }
  if (!Number.isInteger(minutes) || minutes <= 0 || minutes > 1440) {
    return 'Minutes must be a whole number between 1 and 1440.';
  }
  if (!Number.isInteger(confidence) || confidence < 1 || confidence > 5) {
    return 'Confidence must be an integer from 1 to 5.';
  }
  return null;
}

function escapeHtml(str) {
  return String(str)
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
}

function hashPassword(password, salt = crypto.randomBytes(16).toString('hex')) {
  const hash = crypto.scryptSync(String(password), salt, 64).toString('hex');
  return { salt, hash };
}

function verifyPassword(password, salt, expectedHash) {
  if (!salt || !expectedHash) return false;
  const candidate = crypto.scryptSync(String(password), salt, 64);
  const expected = Buffer.from(expectedHash, 'hex');
  if (candidate.length !== expected.length) return false;
  return crypto.timingSafeEqual(candidate, expected);
}

function buildLocalCoachReply(summary) {
  const subjects = Array.isArray(summary?.subjects) ? summary.subjects : [];
  const neglected = [...subjects].sort((a, b) => (b.daysSinceStudied || 0) - (a.daysSinceStudied || 0));
  const weakest = [...subjects].sort((a, b) => (a.avgConfidence || 5) - (b.avgConfidence || 5));

  const lines = [];
  if (neglected[0] && neglected[0].daysSinceStudied >= 3) {
    lines.push(
      `1. Priority Revival: Study ${neglected[0].subject} for 35–45 mins today (untouched for ${neglected[0].daysSinceStudied} days).`,
    );
  }
  if (weakest[0]) {
    lines.push(
      `2. Confidence Boost: Focus active recall on ${weakest[0].subject} (avg confidence ${weakest[0].avgConfidence}/5).`,
    );
  }
  if (Number(summary?.remainingHours) > 0) {
    lines.push(
      `3. Weekly Pace: You need ${summary.remainingHours} more hours this week — split into daily 45m Focus Lock sprints.`,
    );
  } else {
    lines.push('3. Weekly Target Met: Use bonus sessions for past-paper mocks.');
  }
  return lines.join('\n');
}

export function createApp({ store, webDistDir, env = process.env }) {
  const app = express();
  app.use(express.json({ limit: '1mb' }));

  // Clean CORS headers so Flutter Web debug ports & Chrome Extension can reach /api/*
  app.use((req, res, next) => {
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET,POST,PUT,DELETE,OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type,X-Workspace-Id');
    if (req.method === 'OPTIONS') {
      res.status(204).end();
      return;
    }
    next();
  });

  function requireWorkspaceId(req, res) {
    const ws = req.header('X-Workspace-Id') || req.query.workspaceId;
    if (!ws || typeof ws !== 'string' || ws.trim().length < 4 || ws.trim().length > 80) {
      res.status(400).json({ error: 'Missing or invalid X-Workspace-Id header.' });
      return null;
    }
    return ws.trim();
  }

  app.get('/api/health', (_req, res) => {
    res.json({
      ok: true,
      service: 'StudySprint API',
      database: store.engineName,
      groqConfigured: Boolean(env.GROQ_API_KEY),
      razorpayTestConfigured: Boolean(env.RAZORPAY_KEY_ID && env.RAZORPAY_KEY_SECRET),
    });
  });

  // Account Auth (Student / Parent Sign Up & Sign In with Class & Board/Exam)
  app.post('/api/auth/signup', async (req, res) => {
    const name = String(req.body?.name || '').trim();
    const email = String(req.body?.email || '').trim().toLowerCase();
    const password = String(req.body?.password || '');
    const role = req.body?.role === 'Parent' ? 'Parent' : 'Student';
    const studentClass = String(req.body?.studentClass || 'Class 10').trim();
    const boardOrExam = String(req.body?.boardOrExam || 'CBSE').trim();
    const requestedWs = String(req.header('X-Workspace-Id') || req.body?.workspaceId || '').trim();
    const workspaceId =
      requestedWs.length >= 4 && requestedWs.length <= 80
        ? requestedWs
        : `ws_${crypto.randomBytes(5).toString('hex')}`;

    if (name.length < 2) {
      res.status(400).json({ error: 'Please enter your full name (at least 2 characters).' });
      return;
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      res.status(400).json({ error: 'Enter a valid email address.' });
      return;
    }
    if (password.length < 6) {
      res.status(400).json({ error: 'Password must be at least 6 characters.' });
      return;
    }

    const existing = await store.getUserByEmail(email);
    if (existing) {
      res.status(409).json({ error: 'An account with this email already exists. Please sign in.' });
      return;
    }

    const { salt, hash } = hashPassword(password);
    const saved = await store.saveUser({
      name,
      email,
      role,
      studentClass,
      boardOrExam,
      workspaceId,
      salt,
      hash,
      createdAt: new Date().toISOString(),
    });

    res.status(201).json({
      ok: true,
      user: {
        name: saved.name,
        email: saved.email,
        role: saved.role,
        studentClass: saved.studentClass,
        boardOrExam: saved.boardOrExam,
        workspaceId: saved.workspaceId,
      },
    });
  });

  app.post('/api/auth/login', async (req, res) => {
    const email = String(req.body?.email || '').trim().toLowerCase();
    const password = String(req.body?.password || '');

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || !password) {
      res.status(400).json({ error: 'Enter both a valid email address and password.' });
      return;
    }

    const user = await store.getUserByEmail(email);
    if (!user || !verifyPassword(password, user.salt, user.hash)) {
      res.status(401).json({ error: 'Invalid email or password.' });
      return;
    }

    res.json({
      ok: true,
      user: {
        name: user.name,
        email: user.email,
        role: user.role,
        studentClass: user.studentClass,
        boardOrExam: user.boardOrExam,
        workspaceId: user.workspaceId,
      },
    });
  });

  function sendAuthHtml(res, initialMode = 'login') {
    res.type('html').send(`<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="color-scheme" content="light dark">
  <title>StudySprint — Sign In &amp; Sign Up</title>
  <style>
    :root {
      color-scheme: light dark;
      --bg: #fff7ed;
      --surface: #ffffff;
      --surface-alt: #fffbf7;
      --border: #fed7aa;
      --text: #0f172a;
      --muted: #475569;
      --accent: #b83a06;
      --accent-ink: #ffffff;
      --error: #b91c1c;
      --ok: #15803d;
    }
    @media (prefers-color-scheme: dark) {
      :root {
        --bg: #0f172a;
        --surface: #1e293b;
        --surface-alt: #172033;
        --border: #9a3412;
        --text: #f8fafc;
        --muted: #cbd5e1;
        --accent: #fb923c;
        --accent-ink: #0f172a;
        --error: #fca5a5;
        --ok: #86efac;
      }
    }
    * { box-sizing: border-box; }
    body {
      margin: 0;
      min-height: 100dvh;
      display: grid;
      place-items: center;
      padding: clamp(1rem, 4vw, 2.5rem);
      font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
      background: var(--bg);
      color: var(--text);
      line-height: 1.5;
    }
    main {
      width: min(100%, 32rem);
      background: var(--surface);
      border: 2px solid var(--border);
      border-radius: 1.25rem;
      padding: clamp(1.25rem, 4vw, 2rem);
      box-shadow: 0 16px 40px rgba(15, 23, 42, 0.08);
    }
    .brand {
      display: inline-block;
      padding: 0.25rem 0.75rem;
      border-radius: 999px;
      background: var(--surface-alt);
      border: 1px solid var(--border);
      color: var(--accent);
      font-weight: 800;
      font-size: 0.85rem;
    }
    h1 {
      margin: 0.75rem 0 0.35rem;
      font-size: clamp(1.5rem, 3.2vw, 2rem);
      line-height: 1.2;
    }
    .subtitle {
      margin: 0 0 1.25rem;
      color: var(--muted);
      font-size: 0.95rem;
    }
    .tabs {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 0.5rem;
      margin-bottom: 1.25rem;
      background: var(--surface-alt);
      padding: 0.3rem;
      border-radius: 0.85rem;
      border: 1px solid var(--border);
    }
    .tab-btn {
      min-height: 44px;
      border: 0;
      border-radius: 0.65rem;
      background: transparent;
      color: var(--text);
      font-weight: 700;
      font-size: 0.95rem;
      cursor: pointer;
    }
    .tab-btn[aria-selected="true"] {
      background: var(--accent);
      color: var(--accent-ink);
    }
    .field { margin-bottom: 1rem; }
    .grid-2 {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(11rem, 1fr));
      gap: 0.75rem;
    }
    label {
      display: block;
      font-weight: 700;
      font-size: 0.9rem;
      margin-bottom: 0.35rem;
    }
    input, select {
      width: 100%;
      min-height: 44px;
      padding: 0.6rem 0.75rem;
      border-radius: 0.75rem;
      border: 2px solid var(--border);
      background: var(--surface);
      color: var(--text);
      font-size: 1rem;
    }
    input:user-invalid, select:user-invalid { border-color: var(--error); }
    .pwd-row {
      display: flex;
      gap: 0.5rem;
      align-items: stretch;
    }
    .pwd-toggle {
      min-height: 44px;
      min-width: 4.75rem;
      padding: 0 0.75rem;
      border-radius: 0.75rem;
      border: 2px solid var(--border);
      background: var(--surface-alt);
      color: var(--text);
      font-weight: 700;
      cursor: pointer;
    }
    .error-msg {
      display: none;
      margin-top: 0.35rem;
      color: var(--error);
      font-size: 0.85rem;
      font-weight: 600;
    }
    input[aria-invalid="true"] + .error-msg,
    .pwd-row[data-invalid="true"] + .error-msg {
      display: block;
    }
    .primary-btn {
      width: 100%;
      min-height: 48px;
      margin-top: 0.5rem;
      border-radius: 0.85rem;
      border: 2px solid transparent;
      background: var(--accent);
      color: var(--accent-ink);
      font-weight: 800;
      font-size: 1rem;
      cursor: pointer;
    }
    .guest-link {
      display: grid;
      place-items: center;
      width: 100%;
      min-height: 44px;
      margin-top: 0.75rem;
      border-radius: 0.85rem;
      border: 2px solid var(--border);
      color: var(--accent);
      font-weight: 700;
      text-decoration: none;
    }
    input:focus-visible, select:focus-visible, button:focus-visible, a:focus-visible {
      outline: 3px solid var(--text);
      outline-offset: 2px;
    }
    .status-box {
      margin-top: 0.9rem;
      padding: 0.75rem;
      border-radius: 0.75rem;
      font-weight: 600;
      display: none;
    }
    .status-box[data-type="error"] {
      display: block;
      background: rgba(185, 28, 28, 0.12);
      color: var(--error);
      border: 1px solid var(--error);
    }
    .status-box[data-type="ok"] {
      display: block;
      background: rgba(21, 128, 61, 0.12);
      color: var(--ok);
      border: 1px solid var(--ok);
    }
    .visually-hidden {
      position: absolute;
      width: 1px;
      height: 1px;
      overflow: hidden;
      clip-path: inset(50%);
      white-space: nowrap;
    }
    @media (forced-colors: active) {
      main, .tabs, input, select, button, .guest-link, .status-box {
        border: 2px solid CanvasText;
      }
    }
  </style>
</head>
<body>
  <main role="main">
    <span class="brand">StudySprint · AI + Focus Shield</span>
    <h1 id="heading">Welcome back</h1>
    <p class="subtitle">Sign in or create a Student / Parent account to sync your Class, Board/Exam syllabus, and quizzes.</p>

    <div class="tabs" role="tablist" aria-label="Authentication mode">
      <button type="button" class="tab-btn" id="tabLogin" role="tab" aria-selected="true">Sign In</button>
      <button type="button" class="tab-btn" id="tabSignup" role="tab" aria-selected="false">Sign Up</button>
    </div>

    <form id="authForm" novalidate>
      <div id="signupOnly" hidden>
        <div class="field">
          <label for="name">Full Name</label>
          <input id="name" name="name" type="text" autocomplete="name" enterkeyhint="next" placeholder="e.g. Aarav Sharma" aria-describedby="nameErr">
          <div id="nameErr" class="error-msg">&#9888; Enter your full name (at least 2 characters).</div>
        </div>
        <div class="grid-2">
          <div class="field">
            <label for="role">Account Role</label>
            <select id="role" name="role">
              <option value="Student">Student</option>
              <option value="Parent">Parent / Mentor</option>
            </select>
          </div>
          <div class="field">
            <label for="studentClass">Class / Grade</label>
            <select id="studentClass" name="studentClass">
              <option value="Class 6">Class 6</option>
              <option value="Class 7">Class 7</option>
              <option value="Class 8">Class 8</option>
              <option value="Class 9">Class 9</option>
              <option value="Class 10" selected>Class 10</option>
              <option value="Class 11">Class 11</option>
              <option value="Class 12">Class 12</option>
              <option value="Dropper / College">Dropper / College</option>
            </select>
          </div>
        </div>
        <div class="field">
          <label for="boardOrExam">Board / Entrance Exam</label>
          <select id="boardOrExam" name="boardOrExam">
            <option value="CBSE">CBSE</option>
            <option value="ICSE">ICSE</option>
            <option value="State Board">State Board</option>
            <option value="JEE (Main &amp; Adv)">JEE (Main &amp; Adv)</option>
            <option value="NEET UG">NEET UG</option>
            <option value="CUET">CUET</option>
            <option value="Olympiad / NTSE">Olympiad / NTSE</option>
          </select>
        </div>
      </div>

      <div class="field">
        <label for="email">Email Address</label>
        <input id="email" name="email" type="email" required autocomplete="username" spellcheck="false" enterkeyhint="next" placeholder="student@example.com" aria-describedby="emailErr">
        <div id="emailErr" class="error-msg">&#9888; Enter a valid email address.</div>
      </div>

      <div class="field">
        <label for="password">Password (min 6 characters)</label>
        <div class="pwd-row" id="pwdRow">
          <input id="password" name="password" type="password" required minlength="6" autocomplete="current-password" enterkeyhint="done" aria-describedby="pwdErr">
          <button type="button" id="togglePwd" class="pwd-toggle" aria-pressed="false" aria-label="Show password">Show</button>
        </div>
        <div id="pwdErr" class="error-msg">&#9888; Password must be at least 6 characters.</div>
      </div>

      <button type="submit" id="submitBtn" class="primary-btn">Sign In to StudySprint</button>
      <div id="statusBox" class="status-box" role="status" aria-live="polite"></div>
      <div id="srStatus" class="visually-hidden" aria-live="polite"></div>
    </form>

    <a class="guest-link" href="/">Continue as Guest / Demo (No Login Needed)</a>
  </main>

  <script>
    let mode = '${initialMode === 'signup' ? 'signup' : 'login'}';
    const tabLogin = document.getElementById('tabLogin');
    const tabSignup = document.getElementById('tabSignup');
    const signupOnly = document.getElementById('signupOnly');
    const heading = document.getElementById('heading');
    const submitBtn = document.getElementById('submitBtn');
    const pwdInput = document.getElementById('password');
    const togglePwd = document.getElementById('togglePwd');
    const emailInput = document.getElementById('email');
    const nameInput = document.getElementById('name');
    const form = document.getElementById('authForm');
    const statusBox = document.getElementById('statusBox');
    const srStatus = document.getElementById('srStatus');
    const pwdRow = document.getElementById('pwdRow');

    function setMode(next) {
      mode = next;
      const isSignup = mode === 'signup';
      tabLogin.setAttribute('aria-selected', String(!isSignup));
      tabSignup.setAttribute('aria-selected', String(isSignup));
      signupOnly.hidden = !isSignup;
      nameInput.required = isSignup;
      pwdInput.autocomplete = isSignup ? 'new-password' : 'current-password';
      heading.textContent = isSignup ? 'Create your StudySprint account' : 'Welcome back';
      submitBtn.textContent = isSignup ? 'Create Account & Start Studying' : 'Sign In to StudySprint';
      statusBox.removeAttribute('data-type');
      statusBox.textContent = '';
    }

    tabLogin.addEventListener('click', () => setMode('login'));
    tabSignup.addEventListener('click', () => setMode('signup'));

    togglePwd.addEventListener('click', () => {
      const showing = pwdInput.type === 'text';
      pwdInput.type = showing ? 'password' : 'text';
      togglePwd.textContent = showing ? 'Show' : 'Hide';
      togglePwd.setAttribute('aria-pressed', String(!showing));
      togglePwd.setAttribute('aria-label', showing ? 'Show password' : 'Hide password');
      srStatus.textContent = showing ? 'Password hidden' : 'Password visible';
    });

    function validateField(el, valid) {
      el.setAttribute('aria-invalid', valid ? 'false' : 'true');
      return valid;
    }

    emailInput.addEventListener('blur', () => validateField(emailInput, emailInput.checkValidity()));
    pwdInput.addEventListener('blur', () => {
      const ok = pwdInput.value.length >= 6;
      pwdInput.setAttribute('aria-invalid', ok ? 'false' : 'true');
      pwdRow.dataset.invalid = ok ? 'false' : 'true';
    });
    nameInput.addEventListener('blur', () => {
      if (mode === 'signup') validateField(nameInput, nameInput.value.trim().length >= 2);
    });

    form.addEventListener('submit', async (e) => {
      e.preventDefault();
      const emailOk = validateField(emailInput, emailInput.checkValidity());
      const pwdOk = pwdInput.value.length >= 6;
      pwdInput.setAttribute('aria-invalid', pwdOk ? 'false' : 'true');
      pwdRow.dataset.invalid = pwdOk ? 'false' : 'true';
      const nameOk = mode !== 'signup' || validateField(nameInput, nameInput.value.trim().length >= 2);
      if (!nameOk || !emailOk || !pwdOk) {
        statusBox.dataset.type = 'error';
        statusBox.textContent = 'Please fix the highlighted fields above.';
        return;
      }

      const payload = mode === 'signup'
        ? {
            name: nameInput.value.trim(),
            email: emailInput.value.trim(),
            password: pwdInput.value,
            role: document.getElementById('role').value,
            studentClass: document.getElementById('studentClass').value,
            boardOrExam: document.getElementById('boardOrExam').value,
          }
        : {
            email: emailInput.value.trim(),
            password: pwdInput.value,
          };

      const res = await fetch(mode === 'signup' ? '/api/auth/signup' : '/api/auth/login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });
      const json = await res.json();
      if (!res.ok) {
        statusBox.dataset.type = 'error';
        statusBox.textContent = json.error || 'Authentication failed.';
        return;
      }
      statusBox.dataset.type = 'ok';
      statusBox.textContent = 'Success! Welcome ' + json.user.name + ' (' + json.user.studentClass + ' · ' + json.user.boardOrExam + '). Redirecting...';
      localStorage.setItem('studysprint_user_v1', JSON.stringify(json.user));
      localStorage.setItem('flutter.studysprint_ws_id_v1', JSON.stringify(json.user.workspaceId));
      setTimeout(() => { window.location.href = '/'; }, 700);
    });
    setMode(mode);
  </script>
</body>
</html>`);
  }

  app.get('/auth', (_req, res) => sendAuthHtml(res, 'login'));
  app.get('/login', (_req, res) => sendAuthHtml(res, 'login'));
  app.get('/signup', (_req, res) => sendAuthHtml(res, 'signup'));

  app.get(['/download', '/apk'], (_req, res) => {
    res.type('html').send(`<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Download StudySprint Android APK</title>
<style>body{margin:0;min-height:100dvh;display:grid;place-items:center;padding:20px;font-family:system-ui,sans-serif;background:#fff7ed;color:#0f172a}main{max-width:520px;background:#fff;border:2px solid #fed7aa;border-radius:20px;padding:24px}a.btn{display:grid;place-items:center;min-height:48px;background:#b83a06;color:#fff;font-weight:800;border-radius:12px;text-decoration:none;margin:14px 0}</style></head>
<body><main><h1>StudySprint Android App (.apk)</h1><p>Install the native Android APK to block Instagram, Shorts, and Games.</p><a class="btn" href="/downloads/studysprint.apk" download="StudySprint.apk">Click Here to Download StudySprint.apk</a><a href="/">Back to StudySprint</a></main></body></html>`);
  });

  app.get('/api/workspace', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const data = await store.getWorkspace(ws);
    res.json({ workspaceId: ws, workspace: data });
  });

  app.put('/api/workspace', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const payload = req.body;
    if (!payload || typeof payload !== 'object' || !Array.isArray(payload.sessions)) {
      res.status(400).json({ error: 'Workspace payload must include sessions array.' });
      return;
    }
    for (const ses of payload.sessions) {
      const err = validateSessionInput(ses);
      if (err) {
        res.status(400).json({ error: `Session validation failed: ${err}` });
        return;
      }
    }
    await store.saveWorkspace(ws, payload);
    res.json({ ok: true, workspaceId: ws, workspace: payload });
  });

  app.post('/api/sessions', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const err = validateSessionInput(req.body);
    if (err) {
      res.status(400).json({ error: err });
      return;
    }
    const current = (await store.getWorkspace(ws)) || { sessions: [], weeklyGoalHours: 10 };
    const session = {
      id: req.body.id || `ses_${Date.now()}`,
      date: req.body.date.trim(),
      subject: req.body.subject.trim(),
      topic: typeof req.body.topic === 'string' ? req.body.topic.trim() : '',
      minutes: Number(req.body.minutes),
      confidence: Number(req.body.confidence),
      tag: typeof req.body.tag === 'string' ? req.body.tag : 'None',
      focusIntegrity: Number(req.body.focusIntegrity ?? 100),
      distractionCount: Number(req.body.distractionCount ?? 0),
      createdAt: Number(req.body.createdAt ?? Date.now()),
    };
    current.sessions = [session, ...(current.sessions || [])];
    await store.saveWorkspace(ws, current);
    res.status(201).json({ ok: true, session });
  });

  app.post('/api/focus-status', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const status = {
      active: Boolean(req.body?.active),
      subject: typeof req.body?.subject === 'string' ? req.body.subject : '',
      blockedDomains: Array.isArray(req.body?.blockedDomains) ? req.body.blockedDomains : [],
      blockShorts: req.body?.blockShorts !== false,
    };
    await store.setFocusStatus(ws, status);
    res.json({ ok: true, status });
  });

  app.get('/api/focus-status', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const status = await store.getFocusStatus(ws);
    res.json(status);
  });

  // Groq AI Study Coach (with automatic local deterministic fallback)
  app.post('/api/coach/ask', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const question = typeof req.body?.question === 'string' ? req.body.question.trim() : '';
    const summary = req.body?.summary || {};
    const fallback = buildLocalCoachReply(summary);

    const groqKey = env.GROQ_API_KEY?.trim();
    if (!groqKey) {
      res.json({ source: 'local', reply: fallback });
      return;
    }

    try {
      const apiRes = await fetch('https://api.groq.com/openai/v1/chat/completions', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${groqKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          model: 'llama-3.3-70b-versatile',
          temperature: 0.4,
          max_tokens: 320,
          messages: [
            {
              role: 'system',
              content:
                'You are StudySprint Coach, a concise student study advisor. Give 3 practical, data-backed bullet points referencing the student’s exact subjects, hours, confidence ratings, and exam deadlines.',
            },
            {
              role: 'user',
              content: `Student Metrics: ${JSON.stringify(summary)}\nQuestion: ${question || 'What should I study next?'}`,
            },
          ],
        }),
      });
      if (apiRes.ok) {
        const json = await apiRes.json();
        const reply = json?.choices?.[0]?.message?.content?.trim();
        if (reply) {
          res.json({ source: 'groq', reply });
          return;
        }
      }
    } catch (err) {
      console.warn('[StudySprint] Groq request failed, using local fallback:', err.message);
    }

    res.json({ source: 'local', reply: fallback });
  });

  // Razorpay Test Mode Orders & HMAC Signature Verification (with Sandbox fallback)
  app.post('/api/pledge/create-order', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const amountInr = Number(req.body?.amountInr);
    if (!Number.isFinite(amountInr) || amountInr < 10 || amountInr > 5000) {
      res.status(400).json({ error: 'Pledge amount must be between ₹10 and ₹5,000.' });
      return;
    }
    const amountPaise = Math.round(amountInr * 100);
    const keyId = env.RAZORPAY_KEY_ID?.trim();
    const keySecret = env.RAZORPAY_KEY_SECRET?.trim();

    if (keyId && keySecret) {
      try {
        const auth = Buffer.from(`${keyId}:${keySecret}`).toString('base64');
        const rzRes = await fetch('https://api.razorpay.com/v1/orders', {
          method: 'POST',
          headers: {
            Authorization: `Basic ${auth}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            amount: amountPaise,
            currency: 'INR',
            receipt: `ss_${Date.now()}`,
            notes: { workspaceId: ws, mode: 'test_focus_pledge' },
          }),
        });
        if (rzRes.ok) {
          const order = await rzRes.json();
          res.status(201).json({
            mode: 'razorpay_test',
            orderId: order.id,
            keyId,
            amountPaise,
            message: 'Razorpay Test Mode order created.',
          });
          return;
        }
      } catch (err) {
        console.warn('[StudySprint] Razorpay order fallback to sandbox:', err.message);
      }
    }

    res.status(201).json({
      mode: 'sandbox',
      orderId: `order_sandbox_${Date.now()}`,
      keyId: keyId || null,
      amountPaise,
      message: 'Sandbox test order ready.',
    });
  });

  app.post('/api/pledge/verify', (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const { orderId, paymentId, signature } = req.body || {};
    if (!orderId || !paymentId) {
      res.status(400).json({ error: 'Missing orderId or paymentId.' });
      return;
    }

    const keySecret = env.RAZORPAY_KEY_SECRET?.trim();
    if (keySecret && signature && signature !== 'sandbox_verified') {
      const expected = crypto
        .createHmac('sha256', keySecret)
        .update(`${orderId}|${paymentId}`)
        .digest('hex');
      if (expected !== signature) {
        res.status(400).json({ error: 'Invalid Razorpay signature.' });
        return;
      }
    }

    res.json({ ok: true, verified: true, orderId, paymentId });
  });

  // Read-Only Mentor / Buddy Share Link
  app.post('/api/share', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const shareId = crypto.randomBytes(5).toString('hex');
    const alias = typeof req.body?.alias === 'string' && req.body.alias.trim()
      ? req.body.alias.trim()
      : 'Student (Sample)';
    await store.saveShare(shareId, {
      workspaceId: ws,
      alias,
      summary: req.body?.summary || {},
      createdAt: new Date().toISOString(),
    });
    res.status(201).json({ shareId });
  });

  app.get('/share/:shareId', async (req, res) => {
    const snapshot = await store.getShare(req.params.shareId);
    if (!snapshot) {
      res.status(404).send('<h1>Snapshot not found</h1>');
      return;
    }
    const s = snapshot.summary || {};
    const subjects = Array.isArray(s.subjects) ? s.subjects : [];
    const rows = subjects
      .map(
        (sub) =>
          `<tr><td>${escapeHtml(sub.subject)}</td><td>${escapeHtml(sub.hours)}h</td><td>${escapeHtml(sub.confidence)}/5</td></tr>`,
      )
      .join('');

    res.type('html').send(`<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="light dark">
<title>StudySprint Snapshot — ${escapeHtml(snapshot.alias)}</title>
<style>
  :root {
    color-scheme: light dark;
    --bg: #fff7ed;
    --surface: #ffffff;
    --border: #fed7aa;
    --text: #0f172a;
    --muted: #475569;
    --accent: #b83a06;
    --pill-bg: #ffedd5;
  }
  @media (prefers-color-scheme: dark) {
    :root {
      --bg: #0f172a;
      --surface: #1e293b;
      --border: #9a3412;
      --text: #f8fafc;
      --muted: #cbd5e1;
      --accent: #fb923c;
      --pill-bg: #431407;
    }
  }
  * { box-sizing: border-box; }
  body {
    font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    background: var(--bg);
    color: var(--text);
    margin: 0;
    min-height: 100dvh;
    padding: clamp(1rem, 4vw, 2.25rem);
    line-height: 1.5;
  }
  .card {
    max-width: 40rem;
    margin: 0 auto;
    background: var(--surface);
    border: 2px solid var(--border);
    border-radius: 1.25rem;
    padding: clamp(1.25rem, 4vw, 2rem);
    box-shadow: 0 12px 32px rgba(15, 23, 42, 0.08);
  }
  .tag {
    display: inline-flex;
    align-items: center;
    gap: 0.4rem;
    background: var(--pill-bg);
    color: var(--accent);
    border: 1px solid var(--border);
    padding: 0.3rem 0.75rem;
    border-radius: 999px;
    font-weight: 800;
    font-size: 0.8rem;
  }
  h1 {
    margin: 0.75rem 0 0.5rem;
    color: var(--accent);
    font-size: clamp(1.4rem, 3vw, 1.9rem);
  }
  .stats {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(10rem, 1fr));
    gap: 0.75rem;
    margin: 1rem 0 1.25rem;
  }
  .stat {
    padding: 0.75rem 0.9rem;
    border-radius: 0.85rem;
    background: var(--pill-bg);
    border: 1px solid var(--border);
  }
  .stat-label { font-size: 0.78rem; color: var(--muted); font-weight: 700; display: block; }
  .stat-val { font-size: 1.1rem; font-weight: 800; color: var(--text); }
  .table-wrap { overflow-x: auto; }
  table { width: 100%; border-collapse: collapse; margin-top: 0.5rem; }
  th, td { text-align: left; padding: 0.75rem 0.6rem; border-bottom: 1px solid var(--border); }
  th { font-size: 0.85rem; color: var(--muted); text-transform: uppercase; letter-spacing: 0.03em; }
  @media (forced-colors: active) {
    .card, .tag, .stat { border: 2px solid CanvasText; }
  }
</style>
</head>
<body>
  <main class="card" role="main">
    <span class="tag"><span aria-hidden="true">&#128202;</span> Read-Only StudySprint Progress</span>
    <h1>${escapeHtml(snapshot.alias)}</h1>
    <div class="stats">
      <div class="stat"><span class="stat-label">Last 7 Days / Goal</span><span class="stat-val">${escapeHtml(s.last7DaysHours || '0')}h / ${escapeHtml(s.weeklyGoalHours || '10')}h</span></div>
      <div class="stat"><span class="stat-label">Study Streak</span><span class="stat-val">${escapeHtml(s.streakDays || 0)} days</span></div>
      <div class="stat"><span class="stat-label">Weakest Subject</span><span class="stat-val">${escapeHtml(s.weakestSubject || 'None')}</span></div>
    </div>
    <div class="table-wrap">
      <table>
        <thead><tr><th scope="col">Subject</th><th scope="col">7-Day Hours</th><th scope="col">Avg Confidence</th></tr></thead>
        <tbody>${rows || '<tr><td colspan="3">No sessions logged yet.</td></tr>'}</tbody>
      </table>
    </div>
  </main>
</body>
</html>`);
  });

  // AI Topic Quiz Generator (Groq when configured, automatic client curriculum fallback otherwise)
  app.post('/api/quiz/generate', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const subject = String(req.body?.subject || 'General').trim();
    const topic = String(req.body?.topic || subject).trim();
    const studentClass = String(req.body?.studentClass || 'Class 10').trim();
    const boardOrExam = String(req.body?.boardOrExam || 'CBSE').trim();
    const count = Math.min(Math.max(Number(req.body?.count || 4), 3), 6);

    const groqKey = env.GROQ_API_KEY?.trim();
    if (!groqKey) {
      res.json({ source: 'local', questions: [] });
      return;
    }

    try {
      const apiRes = await fetch('https://api.groq.com/openai/v1/chat/completions', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${groqKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          model: 'llama-3.3-70b-versatile',
          temperature: 0.3,
          response_format: { type: 'json_object' },
          messages: [
            {
              role: 'system',
              content:
                'Generate exam-accurate multiple choice practice questions in JSON: {"questions":[{"id":"q1","question":"...","options":["A","B","C","D"],"correctIndex":0,"explanation":"..."}]}. Return valid JSON only.',
            },
            {
              role: 'user',
              content: `Create ${count} MCQ practice questions for a ${studentClass} (${boardOrExam}) student on Subject: "${subject}", Topic: "${topic}". Keep options concise and include clear 1-sentence explanations.`,
            },
          ],
        }),
      });
      if (apiRes.ok) {
        const json = await apiRes.json();
        const raw = json?.choices?.[0]?.message?.content;
        if (raw) {
          const parsed = JSON.parse(raw);
          if (Array.isArray(parsed.questions) && parsed.questions.length > 0) {
            res.json({ source: 'groq', questions: parsed.questions });
            return;
          }
        }
      }
    } catch (err) {
      console.warn('[StudySprint] Groq quiz fallback:', err.message);
    }
    res.json({ source: 'local', questions: [] });
  });

  // Study Groups + Live Leaderboard + Shared Check-ins
  function defaultDemoGroup() {
    return {
      code: 'SS-10CBSE',
      name: 'Class 10 CBSE Sprint Squad',
      targetWeeklyMinutes: 1200,
      members: [
        {
          id: 'demo_kabir',
          name: 'Kabir (Sample)',
          studentClass: 'Class 10',
          boardOrExam: 'CBSE',
          weeklyMinutes: 210,
          quizAvgPercent: 85,
          streakDays: 3,
          isFocusingNow: true,
        },
        {
          id: 'demo_ananya',
          name: 'Ananya (Sample)',
          studentClass: 'Class 10',
          boardOrExam: 'CBSE',
          weeklyMinutes: 195,
          quizAvgPercent: 90,
          streakDays: 4,
          isFocusingNow: false,
        },
        {
          id: 'demo_aarav',
          name: 'Aarav (Sample)',
          studentClass: 'Class 10',
          boardOrExam: 'JEE Foundation',
          weeklyMinutes: 140,
          quizAvgPercent: 75,
          streakDays: 2,
          isFocusingNow: false,
        },
      ],
      messages: [
        {
          id: 'm1',
          author: 'Kabir (Sample)',
          text: 'Starting a 25m Science revision sprint — join in!',
          timestamp: '19:40',
        },
        {
          id: 'm2',
          author: 'Ananya (Sample)',
          text: 'Scored 4/4 on Maths Quadratic quiz!',
          timestamp: '20:05',
        },
      ],
    };
  }

  app.get('/api/groups/:code', async (req, res) => {
    const code = String(req.params.code || '').trim().toUpperCase();
    let group = await store.getGroup(code);
    if (!group && code === 'SS-10CBSE') {
      group = await store.saveGroup(defaultDemoGroup());
    }
    if (!group) {
      res.status(404).json({ error: 'Study group not found.' });
      return;
    }
    res.json({ group });
  });

  app.post('/api/groups', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const name = String(req.body?.name || '').trim();
    if (name.length < 3) {
      res.status(400).json({ error: 'Group name must be at least 3 characters.' });
      return;
    }
    const code = `SS-${crypto.randomBytes(2).toString('hex').toUpperCase()}${Math.floor(10 + Math.random() * 89)}`;
    const member = req.body?.member || {
      id: ws,
      name: 'Student',
      studentClass: 'Class 10',
      boardOrExam: 'CBSE',
      weeklyMinutes: 0,
      quizAvgPercent: 0,
      streakDays: 0,
      isFocusingNow: false,
    };
    const group = await store.saveGroup({
      code,
      name,
      targetWeeklyMinutes: Number(req.body?.targetWeeklyMinutes || 900),
      members: [member],
      messages: [
        {
          id: `msg_${Date.now()}`,
          author: member.name,
          text: `Created group "${name}" — share code ${code} with friends!`,
          timestamp: new Date().toTimeString().slice(0, 5),
        },
      ],
    });
    res.status(201).json({ group });
  });

  app.post('/api/groups/:code/join', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const code = String(req.params.code || '').trim().toUpperCase();
    let group = await store.getGroup(code);
    if (!group && code === 'SS-10CBSE') {
      group = defaultDemoGroup();
    }
    if (!group) {
      res.status(404).json({ error: 'Group code not found.' });
      return;
    }
    const member = req.body?.member;
    if (!member || !member.id) {
      res.status(400).json({ error: 'Missing member details.' });
      return;
    }
    const others = (group.members || []).filter((m) => m.id !== member.id);
    group.members = [...others, member];
    await store.saveGroup(group);
    res.json({ group });
  });

  app.post('/api/groups/:code/message', async (req, res) => {
    const ws = requireWorkspaceId(req, res);
    if (!ws) return;
    const code = String(req.params.code || '').trim().toUpperCase();
    const group = await store.getGroup(code);
    if (!group) {
      res.status(404).json({ error: 'Group not found.' });
      return;
    }
    const text = String(req.body?.text || '').trim();
    const author = String(req.body?.author || 'Student').trim();
    if (!text) {
      res.status(400).json({ error: 'Message cannot be blank.' });
      return;
    }
    group.messages = [
      ...(group.messages || []).slice(-29),
      {
        id: `msg_${Date.now()}`,
        author,
        text,
        timestamp: new Date().toTimeString().slice(0, 5),
      },
    ];
    await store.saveGroup(group);
    res.status(201).json({ group });
  });

  if (webDistDir && fs.existsSync(webDistDir)) {
    app.use(express.static(webDistDir));
  }

  return app;
}
