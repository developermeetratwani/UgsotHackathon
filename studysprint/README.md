# StudySprint — Smart Study Planner & Focus Shield

**StudySprint** is a mobile-friendly **Flutter Web & Android** study planner with a **Regain-style Distraction Shield**, built for **IAIB 2026**. It turns daily study logs into clear subject insights, date-based smart alerts, spaced-repetition revision schedules, and distraction-guarded focus sprints — with **zero login required** for judges.

---

## Mandatory Features (`F1–F6`)

* **F1 — Add an entry**: Validated study session form (`Date`, `Subject`, `Topic`, `Minutes studied`, `Confidence 1–5`, `Concept Tag`). Rejects blank subjects, negative/zero minutes, impossible calendar dates (e.g. `2026-02-30`), and future dates.
* **F2 — Saved history**: Displays all saved sessions **newest first**, persisted in browser `localStorage` (via `shared_preferences`) with optional backend sync.
* **F3 — Edit & delete**: Edit any entry via a validated bottom sheet or delete immediately with an **Undo** snackbar; all charts, totals, progress, and alerts recalculate instantly.
* **F4 — Filter & search**: Search by subject/topic/tag, filter by subject, `"Weak Concepts"` / concept tag, and date range (`From` / `To` + `All / 7D / 30D` presets), plus CSV export.
* **F5 — Goal & dashboard**: Editable weekly study-hours target (`> 0`, `<= 168`), last-7-days total hours, horizontal **Study Time per Subject** bar chart, **Weakest Subject** card, and goal progress bar.
* **F6 — Smart alerts**:
  * **Date-based neglect check**: e.g., *"You haven’t studied Science for 3 days. Time to revise it!"* (disappears immediately when a recent Science session is logged).
  * **Weekly target gap**: e.g., *"You’re 7 hours short of this week’s target."*
  * **Exam & weak-subject reminders**.

---

## Extended MVPs & Regain-Inspired Focus Features

1. **Focus Lock Pomodoro + Tab/App Switch Guard**: Countdown ring (`15/25/45/50m`), Web Audio chime, `Page Visibility` distraction switch counter, **Focus Integrity %**, and **Mind Dump** distraction scratchpad.
2. **Regain-Style App & Shorts Shield**:
   * **Web & Laptop**: Toggleable blocked apps/sites list, Reels/Shorts blocker toggle, live block preview intervention, and optional **Chrome Extension** (`extension/`) syncing via `/api/focus-status`.
   * **Android Native Bridge**: Kotlin `MethodChannel` (`MainActivity.kt`) using `UsageStatsManager` to monitor foreground distracting packages during active sprints.
3. **Spaced Repetition Revision Queue**: Schedules reviews (`+1d`, `+3d`, `+5d`, `+7d`) from session confidence ratings.
4. **Syllabus Chapter Tree & Confidence Trend Chart**: Expandable chapter completion + multi-session confidence line chart.
5. **Exam Countdowns & Weekly Timetable**: Exam date tracker with daily target minutes + Mon–Sun Planned vs Actual comparison.
6. **AI Study Coach & Mastery Badges**: Deterministic Local Study Coach out of the box, upgraded automatically to **Groq (`llama-3.3-70b-versatile`)** when `GROQ_API_KEY` is configured on the server.
7. **Weekly Focus Pledge (Razorpay Test Mode)**: Optional accountability pledge using Razorpay Test Mode orders (`server/`) or local sandbox fallback — zero real money charged.
8. **Read-Only Buddy/Mentor Share Link**: Backend generates anonymous read-only progress pages (`/share/:shareId`).

---

## Tech Stack & Tools Disclosure (IAIB 2026)

* **Frontend Framework**: Flutter (`3.29.3`) & Dart (`3.7.2`) — Material 3 Orange & White UI, `CustomPainter` charts
* **Packages**: `shared_preferences`, `http`, `web`
* **Backend Server (`server/`)**: Node.js (`v26`), Express (`5.x`), MongoDB driver (`mongodb` with automatic Local JSON Store fallback)
* **Optional Server Integrations**: Groq Chat Completions API, Razorpay Test Mode Orders API
* **Browser Companion (`extension/`)**: Chrome Manifest V3 extension
* **Testing**: `flutter test`, `flutter analyze`, Node built-in test runner (`node --test`)
* **AI Development Assistant**: Built with Google Antigravity

---

## Running Locally

### 1. Run the Flutter Web App + Backend Together
```bash
# Build Flutter Web release bundle
flutter pub get
flutter build web --release

# Start the Express backend (serves both /api/* and build/web on port 4000)
cd server
npm install
npm start
```
Open `http://localhost:4000` in an Incognito/Private browser window.

### 2. Optional Environment Variables (`server/.env`)
**Never commit `.env` or real API keys to GitHub.** Copy `server/.env.example` to `server/.env` (gitignored) or set environment variables in your hosting dashboard:
```env
PORT=4000
MONGODB_URI=your_mongodb_connection_string_optional
GROQ_API_KEY=your_groq_api_key_optional
RAZORPAY_KEY_ID=your_razorpay_test_key_id_optional
RAZORPAY_KEY_SECRET=your_razorpay_test_key_secret_optional
```
Without any environment variables set, StudySprint still runs completely out of the box using browser `localStorage`, the local JSON store, the Local Study Coach, and Sandbox Pledge mode.

### 3. Run Tests
```bash
flutter analyze
flutter test
cd server && npm test
```

---

## 2–3 Minute Demo Video Script Outline

* **0:00** — Introduce yourself and the problem (students lose track of study hours, weak subjects, and phone distractions).
* **0:20** — Explain who it helps (students preparing for unit tests/boards needing focus + balance).
* **0:50** — Demonstrate **F1–F6**: show Riya's alerts (`Science 3 days neglected`, `7 hours short`), log a `Science` session and show alerts & chart update immediately, filter/edit/delete in History, and refresh the page to prove persistence.
* **2:00** — Demo **Focus Shield & AI Coach**: start a Pomodoro Focus Lock, test the Regain block screen / Chrome blocker, and explain solving timezone-safe calendar date math & browser-sandbox vs native Android blocking.
* **2:40** — Share next steps (publishing the Android APK with `UsageStatsManager` overlay + automated exam syllabus import).
