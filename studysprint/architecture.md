# StudySprint — Technical Architecture

**Stack:** Flutter (`3.29+`) / Dart (`3.7+`) + Optional Pure-Dart `shelf` Backend  
**Design Principle (Minimalist / Ponytail-Inspired):** Zero heavy state-management or charting bloat. Prefer Flutter built-in `ChangeNotifier`/`ValueNotifier`, `CustomPainter` charts, `dart:core` math, and minimal vetted packages (`shared_preferences`, plus `http`/`shelf` only for backend sync).

---

## 1. High-Level System Architecture

StudySprint uses an **Offline-First Hybrid Architecture**:
1. **Browser Persistence First**: Works 100% standalone via `shared_preferences` (`localStorage` on Flutter Web) so static hosting (GitHub Pages / Vercel / Netlify) never fails for judges.
2. **Optional Full-Stack Dart Backend (`server/`)**: A lightweight Dart `shelf` REST API using an anonymous `X-Workspace-Id` UUID (auto-generated and stored in `localStorage`) so multiple judges get isolated server storage with **no login screen**. Also powers **Read-Only Share Links** (`/share/:shareId`) and `/api/focus-status`.

```mermaid
flowchart LR
    UI["Flutter UI (Web & Mobile)"] --> State["AppState (ChangeNotifier)"]
    State --> Core["Pure Dart Domain Engine (Validators, Alerts, Coach, SRS)"]
    State --> Local["Local Store (shared_preferences / localStorage)"]
    State -. "Optional Async Sync (X-Workspace-Id)" .-> API["Dart Shelf REST API (/api/*)"]
    API --> DB["Workspace JSON/File Store (data/)"]
    API --> Share["Read-Only Snapshot (/share/:id)"]
```

---

## 2. Minimal Dependency Strategy

| Layer | Choice | Why (Minimalist Rationale) |
| :--- | :--- | :--- |
| **UI & Layout** | Flutter Material 3 (`Orange & White` Theme) | Built into Flutter SDK; responsive `NavigationBar` (<720px) & `NavigationRail` (>=720px) |
| **State Management** | `ChangeNotifier` + `ListenableBuilder` | Zero external packages; built directly into Flutter foundation |
| **Charts & Rings** | `CustomPainter` (`SubjectBarChart`, `ConfidenceLineChart`, `PomodoroRing`) | Exact orange/white styling, zero resize glitches on `360px` mobile, zero package weight |
| **Local Persistence** | `shared_preferences` | Official Flutter plugin backed by `localStorage` on Web and native storage on Android |
| **Web Focus Guard** | Conditional import (`package:web` / `dart:js_interop` on web, lifecycle stub on mobile) | Uses native browser `visibilitychange`, `requestFullscreen`, and `WakeLock` with zero third-party JS wrappers |
| **Optional Backend** | Pure Dart `shelf` + `shelf_router` (`server/`) | Same Dart language as frontend; shares `lib/core/` validators & models directly with zero duplicated logic |

---

## 3. Proposed Project Structure

```text
studysprint/
├── assets/
│   └── images/
│       ├── logo.png                 # Orange & white generated brand icon
│       └── logo.svg                 # Crisp vector emblem
├── lib/
│   ├── main.dart                    # App entry, orange/white ThemeData, initial hydration
│   ├── core/
│   │   ├── app_theme.dart           # Orange (#F97316) & White (#FFFFFF) design tokens
│   │   ├── date_utils.dart          # Local YYYY-MM-DD helpers & UTC day-diff math
│   │   └── validators.dart          # Strict F1/F3/F5 input & calendar validation
│   ├── models/
│   │   ├── study_session.dart       # Date, subject, topic, minutes, confidence, tag
│   │   ├── study_goal.dart          # Weekly hours target
│   │   ├── syllabus_topic.dart      # Subject -> chapter completion + confidence
│   │   ├── exam_target.dart         # Exam name, subject, date
│   │   ├── timetable_block.dart     # Day-of-week planned hours per subject
│   │   └── workspace_state.dart     # Full serializable workspace snapshot
│   ├── services/
│   │   ├── analytics_engine.dart    # 7-day totals, weakest subject, streaks, badges
│   │   ├── alert_engine.dart        # Date-based neglect, goal shortfall, low-confidence alerts
│   │   ├── spaced_repetition.dart   # Confidence -> next review date (+1d/+3d/+5d/+7d)
│   │   ├── study_coach.dart         # Deterministic rule-based next-task advisor
│   │   ├── storage_service.dart     # shared_preferences + Riya relative-date seeding
│   │   ├── api_sync_service.dart    # Optional Dart backend sync + share snapshot calls
│   │   └── focus_guard.dart         # Conditional export (web vs non-web lifecycle)
│   ├── widgets/
│   │   ├── alert_banner.dart
│   │   ├── charts/
│   │   │   ├── subject_hours_chart.dart
│   │   │   ├── confidence_trend_chart.dart
│   │   │   └── planned_vs_actual_chart.dart
│   │   ├── pomodoro_ring.dart
│   │   └── session_editor_sheet.dart
│   └── screens/
│       ├── home_shell.dart          # Adaptive bottom NavigationBar / desktop NavigationRail
│       ├── overview_tab.dart        # F1 + F5 + F6 main screen
│       ├── focus_tab.dart           # Pomodoro + Focus Lock + Mind Dump
│       ├── history_tab.dart         # F2 + F3 + F4 + CSV/JSON export
│       ├── plan_tab.dart            # Syllabus + SRS Queue + Exams + Timetable
│       └── coach_tab.dart           # Local Coach + Badges + Buddy Share Link
├── server/                          # Optional Pure-Dart Shelf Backend
│   ├── bin/server.dart              # HTTP server (CORS, static web serving + /api/*)
│   ├── lib/workspace_store.dart     # Per-workspace JSON persistence (data/)
│   └── test/api_test.dart           # HTTP endpoint integration tests
├── test/                            # Pure unit & widget tests
│   ├── date_and_validation_test.dart
│   ├── analytics_and_alerts_test.dart
│   ├── spaced_repetition_coach_test.dart
│   └── widget_smoke_test.dart
├── prd.md
├── architecture.md
└── plan.md
```

---

## 4. Core Technical Decisions & Bug Prevention

### 4.1 Exact Calendar Date Math (No Timezone / DST Bugs)
* All stored dates use plain calendar strings `"YYYY-MM-DD"` in the user's **local** clock.
* Calendar day differences (`daysBetween(a, b)`) convert parsed `(year, month, day)` to `DateTime.utc(y, m, d)` before subtracting `.inDays`, preventing Daylight Saving Time or UTC+05:30 midnight shifts.
* **"This week"** checks `0 <= daysBetween(today, session.date) <= 6`.
* **Impossible date rejection** parses `YYYY-MM-DD`, verifies `1 <= month <= 12`, `year >= 2000`, constructs `DateTime(y, m, d)` and confirms `d.year == y && d.month == m && d.day == d` (rejecting Feb 30, Apr 31, non-leap Feb 29, etc.), and blocks future dates for completed session logs.

### 4.2 Weakest Subject & Smart Alert Logic
* **Weakest Subject**: Groups sessions by subject (case-insensitive normalized key, preserving display label), computes `avgConfidence` and `minConfidence`, and selects the lowest `avgConfidence` (tie-breaking by lowest latest confidence, then fewest total minutes).
* **Inactivity Alert (`F6`)**: For every subject appearing in the user's logs (or syllabus), finds `maxDate` = most recent study date. If `daysBetween(today, maxDate) >= 3`, triggers:  
  `"You haven’t studied <Subject> for <N> days. Time to revise it!"`  
  Logging a session dated within the last 2 days (`0..2` days ago) immediately clears that subject's alert.
* **Weekly Shortfall Alert (`F6`)**: Computes `remaining = goalHours - (last7DaysMinutes / 60)`. If `remaining > 0`, displays formatted remaining hours (e.g., `"You’re 7 hours short of this week’s target."`); otherwise displays goal completion status.

### 4.3 Spaced Repetition Rules
From each subject/topic's latest logged session:
* Confidence `1` or `2` → Next review in `+1 day`
* Confidence `3` → Next review in `+3 days`
* Confidence `4` → Next review in `+5 days`
* Confidence `5` → Next review in `+7 days`

### 4.4 Anti-Distraction Architecture (Honest Boundary)
* **Web Target**: Uses standard browser APIs (`document.visibilitychange`, `requestFullscreen`, `navigator.wakeLock`) to keep the phone awake during study sprints, warn on tab/app switches, and record a `focusIntegrityPercent` per sprint.
* **Why Native OS App Blocking Is Separate**: Web browsers intentionally sandbox websites from inspecting or terminating other installed apps (e.g., Instagram/YouTube). `FocusGuard` uses a platform interface so an optional Android native companion (`UsageStatsManager` / `AccessibilityService`) or laptop Chrome extension can subscribe to the backend `/api/focus-status` endpoint without changing core app code.

---

## 5. Backend REST API Contract (Optional Pure-Dart `shelf` Server)

All `/api/*` endpoints read `X-Workspace-Id` (auto-created anonymous UUID; returns `400` if missing/malformed) and require **zero authentication**.

| Method & Route | Purpose |
| :--- | :--- |
| `GET /api/health` | Server health + uptime check |
| `GET /api/workspace` | Fetch (or auto-seed) sessions, goal, syllabus, exams, timetable |
| `POST /api/sessions` | Server-validated creation of a study session (`400` with field errors on invalid input) |
| `PUT /api/sessions/:id` | Validated update of an existing session |
| `DELETE /api/sessions/:id` | Delete session |
| `PUT /api/goal` | Update weekly study hours target |
| `PUT /api/plan` | Save syllabus chapters, exam countdowns, or weekly timetable |
| `POST /api/focus-status` | Publish active/idle sprint state (for companion blocker extensions) |
| `GET /api/focus-status` | Read current sprint state for this workspace |
| `POST /api/share` | Generate immutable anonymous read-only snapshot ID (`/share/:shareId`) |
| `GET /api/share/:shareId` | Public read-only view of weekly summary & subject breakdown |
| `GET /api/export` | Download workspace JSON or CSV study log |
