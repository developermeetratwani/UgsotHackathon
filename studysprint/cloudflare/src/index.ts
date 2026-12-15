import { env } from "cloudflare:workers";

const ISO_RE = /^(\d{4})-(\d{2})-(\d{2})$/;
const encoder = new TextEncoder();

function jsonResponse(data: unknown, status = 200): Response {
	return new Response(JSON.stringify(data), {
		status,
		headers: {
			"Content-Type": "application/json; charset=utf-8",
			...corsHeaders(),
		},
	});
}

function htmlResponse(html: string, status = 200): Response {
	return new Response(html, {
		status,
		headers: {
			"Content-Type": "text/html; charset=utf-8",
			...corsHeaders(),
		},
	});
}

function corsHeaders(): Record<string, string> {
	return {
		"Access-Control-Allow-Origin": "*",
		"Access-Control-Allow-Methods": "GET,POST,PUT,DELETE,OPTIONS",
		"Access-Control-Allow-Headers": "Content-Type,X-Workspace-Id",
	};
}

function escapeHtml(str: unknown): string {
	return String(str ?? "")
		.replaceAll("&", "&amp;")
		.replaceAll("<", "&lt;")
		.replaceAll(">", "&gt;")
		.replaceAll('"', "&quot;");
}

function isValidCalendarDate(raw: unknown): boolean {
	if (typeof raw !== "string") return false;
	const m = ISO_RE.exec(raw.trim());
	if (!m) return false;
	const y = Number(m[1]);
	const mo = Number(m[2]);
	const d = Number(m[3]);
	if (y < 2000 || y > 2100 || mo < 1 || mo > 12 || d < 1 || d > 31) return false;
	const dt = new Date(Date.UTC(y, mo - 1, d));
	return dt.getUTCFullYear() === y && dt.getUTCMonth() === mo - 1 && dt.getUTCDate() === d;
}

function localTodayIso(): string {
	// Edge workers execute in UTC; allow up to UTC+14:00 so users in IST/APAC can log "today" accurately.
	return new Date(Date.now() + 14 * 60 * 60 * 1000).toISOString().slice(0, 10);
}

function validateSessionInput(body: Record<string, unknown>, todayIso = localTodayIso()): string | null {
	if (!body || typeof body !== "object") return "Invalid JSON payload.";
	const date = typeof body.date === "string" ? body.date.trim() : "";
	const subject = typeof body.subject === "string" ? body.subject.trim() : "";
	const minutes = Number(body.minutes);
	const confidence = Number(body.confidence);

	if (!isValidCalendarDate(date)) return "Invalid or impossible calendar date.";
	if (date > todayIso) return "Study date cannot be in the future.";
	if (subject.length < 2 || subject.length > 50) {
		return "Subject must be between 2 and 50 characters.";
	}
	if (!Number.isInteger(minutes) || minutes <= 0 || minutes > 1440) {
		return "Minutes must be a whole number between 1 and 1440.";
	}
	if (!Number.isInteger(confidence) || confidence < 1 || confidence > 5) {
		return "Confidence must be an integer from 1 to 5.";
	}
	return null;
}

function bytesToHex(bytes: Uint8Array): string {
	return Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("");
}

function randomHex(byteLength: number): string {
	const bytes = new Uint8Array(byteLength);
	crypto.getRandomValues(bytes);
	return bytesToHex(bytes);
}

async function hashPassword(password: string, salt = randomHex(16)) {
	const keyMaterial = await crypto.subtle.importKey(
		"raw",
		encoder.encode(password),
		"PBKDF2",
		false,
		["deriveBits"],
	);
	const bits = await crypto.subtle.deriveBits(
		{
			name: "PBKDF2",
			salt: encoder.encode(salt),
			iterations: 100000,
			hash: "SHA-256",
		},
		keyMaterial,
		256,
	);
	return { salt, hash: bytesToHex(new Uint8Array(bits)) };
}

function constantTimeEqualHex(a: string, b: string): boolean {
	if (a.length !== b.length) return false;
	let diff = 0;
	for (let i = 0; i < a.length; i += 1) {
		diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
	}
	return diff === 0;
}

async function verifyPassword(
	password: string,
	salt: string,
	expectedHash: string,
): Promise<boolean> {
	if (!salt || !expectedHash) return false;
	const derived = await hashPassword(password, salt);
	return constantTimeEqualHex(derived.hash, expectedHash);
}

async function hmacSha256Hex(secret: string, message: string): Promise<string> {
	const key = await crypto.subtle.importKey(
		"raw",
		encoder.encode(secret),
		{ name: "HMAC", hash: "SHA-256" },
		false,
		["sign"],
	);
	const sig = await crypto.subtle.sign("HMAC", key, encoder.encode(message));
	return bytesToHex(new Uint8Array(sig));
}

function getOptionalSecret(name: string): string {
	const value = Reflect.get(env, name);
	return typeof value === "string" ? value.trim() : "";
}

function buildLocalCoachReply(summary: Record<string, unknown>): string {
	const subjects = Array.isArray(summary?.subjects)
		? (summary.subjects as Array<Record<string, unknown>>)
		: [];
	const neglected = [...subjects].sort(
		(a, b) => Number(b.daysSinceStudied || 0) - Number(a.daysSinceStudied || 0),
	);
	const weakest = [...subjects].sort(
		(a, b) => Number(a.avgConfidence || 5) - Number(b.avgConfidence || 5),
	);

	const lines: string[] = [];
	if (neglected[0] && Number(neglected[0].daysSinceStudied) >= 3) {
		lines.push(
			`1. Priority Revival: Study ${neglected[0].subject} for 35-45 mins today (untouched for ${neglected[0].daysSinceStudied} days).`,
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
		lines.push("3. Weekly Target Met: Use bonus sessions for past-paper mocks.");
	}
	return lines.join("\n");
}

function defaultDemoGroup() {
	return {
		code: "SS-10CBSE",
		name: "Class 10 CBSE Sprint Squad",
		targetWeeklyMinutes: 1200,
		members: [
			{
				id: "demo_kabir",
				name: "Kabir (Sample)",
				studentClass: "Class 10",
				boardOrExam: "CBSE",
				weeklyMinutes: 210,
				quizAvgPercent: 85,
				streakDays: 3,
				isFocusingNow: true,
			},
			{
				id: "demo_ananya",
				name: "Ananya (Sample)",
				studentClass: "Class 10",
				boardOrExam: "CBSE",
				weeklyMinutes: 195,
				quizAvgPercent: 90,
				streakDays: 4,
				isFocusingNow: false,
			},
			{
				id: "demo_aarav",
				name: "Aarav (Sample)",
				studentClass: "Class 10",
				boardOrExam: "JEE Foundation",
				weeklyMinutes: 140,
				quizAvgPercent: 75,
				streakDays: 2,
				isFocusingNow: false,
			},
		],
		messages: [
			{
				id: "m1",
				author: "Kabir (Sample)",
				text: "Starting a 25m Science revision sprint — join in!",
				timestamp: "19:40",
			},
			{
				id: "m2",
				author: "Ananya (Sample)",
				text: "Scored 4/4 on Maths Quadratic quiz!",
				timestamp: "20:05",
			},
		],
	};
}

function requireWorkspaceId(request: Request, url: URL): string | Response {
	const ws = request.headers.get("X-Workspace-Id") || url.searchParams.get("workspaceId") || "";
	const trimmed = ws.trim();
	if (trimmed.length < 4 || trimmed.length > 80) {
		return jsonResponse({ error: "Missing or invalid X-Workspace-Id header." }, 400);
	}
	return trimmed;
}

async function readJsonBody(request: Request): Promise<Record<string, unknown>> {
	try {
		const parsed = await request.json();
		return parsed && typeof parsed === "object" ? (parsed as Record<string, unknown>) : {};
	} catch {
		return {};
	}
}

async function kvGetJson<T>(key: string): Promise<T | null> {
	return await env.STUDY_KV.get<T>(key, "json");
}

async function kvPutJson(key: string, value: unknown): Promise<void> {
	await env.STUDY_KV.put(key, JSON.stringify(value));
}

function renderAuthHtml(initialMode: "login" | "signup" = "login"): string {
	return `<!DOCTYPE html>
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
    h1 { margin: 0.75rem 0 0.35rem; font-size: clamp(1.5rem, 3.2vw, 2rem); line-height: 1.2; }
    .subtitle { margin: 0 0 1.25rem; color: var(--muted); font-size: 0.95rem; }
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
    .tab-btn[aria-selected="true"] { background: var(--accent); color: var(--accent-ink); }
    .field { margin-bottom: 1rem; }
    .grid-2 { display: grid; grid-template-columns: repeat(auto-fit, minmax(11rem, 1fr)); gap: 0.75rem; }
    label { display: block; font-weight: 700; font-size: 0.9rem; margin-bottom: 0.35rem; }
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
    .pwd-row { display: flex; gap: 0.5rem; align-items: stretch; }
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
    .error-msg { display: none; margin-top: 0.35rem; color: var(--error); font-size: 0.85rem; font-weight: 600; }
    input[aria-invalid="true"] + .error-msg,
    .pwd-row[data-invalid="true"] + .error-msg { display: block; }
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
    input:focus-visible, select:focus-visible, button:focus-visible, a:focus-visible { outline: 3px solid var(--text); outline-offset: 2px; }
    .status-box { margin-top: 0.9rem; padding: 0.75rem; border-radius: 0.75rem; font-weight: 600; display: none; }
    .status-box[data-type="error"] { display: block; background: rgba(185, 28, 28, 0.12); color: var(--error); border: 1px solid var(--error); }
    .status-box[data-type="ok"] { display: block; background: rgba(21, 128, 61, 0.12); color: var(--ok); border: 1px solid var(--ok); }
    .visually-hidden { position: absolute; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%); white-space: nowrap; }
    @media (forced-colors: active) { main, .tabs, input, select, button, .guest-link, .status-box { border: 2px solid CanvasText; } }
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
    let mode = '${initialMode}';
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
    function validateField(el, valid) { el.setAttribute('aria-invalid', valid ? 'false' : 'true'); return valid; }
    emailInput.addEventListener('blur', () => validateField(emailInput, emailInput.checkValidity()));
    pwdInput.addEventListener('blur', () => {
      const ok = pwdInput.value.length >= 6;
      pwdInput.setAttribute('aria-invalid', ok ? 'false' : 'true');
      pwdRow.dataset.invalid = ok ? 'false' : 'true';
    });
    nameInput.addEventListener('blur', () => { if (mode === 'signup') validateField(nameInput, nameInput.value.trim().length >= 2); });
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
        ? { name: nameInput.value.trim(), email: emailInput.value.trim(), password: pwdInput.value, role: document.getElementById('role').value, studentClass: document.getElementById('studentClass').value, boardOrExam: document.getElementById('boardOrExam').value }
        : { email: emailInput.value.trim(), password: pwdInput.value };
      const res = await fetch(mode === 'signup' ? '/api/auth/signup' : '/api/auth/login', {
        method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload)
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
</html>`;
}

function renderShareHtml(snapshot: Record<string, unknown>): string {
	const s = (snapshot.summary || {}) as Record<string, unknown>;
	const subjects = Array.isArray(s.subjects) ? (s.subjects as Array<Record<string, unknown>>) : [];
	const rows = subjects
		.map(
			(sub) =>
				`<tr><td>${escapeHtml(sub.subject)}</td><td>${escapeHtml(sub.hours)}h</td><td>${escapeHtml(sub.confidence)}/5</td></tr>`,
		)
		.join("");

	return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="light dark">
<title>StudySprint Snapshot — ${escapeHtml(snapshot.alias)}</title>
<style>
  :root { color-scheme: light dark; --bg: #fff7ed; --surface: #ffffff; --border: #fed7aa; --text: #0f172a; --muted: #475569; --accent: #b83a06; --pill-bg: #ffedd5; }
  @media (prefers-color-scheme: dark) { :root { --bg: #0f172a; --surface: #1e293b; --border: #9a3412; --text: #f8fafc; --muted: #cbd5e1; --accent: #fb923c; --pill-bg: #431407; } }
  * { box-sizing: border-box; }
  body { font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; background: var(--bg); color: var(--text); margin: 0; min-height: 100dvh; padding: clamp(1rem, 4vw, 2.25rem); line-height: 1.5; }
  .card { max-width: 40rem; margin: 0 auto; background: var(--surface); border: 2px solid var(--border); border-radius: 1.25rem; padding: clamp(1.25rem, 4vw, 2rem); box-shadow: 0 12px 32px rgba(15, 23, 42, 0.08); }
  .tag { display: inline-flex; align-items: center; gap: 0.4rem; background: var(--pill-bg); color: var(--accent); border: 1px solid var(--border); padding: 0.3rem 0.75rem; border-radius: 999px; font-weight: 800; font-size: 0.8rem; }
  h1 { margin: 0.75rem 0 0.5rem; color: var(--accent); font-size: clamp(1.4rem, 3vw, 1.9rem); }
  .stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(10rem, 1fr)); gap: 0.75rem; margin: 1rem 0 1.25rem; }
  .stat { padding: 0.75rem 0.9rem; border-radius: 0.85rem; background: var(--pill-bg); border: 1px solid var(--border); }
  .stat-label { font-size: 0.78rem; color: var(--muted); font-weight: 700; display: block; }
  .stat-val { font-size: 1.1rem; font-weight: 800; color: var(--text); }
  .table-wrap { overflow-x: auto; }
  table { width: 100%; border-collapse: collapse; margin-top: 0.5rem; }
  th, td { text-align: left; padding: 0.75rem 0.6rem; border-bottom: 1px solid var(--border); }
  th { font-size: 0.85rem; color: var(--muted); text-transform: uppercase; letter-spacing: 0.03em; }
  @media (forced-colors: active) { .card, .tag, .stat { border: 2px solid CanvasText; } }
</style>
</head>
<body>
  <main class="card" role="main">
    <span class="tag"><span aria-hidden="true">&#128202;</span> Read-Only StudySprint Progress</span>
    <h1>${escapeHtml(snapshot.alias)}</h1>
    <div class="stats">
      <div class="stat"><span class="stat-label">Last 7 Days / Goal</span><span class="stat-val">${escapeHtml(s.last7DaysHours || "0")}h / ${escapeHtml(s.weeklyGoalHours || "10")}h</span></div>
      <div class="stat"><span class="stat-label">Study Streak</span><span class="stat-val">${escapeHtml(s.streakDays || 0)} days</span></div>
      <div class="stat"><span class="stat-label">Weakest Subject</span><span class="stat-val">${escapeHtml(s.weakestSubject || "None")}</span></div>
    </div>
    <div class="table-wrap">
      <table>
        <thead><tr><th scope="col">Subject</th><th scope="col">7-Day Hours</th><th scope="col">Avg Confidence</th></tr></thead>
        <tbody>${rows || '<tr><td colspan="3">No sessions logged yet.</td></tr>'}</tbody>
      </table>
    </div>
  </main>
</body>
</html>`;
}

function renderDownloadHtml(): string {
	return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="color-scheme" content="light dark">
  <title>Download StudySprint Android App (.apk)</title>
  <style>
    :root { color-scheme: light dark; --bg: #fff7ed; --surface: #ffffff; --border: #fed7aa; --text: #0f172a; --muted: #475569; --accent: #b83a06; --accent-ink: #ffffff; }
    @media (prefers-color-scheme: dark) { :root { --bg: #0f172a; --surface: #1e293b; --border: #9a3412; --text: #f8fafc; --muted: #cbd5e1; --accent: #fb923c; --accent-ink: #0f172a; } }
    * { box-sizing: border-box; }
    body { margin: 0; min-height: 100dvh; display: grid; place-items: center; padding: clamp(1rem, 4vw, 2rem); font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; background: var(--bg); color: var(--text); line-height: 1.5; }
    main { width: min(100%, 34rem); background: var(--surface); border: 2px solid var(--border); border-radius: 1.25rem; padding: clamp(1.25rem, 4vw, 2rem); box-shadow: 0 16px 40px rgba(15, 23, 42, 0.08); }
    h1 { margin: 0 0 0.5rem; font-size: clamp(1.4rem, 3vw, 1.9rem); color: var(--accent); }
    .btn { display: grid; place-items: center; min-height: 48px; margin: 1rem 0; padding: 0.75rem 1rem; border-radius: 0.85rem; background: var(--accent); color: var(--accent-ink); font-weight: 800; text-decoration: none; text-align: center; }
    .sec { display: grid; place-items: center; min-height: 44px; padding: 0.65rem 1rem; border-radius: 0.85rem; border: 2px solid var(--border); color: var(--accent); font-weight: 700; text-decoration: none; }
    ol { padding-left: 1.25rem; color: var(--muted); }
    li { margin-bottom: 0.45rem; }
    @media (forced-colors: active) { main, .btn, .sec { border: 2px solid CanvasText; } }
  </style>
</head>
<body>
  <main role="main">
    <h1>StudySprint Android App (.apk)</h1>
    <p>Install the native Android app to block Instagram, YouTube Shorts, Snapchat, and distracting apps using Focus Shield.</p>
    <a class="btn" href="/downloads/studysprint.apk" download="StudySprint.apk">Click Here to Download StudySprint.apk (22.6 MB)</a>
    <ol>
      <li>Tap <strong>Download StudySprint.apk</strong> and install the APK.</li>
      <li>Open StudySprint -> <strong>Focus</strong> tab -> tap <strong>1. Enable Accessibility Shield</strong> (if Android shows "Restricted setting", tap <strong>Open App Info -> 3 dots (&#8942;) -> Allow restricted settings</strong>).</li>
      <li>Turn on <strong>Always-On App Blocker</strong> or tap <strong>Start Sprint</strong> to lock Instagram immediately.</li>
    </ol>
    <a class="sec" href="/">Back to StudySprint Web App</a>
  </main>
</body>
</html>`;
}

export default {
	async fetch(request: Request): Promise<Response> {
		const url = new URL(request.url);
		const path = url.pathname;
		const method = request.method.toUpperCase();

		if (method === "OPTIONS") {
			return new Response(null, { status: 204, headers: corsHeaders() });
		}

		try {
			const groqKey = getOptionalSecret("GROQ_API_KEY");
			const razorpayId = getOptionalSecret("RAZORPAY_KEY_ID");
			const razorpaySecret = getOptionalSecret("RAZORPAY_KEY_SECRET");

			if (method === "GET" && path === "/api/health") {
				return jsonResponse({
					ok: true,
					service: "StudySprint API",
					database: "Cloudflare Workers KV",
					groqConfigured: Boolean(groqKey),
					razorpayTestConfigured: Boolean(razorpayId && razorpaySecret),
				});
			}

			if (method === "GET" && (path === "/auth" || path === "/login" || path === "/signup")) {
				return htmlResponse(renderAuthHtml(path === "/signup" ? "signup" : "login"));
			}

			if (method === "GET" && (path === "/download" || path === "/apk")) {
				return htmlResponse(renderDownloadHtml());
			}

			if (method === "POST" && path === "/api/auth/signup") {
				const body = await readJsonBody(request);
				const name = String(body.name || "").trim();
				const email = String(body.email || "").trim().toLowerCase();
				const password = String(body.password || "");
				const role = body.role === "Parent" ? "Parent" : "Student";
				const studentClass = String(body.studentClass || "Class 10").trim();
				const boardOrExam = String(body.boardOrExam || "CBSE").trim();
				const reqWs = String(request.headers.get("X-Workspace-Id") || body.workspaceId || "").trim();
				const workspaceId =
					reqWs.length >= 4 && reqWs.length <= 80 ? reqWs : `ws_${randomHex(5)}`;

				if (name.length < 2) {
					return jsonResponse({ error: "Please enter your full name (at least 2 characters)." }, 400);
				}
				if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
					return jsonResponse({ error: "Enter a valid email address." }, 400);
				}
				if (password.length < 6) {
					return jsonResponse({ error: "Password must be at least 6 characters." }, 400);
				}

				const existing = await kvGetJson<Record<string, unknown>>(`user:${email}`);
				if (existing) {
					return jsonResponse({ error: "An account with this email already exists. Please sign in." }, 409);
				}

				const { salt, hash } = await hashPassword(password);
				const saved = {
					name,
					email,
					role,
					studentClass,
					boardOrExam,
					workspaceId,
					salt,
					hash,
					createdAt: new Date().toISOString(),
				};
				await kvPutJson(`user:${email}`, saved);

				return jsonResponse(
					{
						ok: true,
						user: { name, email, role, studentClass, boardOrExam, workspaceId },
					},
					201,
				);
			}

			if (method === "POST" && path === "/api/auth/login") {
				const body = await readJsonBody(request);
				const email = String(body.email || "").trim().toLowerCase();
				const password = String(body.password || "");
				if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || !password) {
					return jsonResponse({ error: "Enter both a valid email address and password." }, 400);
				}

				const user = await kvGetJson<{
					name: string;
					email: string;
					role: string;
					studentClass: string;
					boardOrExam: string;
					workspaceId: string;
					salt: string;
					hash: string;
				}>(`user:${email}`);

				if (!user || !(await verifyPassword(password, user.salt, user.hash))) {
					return jsonResponse({ error: "Invalid email or password." }, 401);
				}

				return jsonResponse({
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
			}

			if (method === "GET" && path === "/api/workspace") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const workspace = await kvGetJson(`ws:${ws}`);
				return jsonResponse({ workspaceId: ws, workspace });
			}

			if (method === "PUT" && path === "/api/workspace") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const payload = await readJsonBody(request);
				if (!Array.isArray(payload.sessions)) {
					return jsonResponse({ error: "Workspace payload must include sessions array." }, 400);
				}
				for (const ses of payload.sessions as Array<Record<string, unknown>>) {
					const err = validateSessionInput(ses);
					if (err) {
						return jsonResponse({ error: `Session validation failed: ${err}` }, 400);
					}
				}
				await kvPutJson(`ws:${ws}`, payload);
				return jsonResponse({ ok: true, workspaceId: ws, workspace: payload });
			}

			if (method === "POST" && path === "/api/sessions") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const body = await readJsonBody(request);
				const err = validateSessionInput(body);
				if (err) return jsonResponse({ error: err }, 400);
				const current = (await kvGetJson<{ sessions?: unknown[]; weeklyGoalHours?: number }>(`ws:${ws}`)) || {
					sessions: [],
					weeklyGoalHours: 10,
				};
				const session = {
					id: body.id || `ses_${Date.now()}`,
					date: String(body.date).trim(),
					subject: String(body.subject).trim(),
					topic: typeof body.topic === "string" ? body.topic.trim() : "",
					minutes: Number(body.minutes),
					confidence: Number(body.confidence),
					tag: typeof body.tag === "string" ? body.tag : "None",
					focusIntegrity: Number(body.focusIntegrity ?? 100),
					distractionCount: Number(body.distractionCount ?? 0),
					createdAt: Number(body.createdAt ?? Date.now()),
				};
				current.sessions = [session, ...(current.sessions || [])];
				await kvPutJson(`ws:${ws}`, current);
				return jsonResponse({ ok: true, session }, 201);
			}

			if (method === "POST" && path === "/api/focus-status") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const body = await readJsonBody(request);
				const status = {
					active: Boolean(body.active),
					subject: typeof body.subject === "string" ? body.subject : "",
					blockedDomains: Array.isArray(body.blockedDomains) ? body.blockedDomains : [],
					blockShorts: body.blockShorts !== false,
				};
				await kvPutJson(`focus:${ws}`, status);
				return jsonResponse({ ok: true, status });
			}

			if (method === "GET" && path === "/api/focus-status") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const status = (await kvGetJson(`focus:${ws}`)) || {
					active: false,
					subject: "",
					blockedDomains: [],
					blockShorts: true,
				};
				return jsonResponse(status);
			}

			if (method === "POST" && path === "/api/coach/ask") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const body = await readJsonBody(request);
				const question = typeof body.question === "string" ? body.question.trim() : "";
				const summary = (body.summary || {}) as Record<string, unknown>;
				const fallback = buildLocalCoachReply(summary);

				if (!groqKey) {
					return jsonResponse({ source: "local", reply: fallback });
				}

				try {
					const apiRes = await fetch("https://api.groq.com/openai/v1/chat/completions", {
						method: "POST",
						headers: {
							Authorization: `Bearer ${groqKey}`,
							"Content-Type": "application/json",
						},
						body: JSON.stringify({
							model: "llama-3.3-70b-versatile",
							temperature: 0.4,
							max_tokens: 320,
							messages: [
								{
									role: "system",
									content:
										"You are StudySprint Coach, a concise student study advisor. Give 3 practical, data-backed bullet points referencing the student’s exact subjects, hours, confidence ratings, and exam deadlines.",
								},
								{
									role: "user",
									content: `Student Metrics: ${JSON.stringify(summary)}\nQuestion: ${question || "What should I study next?"}`,
								},
							],
						}),
					});
					if (apiRes.ok) {
						const json = (await apiRes.json()) as {
							choices?: Array<{ message?: { content?: string } }>;
						};
						const reply = json?.choices?.[0]?.message?.content?.trim();
						if (reply) return jsonResponse({ source: "groq", reply });
					}
				} catch (err) {
					console.error(JSON.stringify({ event: "groq_coach_error", message: String(err) }));
				}
				return jsonResponse({ source: "local", reply: fallback });
			}

			if (method === "POST" && path === "/api/pledge/create-order") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const body = await readJsonBody(request);
				const amountInr = Number(body.amountInr);
				if (!Number.isFinite(amountInr) || amountInr < 10 || amountInr > 5000) {
					return jsonResponse({ error: "Pledge amount must be between ₹10 and ₹5,000." }, 400);
				}
				const amountPaise = Math.round(amountInr * 100);
				if (razorpayId && razorpaySecret) {
					try {
						const auth = btoa(`${razorpayId}:${razorpaySecret}`);
						const rzRes = await fetch("https://api.razorpay.com/v1/orders", {
							method: "POST",
							headers: { Authorization: `Basic ${auth}`, "Content-Type": "application/json" },
							body: JSON.stringify({
								amount: amountPaise,
								currency: "INR",
								receipt: `ss_${Date.now()}`,
								notes: { workspaceId: ws, mode: "test_focus_pledge" },
							}),
						});
						if (rzRes.ok) {
							const order = (await rzRes.json()) as { id: string };
							return jsonResponse(
								{
									mode: "razorpay_test",
									orderId: order.id,
									keyId: razorpayId,
									amountPaise,
									message: "Razorpay Test Mode order created.",
								},
								201,
							);
						}
					} catch (err) {
						console.error(JSON.stringify({ event: "razorpay_order_error", message: String(err) }));
					}
				}
				return jsonResponse(
					{
						mode: "sandbox",
						orderId: `order_sandbox_${Date.now()}`,
						keyId: razorpayId || null,
						amountPaise,
						message: "Sandbox test order ready.",
					},
					201,
				);
			}

			if (method === "POST" && path === "/api/pledge/verify") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const body = await readJsonBody(request);
				const orderId = String(body.orderId || "");
				const paymentId = String(body.paymentId || "");
				const signature = String(body.signature || "");
				if (!orderId || !paymentId) {
					return jsonResponse({ error: "Missing orderId or paymentId." }, 400);
				}
				if (razorpaySecret && signature && signature !== "sandbox_verified") {
					const expected = await hmacSha256Hex(razorpaySecret, `${orderId}|${paymentId}`);
					if (!constantTimeEqualHex(expected, signature)) {
						return jsonResponse({ error: "Invalid Razorpay signature." }, 400);
					}
				}
				return jsonResponse({ ok: true, verified: true, orderId, paymentId });
			}

			if (method === "POST" && path === "/api/share") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const body = await readJsonBody(request);
				const shareId = randomHex(5);
				const alias =
					typeof body.alias === "string" && body.alias.trim()
						? body.alias.trim()
						: "Student (Sample)";
				await kvPutJson(`share:${shareId}`, {
					workspaceId: ws,
					alias,
					summary: body.summary || {},
					createdAt: new Date().toISOString(),
				});
				return jsonResponse({ shareId }, 201);
			}

			if (method === "GET" && path.startsWith("/share/")) {
				const shareId = path.slice("/share/".length).trim();
				const snapshot = await kvGetJson<Record<string, unknown>>(`share:${shareId}`);
				if (!snapshot) {
					return htmlResponse("<h1>Snapshot not found</h1>", 404);
				}
				return htmlResponse(renderShareHtml(snapshot));
			}

			if (method === "POST" && path === "/api/quiz/generate") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const body = await readJsonBody(request);
				const subject = String(body.subject || "General").trim();
				const topic = String(body.topic || subject).trim();
				const studentClass = String(body.studentClass || "Class 10").trim();
				const boardOrExam = String(body.boardOrExam || "CBSE").trim();
				const count = Math.min(Math.max(Number(body.count || 4), 3), 6);

				if (!groqKey) return jsonResponse({ source: "local", questions: [] });

				try {
					const apiRes = await fetch("https://api.groq.com/openai/v1/chat/completions", {
						method: "POST",
						headers: {
							Authorization: `Bearer ${groqKey}`,
							"Content-Type": "application/json",
						},
						body: JSON.stringify({
							model: "llama-3.3-70b-versatile",
							temperature: 0.3,
							response_format: { type: "json_object" },
							messages: [
								{
									role: "system",
									content:
										'Generate exam-accurate multiple choice practice questions in JSON: {"questions":[{"id":"q1","question":"...","options":["A","B","C","D"],"correctIndex":0,"explanation":"..."}]}. Return valid JSON only.',
								},
								{
									role: "user",
									content: `Create ${count} MCQ practice questions for a ${studentClass} (${boardOrExam}) student on Subject: "${subject}", Topic: "${topic}". Keep options concise and include clear 1-sentence explanations.`,
								},
							],
						}),
					});
					if (apiRes.ok) {
						const json = (await apiRes.json()) as {
							choices?: Array<{ message?: { content?: string } }>;
						};
						const raw = json?.choices?.[0]?.message?.content;
						if (raw) {
							const parsed = JSON.parse(raw) as { questions?: unknown[] };
							if (Array.isArray(parsed.questions) && parsed.questions.length > 0) {
								return jsonResponse({ source: "groq", questions: parsed.questions });
							}
						}
					}
				} catch (err) {
					console.error(JSON.stringify({ event: "groq_quiz_error", message: String(err) }));
				}
				return jsonResponse({ source: "local", questions: [] });
			}

			if (method === "POST" && path === "/api/groups") {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const body = await readJsonBody(request);
				const name = String(body.name || "").trim();
				if (name.length < 3) {
					return jsonResponse({ error: "Group name must be at least 3 characters." }, 400);
				}
				const code = `SS-${randomHex(3).toUpperCase()}`;
				const member = body.member || {
					id: ws,
					name: "Student",
					studentClass: "Class 10",
					boardOrExam: "CBSE",
					weeklyMinutes: 0,
					quizAvgPercent: 0,
					streakDays: 0,
					isFocusingNow: false,
				};
				const group = {
					code,
					name,
					targetWeeklyMinutes: Number(body.targetWeeklyMinutes || 900),
					members: [member],
					messages: [
						{
							id: `msg_${Date.now()}`,
							author: (member as { name?: string }).name || "Student",
							text: `Created group "${name}" — share code ${code} with friends!`,
							timestamp: new Date().toTimeString().slice(0, 5),
						},
					],
				};
				await kvPutJson(`group:${code}`, group);
				return jsonResponse({ group }, 201);
			}

			const groupJoinMatch = /^\/api\/groups\/([^/]+)\/join$/.exec(path);
			if (method === "POST" && groupJoinMatch) {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const code = decodeURIComponent(groupJoinMatch[1]).trim().toUpperCase();
				let group = await kvGetJson<{
					code: string;
					name: string;
					targetWeeklyMinutes: number;
					members: Array<{ id: string }>;
					messages: unknown[];
				}>(`group:${code}`);
				if (!group && code === "SS-10CBSE") {
					group = defaultDemoGroup();
				}
				if (!group) return jsonResponse({ error: "Group code not found." }, 404);
				const body = await readJsonBody(request);
				const member = body.member as { id?: string } | undefined;
				if (!member || !member.id) {
					return jsonResponse({ error: "Missing member details." }, 400);
				}
				const others = (group.members || []).filter((m) => m.id !== member.id);
				group.members = [...others, member as { id: string }];
				await kvPutJson(`group:${code}`, group);
				return jsonResponse({ group });
			}

			const groupMsgMatch = /^\/api\/groups\/([^/]+)\/message$/.exec(path);
			if (method === "POST" && groupMsgMatch) {
				const ws = requireWorkspaceId(request, url);
				if (ws instanceof Response) return ws;
				const code = decodeURIComponent(groupMsgMatch[1]).trim().toUpperCase();
				let group = await kvGetJson<{
					code: string;
					name: string;
					targetWeeklyMinutes: number;
					members: unknown[];
					messages: unknown[];
				}>(`group:${code}`);
				if (!group && code === "SS-10CBSE") {
					group = defaultDemoGroup();
				}
				if (!group) return jsonResponse({ error: "Group not found." }, 404);
				const body = await readJsonBody(request);
				const text = String(body.text || "").trim();
				const author = String(body.author || "Student").trim();
				if (!text) return jsonResponse({ error: "Message cannot be blank." }, 400);
				group.messages = [
					...(group.messages || []).slice(-29),
					{
						id: `msg_${Date.now()}`,
						author,
						text,
						timestamp: new Date().toTimeString().slice(0, 5),
					},
				];
				await kvPutJson(`group:${code}`, group);
				return jsonResponse({ group }, 201);
			}

			const groupGetMatch = /^\/api\/groups\/([^/]+)$/.exec(path);
			if (method === "GET" && groupGetMatch) {
				const code = decodeURIComponent(groupGetMatch[1]).trim().toUpperCase();
				let group = await kvGetJson(`group:${code}`);
				if (!group && code === "SS-10CBSE") {
					group = defaultDemoGroup();
					await kvPutJson(`group:${code}`, group);
				}
				if (!group) return jsonResponse({ error: "Study group not found." }, 404);
				return jsonResponse({ group });
			}

			return await env.ASSETS.fetch(request);
		} catch (err) {
			console.error(
				JSON.stringify({ event: "worker_unhandled_error", path, message: String(err) }),
			);
			return jsonResponse({ error: "Internal server error." }, 500);
		}
	},
} satisfies ExportedHandler<Env>;
