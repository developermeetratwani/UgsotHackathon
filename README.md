<div align="center">
  <img src="studysprint/assets/images/logo.svg" alt="StudySprint Logo" width="120" height="120" />
  <h1>StudySprint — Smart Study Planner, AI Topic Coach &amp; Focus Shield</h1>
  <p>
    <strong>Full-Stack Offline-First Cross-Platform Study Operating System</strong><br />
    Flutter Web &amp; Android (Dart) &bull; Cloudflare Workers + Edge KV &bull; Node.js &amp; Express 5 &bull; MongoDB &bull; Groq LLaMA-3.3-70B &bull; Razorpay Test Mode &bull; Chrome Extension (Manifest V3)
  </p>
  <p>
    <strong>Live Edge Deployment:</strong>
    <a href="https://studysprint.developermeetratwani.workers.dev">https://studysprint.developermeetratwani.workers.dev</a>
    &bull; <a href="https://studysprint.developermeetratwani.workers.dev/auth">Web Auth Portal (/auth)</a>
    &bull; <a href="https://studysprint.developermeetratwani.workers.dev/api/health">API Health (/api/health)</a>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.29%2B-02569B?logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-%5E3.7.2-0175C2?logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Cloudflare%20Workers-KV%20%2B%20Assets-F38020?logo=cloudflare&logoColor=white" alt="Cloudflare Workers" />
    <img src="https://img.shields.io/badge/Node.js-Express%205-339933?logo=nodedotjs&logoColor=white" alt="Node.js Express 5" />
    <img src="https://img.shields.io/badge/Database-Workers%20KV%20%7C%20MongoDB%20%7C%20JSON-47A248?logo=mongodb&logoColor=white" alt="Databases" />
    <img src="https://img.shields.io/badge/AI-Groq%20LLaMA%203.3%2070B-EA580C" alt="Groq AI" />
    <img src="https://img.shields.io/badge/Payments-Razorpay%20HMAC%20Test-0C2451" alt="Razorpay" />
    <img src="https://img.shields.io/badge/Extension-Chrome%20Manifest%20V3-4285F4?logo=googlechrome&logoColor=white" alt="Chrome Manifest V3" />
    <img src="https://img.shields.io/badge/Accessibility-WCAG%202.1%20AA-166534" alt="WCAG 2.1 AA" />
  </p>
</div>

---

## Table of Contents

1. [Executive Summary &amp; Engineering Impact](#executive-summary--engineering-impact)
2. [System Architecture &amp; Data Flow Diagrams](#system-architecture--data-flow-diagrams)
3. [Complete Feature Matrix (`F1–F6` &amp; Extended Modules)](#complete-feature-matrix-f1f6--extended-modules)
4. [Exhaustive Module &amp; Function-by-Function Reference](#exhaustive-module--function-by-function-reference)
   - [4.1 Entry, Theme, Calendar &amp; Validation Utilities](#41-entry-theme-calendar--validation-utilities)
   - [4.2 Domain Models &amp; Serialization (`study_models.dart`)](#42-domain-models--serialization-study_modelsdart)
   - [4.3 Analytics, Smart Alerts, Spaced Repetition &amp; Coach Engine](#43-analytics-smart-alerts-spaced-repetition--coach-engine)
   - [4.4 Curriculum Quiz Bank, Sample Seeder &amp; Local Storage](#44-curriculum-quiz-bank-sample-seeder--local-storage)
   - [4.5 REST Sync Client (`api_sync_service.dart`) &amp; State Engine (`study_state.dart`)](#45-rest-sync-client-api_sync_servicedart--state-engine-study_statedart)
   - [4.6 Cross-Platform Focus Guard (Web, Native &amp; Android Kotlin)](#46-cross-platform-focus-guard-web-native--android-kotlin)
   - [4.7 Chrome Extension Blocker (Manifest V3)](#47-chrome-extension-blocker-manifest-v3)
   - [4.8 UI Screens, Navigation Shell, Modal Sheets &amp; CustomPainter Charts](#48-ui-screens-navigation-shell-modal-sheets--custompainter-charts)
   - [4.9 Cloudflare Workers Edge Runtime (`studysprint/cloudflare/`)](#49-cloudflare-workers-edge-runtime-studysprintcloudflare)
   - [4.10 Express 5 + MongoDB / Atomic JSON Server (`studysprint/server/`)](#410-express-5--mongodb--atomic-json-server-studysprintserver)
5. [RESTful API &amp; KV Key Schema Reference](#restful-api--kv-key-schema-reference)
6. [Security, Accessibility &amp; Reliability Engineering](#security-accessibility--reliability-engineering)
7. [Tech Stack &amp; Core Competencies (ATS Skill Matrix)](#tech-stack--core-competencies-ats-skill-matrix)
8. [Repository Layout &amp; Developer Setup](#repository-layout--developer-setup)
9. [Automated Testing &amp; Production Verification](#automated-testing--production-verification)

---

## Executive Summary &amp; Engineering Impact

**StudySprint** is a production-structured, multi-surface educational productivity and distraction-shielding system engineered inside [`studysprint/`](./studysprint) for **IAIB 2026**. It pairs an offline-first **Flutter (`3.29+`) / Dart (`^3.7.2`)** client with two API-compatible backends—a globally distributed **Cloudflare Workers + Workers KV** edge deployment and a self-hostable **Node.js + Express 5 + MongoDB / Atomic JSON** server—alongside a **Manifest V3 Chrome Extension** and an **Android Kotlin `UsageStatsManager` MethodChannel bridge**.

### Quantified Architectural Outcomes

* **Dual-Runtime Edge &amp; Origin Parity**: Ships 100% feature parity across Cloudflare Workers (`env.STUDY_KV` + `env.ASSETS` static hosting of `build/web`) and Express 5 (`MongoDB` + crash-safe `tmp`/`rename` JSON queue), using identical validation semantics and `UTC+14:00` edge-safe calendar limits (`localTodayIso`).
* **Zero-Login Cold Start + Full Account Flows**: Launches immediately into a live, Riya sample-seeded workspace keyed by anonymous `X-Workspace-Id` (`shared_preferences` / `localStorage`) with 1-click access to dedicated **Student / Parent Sign In &amp; Sign Up** (`/auth` &amp; `AuthScreen`).
* **Cryptographic Auth &amp; Payment Verification**: Implements **PBKDF2-SHA256** (`100,000` iterations, 16-byte random salt) on Cloudflare Workers, **`crypto.scryptSync`** + `crypto.timingSafeEqual` on Express 5, and **HMAC-SHA256** payment signature verification for **Razorpay Test Mode** orders.
* **WCAG 2.1 AA Verified UI**: Passes automated Flutter accessibility guidelines (`androidTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline` with `#B83A06` / `#FFFFFF`) at `2.0x` text scaling on `375x812` mobile viewports with zero horizontal overflow.

---

## System Architecture &amp; Data Flow Diagrams

### 1. Multi-Runtime System Architecture

```mermaid
flowchart TD
    subgraph Client["Cross-Platform Client (Flutter 3.29 / Dart 3.7)"]
        AppEntry["StudySprintApp + HomeShell (Responsive Rail / Bottom Bar)"]
        Screens["8 Feature Screens (Overview, Focus, History, Plan, Groups, Coach, Parent, Auth)"]
        Charts["CustomPainter Engine (SubjectHoursChart, DailyStudyChart, ConfidenceTrendChart, PomodoroRingPainter)"]
        State["StudyState (ChangeNotifier State Engine)"]
        Analytics["AnalyticsEngine + StudyValidators + StudyDateUtils + CurriculumQuizBank"]
        Prefs["StorageService (shared_preferences / localStorage)"]
        Bridge["FocusGuardPlatform (Conditional Import: Web JS Interop vs MethodChannel)"]
        Android["Android MainActivity.kt (UsageStatsManager 1200ms Polling)"]
    end

    subgraph Edge["Cloudflare Workers Deployment (cf CLI + Vite Plugin)"]
        Assets["Workers Static Assets (46 Flutter Web Build Files)"]
        Worker["Edge API & SSR Worker (cloudflare/src/index.ts)"]
        KV["Cloudflare Workers KV (STUDY_KV Namespace)"]
    end

    subgraph OriginServer["Self-Hosted Backend (Node.js + Express 5)"]
        Express["Express REST + SSR Server (server/app.mjs)"]
        Adapter["WorkspaceStore (MongoDB Driver / Atomic JSON Queue)"]
    end

    subgraph Extension["Chrome Extension (Manifest V3)"]
        BG["Service Worker (background.js)"]
        Popup["CSP-Safe Popup & Blocker UI (popup.html, blocked.html, blocked.js)"]
    end

    subgraph External["External APIs"]
        Groq["Groq Inference API (llama-3.3-70b-versatile)"]
        Razorpay["Razorpay Test Orders & Checkout API"]
    end

    AppEntry --> Screens
    Screens --> Charts
    Screens --> State
    State --> Analytics
    State --> Prefs
    State --> Bridge
    Bridge --> Android
    State -. "Same-Origin REST (/api/* + X-Workspace-Id)" .-> Worker
    State -. "Optional Localhost / Custom Origin REST" .-> Express
    Worker --> Assets
    Worker --> KV
    Express --> Adapter
    BG -. "Polls /api/focus-status" .-> Worker
    BG -. "Polls /api/focus-status" .-> Express
    BG --> Popup
    Worker -. "LLM Quiz & Coach + HMAC Orders" .-> Groq
    Worker -. "Order Create & Signature Verify" .-> Razorpay
    Express -. "LLM Quiz & Coach + HMAC Orders" .-> Groq
    Express -. "Order Create & Signature Verify" .-> Razorpay
```

### 2. Core Domain Model Class Diagram

```mermaid
classDiagram
    class WorkspaceData {
        +List~StudySession~ sessions
        +double weeklyGoalHours
        +List~SyllabusTopic~ syllabus
        +List~ExamTarget~ exams
        +List~TimetableBlock~ timetable
        +List~BlockedAppRule~ blockedApps
        +StudentProfile profile
        +List~TopicQuizAttempt~ quizAttempts
        +ParentPortalConfig parentPortal
        +String joinedGroupCode
        +bool blockShortsAndReels
        +bool strictFocusLock
        +int blocksTriggeredToday
        +int minutesReclaimed
        +int focusCoins
        +List~String~ mindDump
        +FocusPledge pledge
        +toJson()
        +fromJson()
    }
    class StudySession {
        +String id
        +String date
        +String subject
        +String topic
        +int minutes
        +int confidence
        +String tag
        +int focusIntegrity
        +int distractionCount
        +int createdAt
    }
    class StudentProfile {
        +String name
        +String studentClass
        +String boardOrExam
        +bool profileCustomized
        +String email
        +String role
        +bool isLoggedIn
    }
    class StudyGroup {
        +String code
        +String name
        +int targetWeeklyMinutes
        +List~GroupMember~ members
        +List~GroupMessage~ messages
        +rankedMembers()
        +totalGroupMinutes()
    }
    class GroupMember {
        +String id
        +String name
        +int weeklyMinutes
        +int quizAvgPercent
        +int streakDays
        +bool isFocusingNow
        +points()
    }
    class ParentPortalConfig {
        +bool passActive
        +String planName
        +int amountInr
        +String paymentId
        +String orderId
        +String rewardGoal
    }

    WorkspaceData *-- StudySession
    WorkspaceData *-- StudentProfile
    WorkspaceData *-- ParentPortalConfig
    StudyGroup *-- GroupMember
```

### 3. Focus Shield, AI Quiz &amp; Parent Pledge Sequence

```mermaid
sequenceDiagram
    actor Student
    participant State as "StudyState"
    participant Guard as "FocusGuardPlatform / Chrome Ext / Kotlin"
    participant API as "Cloudflare Worker / Express API"
    participant AI as "Groq API / CurriculumQuizBank"
    participant RZ as "Razorpay Checkout & HMAC Verify"

    Student->>State: "startTimer(requestFullscreen=true)"
    State->>Guard: "attachVisibilityListener + enterFullscreen + syncNativeAppBlocker(true)"
    State->>API: "POST /api/focus-status (active=true, blockedDomains, blockShorts)"
    Guard->>API: "GET /api/focus-status on chrome.tabs.onUpdated"
    Guard-->>Student: "Redirects social/shorts URLs to blocked.html?subject=..."
    Student->>State: "logCompletedSprint(confidence, tag)"
    State->>API: "PUT /api/workspace (+25 or +10 Focus Coins)"
    Student->>AI: "generateTopicQuiz(subject, topic)"
    AI-->>Student: "4 Class & Board calibrated MCQs + explanations"
    Student->>State: "recordQuizAttempt(score, total, source) (+30 or +15 Coins)"
    State->>API: "POST /api/groups/:code/join (Updates ranked Leaderboard)"
    Student->>RZ: "POST /api/pledge/create-order -> Checkout -> POST /api/pledge/verify"
    RZ-->>State: "HMAC verified -> activates FocusPledge / ParentPortalConfig"
```

### 4. Date Math, Smart Alert &amp; Spaced Repetition Decision Pipeline

```mermaid
flowchart LR
    Input["Session Input (date, subject, minutes, confidence)"] --> Cal["parseStrictDate + daysBetween (UTC Normalized)"]
    Cal --> Valid{"Valid Calendar Date & <= Today?"}
    Valid -- "No" --> Err["Reject (Feb 30, Future Date, <= 0 min)"]
    Valid -- "Yes" --> Window["7-Day Window (0 <= daysBetween <= 6)"]

    Window --> Gap{"remainingHours > 0.05?"}
    Gap -- "Yes" --> Shortfall["Weekly Target Gap Alert"]
    Gap -- "No" --> GoalHit["Weekly Goal Reached Alert"]

    Window --> Neglect{"daysSinceStudied >= 3?"}
    Neglect -- ">= 5 days" --> CritAlert["Critical Revision Reminder"]
    Neglect -- "3-4 days" --> WarnAlert["Warning Revision Reminder"]
    Neglect -- "0-2 days" --> Clear["Neglect Alert Cleared Immediately"]

    Cal --> SRS{"Latest Confidence (1-5)"}
    SRS -- "1 or 2" --> D1["Review in +1 Day"]
    SRS -- "3" --> D3["Review in +3 Days"]
    SRS -- "4" --> D5["Review in +5 Days"]
    SRS -- "5" --> D7["Review in +7 Days"]
```

---

## Complete Feature Matrix (`F1–F6` &amp; Extended Modules)

| Requirement / Module | Implemented Behavior | Primary Code Entry Points |
| :--- | :--- | :--- |
| **F1 — Validated Session Logging** | Validates `Date` (rejects impossible dates like `2026-02-30` &amp; future dates), `Subject` (`2–50` chars), `Topic`, `Minutes` (`1–1440`), `Confidence` (`1–5`), and concept `Tag` (`None`, `Needs Practice`, `Formula Weak`, `Solved Mock`). | [`StudyValidators`](studysprint/lib/core/validators.dart), [`SessionEditorSheet`](studysprint/lib/widgets/session_editor_sheet.dart), [`StudyState.addSession`](studysprint/lib/state/study_state.dart) |
| **F2 — Persisted History** | Displays sessions sorted newest-first (`date DESC`, tie-broken by `createdAt DESC`), persisted locally via `shared_preferences` and synced asynchronously to Workers KV / MongoDB. | [`AnalyticsEngine.sortNewestFirst`](studysprint/lib/services/analytics_engine.dart), [`HistoryTab`](studysprint/lib/screens/history_tab.dart), [`StorageService`](studysprint/lib/services/storage_service.dart) |
| **F3 — Instant Edit &amp; Undo Delete** | Bottom-sheet edits and deletions immediately recalculate charts, KPIs, alerts, streaks, and leaderboard scores; deletion offers an Undo snackbar restoring the exact removed session. | [`StudyState.updateSession`](studysprint/lib/state/study_state.dart), `deleteSession`, `restoreSession` |
| **F4 — Search, Filter &amp; CSV Export** | Full-text query over subject/topic/tag, subject dropdown, `"Weak Concepts"` (`Needs Practice`, `Formula Weak`, confidence `&lt;= 2`), preset date windows (`All`, `7D`, `30D`) or custom `From`/`To` dates, plus downloadable CSV export. | [`HistoryTab`](studysprint/lib/screens/history_tab.dart), [`StudyState.buildCsvExport`](studysprint/lib/state/study_state.dart), [`FocusGuardPlatform.downloadTextFile`](studysprint/lib/services/focus_guard_web.dart) |
| **F5 — Weekly Goal &amp; Analytics** | Editable weekly study-hour goal (`0 &lt; hours &lt;= 168`), last-7-days KPI summary, horizontal subject bar chart, 7-day activity bars, multi-session confidence trend line chart, and Weakest Subject card. | [`OverviewTab`](studysprint/lib/screens/overview_tab.dart), [`SubjectHoursChart`](studysprint/lib/widgets/charts.dart), [`DailyStudyChart`](studysprint/lib/widgets/charts.dart), [`ConfidenceTrendChart`](studysprint/lib/widgets/charts.dart) |
| **F6 — Date-Based Smart Alerts** | Fires per-subject Revision Reminders at `&gt;= 3` days neglected (Severity: `critical` at `&gt;= 5d`), Weekly Target Gap alerts, Upcoming Exam alerts (`0–7` days away), and Weakest Subject alerts (`avgConfidence &lt; 3.5`). | [`AnalyticsEngine.computeAlerts`](studysprint/lib/services/analytics_engine.dart) |
| **Auth &amp; Onboarding** | Sign In / Sign Up (`Student` or `Parent` role), `Class 6–12` / `Dropper`, Board/Exam (`CBSE`, `ICSE`, `State Board`, `JEE`, `NEET UG`, `CUET`, `Olympiad`), Show/Hide password toggle, PBKDF2/scrypt hashing, plus 1-click Guest mode. | [`AuthScreen`](studysprint/lib/screens/auth_screen.dart), [`ProfileSetupSheet`](studysprint/lib/widgets/profile_setup_sheet.dart), [`renderAuthHtml`](studysprint/cloudflare/src/index.ts) |
| **Regain Focus Shield** | Configurable Pomodoro countdown (`1–180m`), Web Audio chime, `visibilitychange` distraction tracker, Focus Integrity % penalty (`-8%` per switch, clamped `20–100%`), Mind Dump scratchpad, Chrome Ext URL/Shorts shield, and Kotlin `UsageStatsManager` shield. | [`FocusTab`](studysprint/lib/screens/focus_tab.dart), [`MainActivity.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/MainActivity.kt), [`background.js`](studysprint/extension/background.js) |
| **AI Coach &amp; Topic Quiz** | Groq LLaMA-3.3-70B recommendations &amp; MCQs calibrated by Class &amp; Board/Exam, falling back seamlessly to `AnalyticsEngine.computeLocalCoach` and `CurriculumQuizBank`. | [`TopicQuizDialog`](studysprint/lib/widgets/topic_quiz_dialog.dart), [`CurriculumQuizBank`](studysprint/lib/services/curriculum_quiz_bank.dart), [`CoachTab`](studysprint/lib/screens/coach_tab.dart) |
| **Study Groups &amp; Parent Portal** | Shareable group invite codes (`SS-10CBSE` default), points-ranked leaderboard, real-time group chat, read-only mentor snapshot links (`/share/:id`), and Razorpay Test Mode Parent Pass &amp; Focus Pledge. | [`GroupsTab`](studysprint/lib/screens/groups_tab.dart), [`ParentTab`](studysprint/lib/screens/parent_tab.dart) |

---

## Exhaustive Module &amp; Function-by-Function Reference

Every file, class, and helper function below matches verified source definitions in the repository.

### 4.1 Entry, Theme, Calendar &amp; Validation Utilities

* **[`lib/main.dart`](studysprint/lib/main.dart)**
  * `main()`: Calls `WidgetsFlutterBinding.ensureInitialized()`, instantiates `StudyState()`, awaits `state.init()`, and mounts `StudySprintApp(state: state)`.
  * `StudySprintApp.build(context)`: Configures `MaterialApp` with `AppTheme.buildTheme()` and `HomeShell(state: state)`.

* **[`lib/core/app_theme.dart`](studysprint/lib/core/app_theme.dart) — `AppTheme`**
  * Color tokens calibrated for **WCAG 2.1 AA** contrast: `primaryOrange` (`#F97316`), `deepOrange` (`#B83A06` — `5.76:1` on white), `heroDarkOrange` (`#9A3412`), `softPeach` (`#FFF7ED`), `warmBorder` (`#FED7AA`), `canvasBg` (`#FFFBF7`), `cardBorder` (`#EBDACC`), `ink` (`#0F172A`), `mutedInk` (`#475569` — `7.58:1` on white), `success` (`#166534`), `warning` (`#92400E`), `danger` (`#B91C1C`).
  * `buildTheme()`: Returns Material 3 `ThemeData` enforcing `MaterialTapTargetSize.padded` (`&gt;= 48dp` interactive targets), crisp `AppBarTheme`, outlined `CardThemeData`, focus/error borders on `InputDecorationTheme`, and accessible button styles.

* **[`lib/core/date_utils.dart`](studysprint/lib/core/date_utils.dart) — `StudyDateUtils`**
  * `todayIso([DateTime? now])` &amp; `formatLocalDate(DateTime dt)`: Produces zero-padded `YYYY-MM-DD` strings in local calendar coordinates without UTC drift.
  * `parseStrictDate(String raw)`: Matches `^(\d{4})-(\d{2})-(\d{2})$`, enforces bounds (`2000–2100`, `1–12`, `1–31`), constructs `DateTime(y, m, d)`, and re-checks `.year == y && .month == m && .day == d` so overflows like `2026-02-30` or `2026-04-31` return `null`.
  * `daysBetween(String fromIso, String toIso)`: Converts both parsed dates to `DateTime.utc(y, m, d)` before `.difference(...).inDays` so Daylight Saving Time transitions never shift integer day deltas.
  * `addDays(String iso, int deltaDays)`: Adds calendar days in UTC-normalized coordinates and formats back to `YYYY-MM-DD`.
  * `isWithinLast7Days(String entryDate, String todayIso)`: Returns `true` strictly when `0 <= daysBetween(entryDate, todayIso) <= 6`.
  * `formatFriendly(iso, todayIso)`, `formatHours(double hours)`, `formatMinutesCompact(int minutes)`: Humanizes dates (`Today`, `Yesterday`, `10 Dec 2026`), trims `.0` decimals (`10`), and converts minutes to compact strings (`1h 30m`).

* **[`lib/core/validators.dart`](studysprint/lib/core/validators.dart) — `StudyValidators`**
  * `validateStudyDate(raw, {todayIso})`: Requires non-empty strict calendar date with `daysBetween(today, trimmed) <= 0` (rejects future dates).
  * `validateExamDate(raw, {todayIso})`: Requires valid strict calendar date today or in the future (`daysBetween(today, trimmed) >= 0`).
  * `validateSubject(raw)`: Enforces trimmed length between `2` and `50` characters.
  * `validateMinutes(raw)`: Parses integer `1..1440` (rejects zero, negative, non-numeric, or `&gt; 24h` single sessions).
  * `validateConfidence(int? rating)`: Enforces `1 <= rating <= 5`.
  * `validateWeeklyGoalHours(String raw)`: Rejects empty, `NaN`, `Infinity`, `&lt;= 0`, or `&gt; 168` hours/week.

---

### 4.2 Domain Models &amp; Serialization ([`study_models.dart`](studysprint/lib/models/study_models.dart))

Every model implements immutable fields, defensive `fromJson` clamping/defaults, and `toJson()` round-trip serialization:

* **`StudySession`**: Holds `id`, `date`, `subject`, `topic`, `minutes`, `confidence` (clamped `1..5`), `tag`, `focusIntegrity` (clamped `0..100`), `distractionCount` (`0..999`), `createdAt`. Includes `copyWith`, `toJson`, `fromJson`.
* **`StudentProfile`**: Holds `name`, `studentClass`, `boardOrExam`, `profileCustomized`, `email`, `role` (`Student` | `Parent`), and `isLoggedIn`.
* **`QuizQuestion` &amp; `TopicQuizAttempt`**: `QuizQuestion` maps MCQ prompt, `options` list, bounds-clamped `correctIndex`, and `explanation`; `TopicQuizAttempt` computes integer `percent => ((score / total) * 100).round()`.
* **`ParentPortalConfig`**: Tracks `passActive`, `planName`, `amountInr`, `paymentId`, `orderId`, `paidAt`, and customizable `rewardGoal`.
* **`GroupMember`, `GroupMessage` &amp; `StudyGroup`**:
  * `GroupMember.points`: Deterministic leaderboard formula `weeklyMinutes + (quizAvgPercent * 2) + (streakDays * 15)`.
  * `StudyGroup.rankedMembers`: Returns copy sorted descending by `points`.
  * `StudyGroup.totalGroupMinutes`: Aggregates `weeklyMinutes` across all squad members.
* **`SyllabusTopic`, `ExamTarget`, `TimetableBlock`, `BlockedAppRule`, `FocusPledge`**: Track chapter completion/confidence, exam target minutes, Mon–Sun `1..7` weekday schedules, distracting app daily limits/domains, and Razorpay focus pledge state.
* **`WorkspaceData`**: Root aggregate snapshot combining all lists, profile, portal settings, shield toggles (`blockShortsAndReels`, `strictFocusLock`), reclaimed minutes, `focusCoins`, `mindDump` notes, and `pledge`.

---

### 4.3 Analytics, Smart Alerts, Spaced Repetition &amp; Coach Engine

* **[`lib/services/analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart) — `AnalyticsEngine`**
  * Data classes: `AlertSeverity` (`critical`, `warning`, `info`, `success`), `SmartAlert`, `SubjectStat`, `RevisionItem`, `DailyStudyPoint`, `MasteryBadge`, `CoachPlan`, `DashboardMetrics`.
  * `sortNewestFirst(List<StudySession> sessions)`: Sorts descending by `date`, tie-breaking descending by `createdAt`.
  * `compute(WorkspaceData data, {String? todayIso})`:
    * Pre-populates a 7-day rolling bucket map (`today` minus `6..0` days) and accumulates `last7DaysMinutes` and `dailyLast7Days`.
    * Groups sessions case-insensitively by `subject`, computing per-subject `totalMinutes`, `last7DaysMinutes`, `avgConfidence`, `minConfidence`, `latestConfidence`, `lastStudiedDate`, and `daysSinceStudied`.
    * Identifies `weakestSubject` by sorting ascending on `avgConfidence` -> `latestConfidence` -> `totalMinutes` -> `subject`.
    * Evaluates 5 `MasteryBadge` unlocks (`first_sprint`, `streak_3`, `goal_crusher`, `deep_focus`, `comeback_kid`).
  * `_computeStreak(List<StudySession> sorted, String today)`: Anchors on `today` (or falls back to `yesterday` if today has not been logged yet) and walks backward day-by-day counting consecutive active days.
  * `computeAlerts(DashboardMetrics metrics, WorkspaceData data, {String? todayIso})`:
    1. Emits up to 2 Revision Reminders for subjects untouched `&gt;= 3` days (`critical` at `&gt;= 5d`, `warning` at `3–4d`), or `Balanced Routine` success alert if all subjects are recent.
    2. Emits `Weekly Target Gap` when `remainingHours &gt; 0.05`, or `Weekly Goal Reached` once satisfied.
    3. Emits `Upcoming Exam` if an exam is `0–7` days away (`critical` within `3` days), or `Weakest Subject Alert` when lowest `avgConfidence &lt; 3.5`.
  * `computeRevisionQueue(List<StudySession> sessions, {String? todayIso})`: Picks each subject’s newest session and computes `dueDate = addDays(date, interval)` where confidence `<= 2 -> +1d`, `3 -> +3d`, `4 -> +5d`, `5 -> +7d`, sorted earliest-due first.
  * `computeLocalCoach(DashboardMetrics, List<RevisionItem>, List<ExamTarget>)`: Deterministic zero-API-key recommender selecting priority neglected subject -> due SRS topic -> weakest subject, plus pace math (`((remainingHours * 60) / 3).ceil()`), exam target tips, and focus-integrity advice.

---

### 4.4 Curriculum Quiz Bank, Sample Seeder &amp; Local Storage

* **[`lib/services/curriculum_quiz_bank.dart`](studysprint/lib/services/curriculum_quiz_bank.dart) — `CurriculumQuizBank.generate(...)`**: Generates syllabus-adapted 3–4 MCQ quizzes tagged with `studentClass` and `boardOrExam` across Maths, Science/Physics/Chemistry/Biology, Computer Science/Coding, and generic essay/humanities subjects (switching to `JEE`/`NEET`/`Olympiad` numerical patterns when `isCompetitive` is true).
* **[`lib/services/sample_data.dart`](studysprint/lib/services/sample_data.dart) — `SampleData.createRiyaSample({todayIso})`**: Seeds 5 study sessions dated dynamically relative to `todayIso` (`3.0` hours in last 7 days vs `10h` weekly goal -> `7 hours short`; `Science` untouched `3` days with confidence `2` -> triggers neglect + weakest subject alerts), 6 syllabus chapters, 2 exams (`+6d`, `+14d`), 6 timetable blocks, and 5 blocked app rules (Instagram, YouTube Shorts, Snapchat, WhatsApp, Mobile Games).
* **[`lib/services/storage_service.dart`](studysprint/lib/services/storage_service.dart) — `StorageService`**:
  * `getOrCreateWorkspaceId()`: Generates cryptographically random `ss_<12-hex-chars>` workspace IDs persisted in `SharedPreferences`.
  * `saveWorkspaceId(id)`: Swaps active workspace ID upon remote account sign-in.
  * `getApiBaseUrl()` &amp; `setApiBaseUrl(url)`: Reads/writes optional custom backend URL overrides.
  * `loadWorkspace()` &amp; `saveWorkspace(data)`: Serializes `WorkspaceData` JSON to `studysprint_workspace_v1`, seeding Riya’s sample workspace on clean launches or corrupt-JSON recovery.

---

### 4.5 REST Sync Client ([`api_sync_service.dart`](studysprint/lib/services/api_sync_service.dart)) &amp; State Engine ([`study_state.dart`](studysprint/lib/state/study_state.dart))

* **`ApiSyncService`**:
  * `resolveBaseUrl(configuredUrl)`: Uses configured override if present; on Web uses same-origin `Uri.base.origin` (or `http://localhost:4000` when developing on local Vite/Flutter debug ports); falls back to `http://localhost:4000` natively.
  * `_headers(workspaceId)` &amp; `_record(method, path, code, note)`: Attaches `X-Workspace-Id` and retains a rolling 25-item network diagnostic log displayed in the UI.
  * API methods: `checkHealth`, `fetchWorkspace`, `syncWorkspace`, `pushFocusStatus`, `askCoach`, `createShareLink`, `generateQuiz`, `fetchGroup`, `createGroup`, `joinOrSyncGroup`, `sendGroupMessage`, `createPledgeOrder`, `verifyPledgePayment`, `signUp`, and `login`.

* **`StudyState` (`ChangeNotifier`)**:
  * **Lifecycle &amp; Sync**: `init()` loads workspace ID &amp; local snapshot, reads `?group=CODE` URL invite query params on Web, notifies listeners immediately, probes `/api/health`, syncs workspace, and joins the active group. `_commit(next)` updates memory synchronously, writes local storage, and fires async backend sync. `setCustomApiUrl(url)` switches backend origin live.
  * **CRUD Mutations**: `addSession` (awards `+25` Focus Coins if zero distractions else `+10`), `updateSession`, `deleteSession`, `restoreSession`, `updateWeeklyGoal`, `toggleSyllabus`, `updateSyllabusConfidence`, `addSyllabusTopic`, `deleteSyllabusTopic`, `addExam`, `deleteExam`, `addTimetableBlock`, `deleteTimetableBlock`.
  * **Focus Shield &amp; Pomodoro**: `toggleAppBlock`, `updateAppLimit`, `addBlockedApp`, `removeBlockedApp`, `setBlockShorts`, `setStrictFocusLock`, `simulateBlockedAttempt` (`+1` block, `+12` mins reclaimed, `+5` coins), `addMindDumpNote`, `removeMindDumpNote`, `configureTimer`, `startTimer`, `_onTimerFinished`, `pauseTimer`, `resetTimer`, `_pushShieldOff`, `recordDistractionSwitch`, `logCompletedSprint`. `sprintFocusIntegrity` computes `(100 - (_sprintDistractions * 8)).clamp(20, 100)`.
  * **AI, Auth, Groups, Parent &amp; Export**: `updateProfile`, `signUpAccount`, `loginAccount` (automatically switches workspace ID &amp; pulls server workspace), `logoutToGuest`, `askStudyCoach`, `generateTopicQuiz`, `recordQuizAttempt` (`+30` coins at `&gt;= 75%` score else `+15`), `activateParentPass`, `updateParentRewardGoal`, `startFocusPledgeOrder`, `activateFocusPledge`, `completeFocusPledge`, `generateShareLink`, `loadOrJoinGroup`, `createStudyGroup`, `syncMeToGroup`, `sendGroupMessage`, `buildCsvExport`, `resetToSampleData`, `clearAllData`, `dispose`.

---

### 4.6 Cross-Platform Focus Guard (Web, Native &amp; Android Kotlin)

* **Conditional Import ([`focus_guard.dart`](studysprint/lib/services/focus_guard.dart))** exports [`focus_guard_web.dart`](studysprint/lib/services/focus_guard_web.dart) on Web (`dart.library.js_interop`) and [`focus_guard_native.dart`](studysprint/lib/services/focus_guard_native.dart) elsewhere:
  * **Web (`FocusGuardPlatform`)**:
    * `attachVisibilityListener` / `detachVisibilityListener`: Hooks browser `visibilitychange` via `package:web` (`web.document.hidden`) to detect tab switches during active sprints.
    * `enterFullscreen` / `exitFullscreen`: Calls DOM Fullscreen API during Focus Lock.
    * `playFocusChime({warning})`: Synthesizes sine (`660 Hz`) or warning triangle (`320 Hz`) chimes via Web Audio `AudioContext` + `OscillatorNode` + `GainNode` exponential decay.
    * `downloadTextFile`: Creates a client `Blob` + `URL.createObjectURL` anchor download for CSV exports.
    * `promptPwaInstall`: Invokes `window.triggerStudySprintInstall()` wired to `beforeinstallprompt` in [`web/index.html`](studysprint/web/index.html).
    * `openRazorpayCheckout`: Instantiates `window.Razorpay(options).open()` with orange `#F97316` theme and passes `razorpay_payment_id` + `razorpay_signature` back to Dart.
  * **Native (`FocusGuardPlatform`)**: Uses `MethodChannel('studysprint/app_blocker')` invoking `hasUsageAccess`, `openUsageAccessSettings`, and `setFocusShield`, plus `Clipboard.setData` for CSV text copy.
* **Android Bridge ([`MainActivity.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/MainActivity.kt))**:
  * `configureFlutterEngine`: Registers `MethodChannel("studysprint/app_blocker")` handling `hasUsageAccess`, `openUsageAccessSettings` (`Settings.ACTION_USAGE_ACCESS_SETTINGS`), and `setFocusShield`.
  * `hasUsageStatsPermission()`: Inspects `AppOpsManager.OPSTR_GET_USAGE_STATS` cleanly.
  * `getForegroundPackage()`: Queries `UsageStatsManager.queryUsageStats(INTERVAL_DAILY, end - 5000, end)` and picks `maxByOrNull { it.lastTimeUsed }?.packageName`.
  * `pollRunnable`: Polls every `1200ms` while `shieldActive == true`; if a blocked package enters the foreground, brings `MainActivity` back using `FLAG_ACTIVITY_NEW_TASK | FLAG_ACTIVITY_REORDER_TO_FRONT`.

---

### 4.7 Chrome Extension Blocker (Manifest V3)

Located in [`studysprint/extension/`](studysprint/extension):

* [`manifest.json`](studysprint/extension/manifest.json): Declares `manifest_version: 3`, `"tabs"`, `"storage"`, `"alarms"` permissions, service worker `background.js`, and popup action `popup.html`.
* [`background.js`](studysprint/extension/background.js):
  * `fetchFocusState()`: Reads `apiBase` &amp; `workspaceId` via `chrome.storage.local.get` and queries `GET /api/focus-status` with `X-Workspace-Id`.
  * `extractDomains(rawList)`: Normalizes dot/comma-delimited app identifiers into web domains while filtering Android package names (`com.*`).
  * `isDistractingUrl(url, status)`: Checks `youtube.com/shorts` &amp; `instagram.com/reels` (when `blockShorts` is true) plus configured domain substrings.
  * `chrome.tabs.onUpdated`: Automatically redirects distracting navigations to `blocked.html?subject=...`.
* [`blocked.html`](studysprint/extension/blocked.html) &amp; [`blocked.js`](studysprint/extension/blocked.js): Strict **Manifest V3 CSP-compliant** page (zero inline `<script>`), dark/light/forced-colors CSS, renders current sprint subject from query parameters, and navigates back to configured `apiBase`.
* [`popup.html`](studysprint/extension/popup.html) &amp; [`popup.js`](studysprint/extension/popup.js): `async/await` Chrome storage settings form with `:user-invalid`, `aria-invalid`, `aria-live="polite"`, and URL validation (`syncValidity()`, `loadSettings()`).

---

### 4.8 UI Screens, Navigation Shell, Modal Sheets &amp; CustomPainter Charts

* **[`HomeShell`](studysprint/lib/screens/home_shell.dart)**: Adaptive shell switching between Desktop `NavigationRail` (`width &gt;= 760px`, 7 destinations) and Mobile 5-tab `NavigationBar` + AppBar quick-actions for AI Coach &amp; Parent Portal. Registers `WidgetsBindingObserver.didChangeAppLifecycleState` to catch app backgrounding distractions, hides the brand title at compact widths + large `2.0x` font scales to prevent truncation, and opens `_openSessionSheet`, `_openTopicQuiz`, `_openProfileSheet`, and `_openAuthScreen` (auto-focusing Parent Portal when logging in as `Parent`).
* **[`OverviewTab`](studysprint/lib/screens/overview_tab.dart)**: Renders the orange gradient Weekly Study Pulse hero card, Smart Alerts (`_AlertTile`), 2x2 / 4-col KPI grid (`_KpiCard`), editable Weekly Goal dialog (`_showEditGoalDialog`), `SubjectHoursChart`, `DailyStudyChart`, and `ConfidenceTrendChart`.
* **[`FocusTab`](studysprint/lib/screens/focus_tab.dart)**: Pomodoro countdown (`_formatClock` + `PomodoroRingPainter`), preset sprint buttons, Shield controls &amp; app blocker intervention modal (`_showRegainBlockPreview`), Android Usage Access status check (`_checkAndroidUsage`), Mind Dump scratchpad, and Focus Pledge Razorpay flow (`_handleFocusPledge`, `_showSandboxPledgeConfirm`).
* **[`HistoryTab`](studysprint/lib/screens/history_tab.dart)**: Search box, subject/tag filters, `All` / `7D` / `30D` preset switcher (`_applyPreset`, `_clearFilters`), custom date range picker, edit/undo-delete cards, and CSV download (`_exportCsv`).
* **[`PlanTab`](studysprint/lib/screens/plan_tab.dart)**: Syllabus completion tree (`_showAddChapterDialog`), 1-tap Topic Quiz launch, SRS revision due-date cards, Exam Countdown daily pace planner (`_showAddExamDialog`), and Mon–Sun Planned vs Actual timetable comparison (`_showAddTimetableDialog`).
* **[`GroupsTab`](studysprint/lib/screens/groups_tab.dart)**: Create squad (`_showCreateGroupDialog`), join by invite code or URL (`_inviteUrl`), live points-ranked leaderboard, and instant study group chat.
* **[`CoachTab`](studysprint/lib/screens/coach_tab.dart)**: Deterministic + Groq AI study advisor, 5 Mastery Badges grid, read-only share link generator, custom API URL setting, JSON debug logs, and sample-reset/clear actions guarded by confirmation dialogs (`_confirmAction`).
* **[`ParentTab`](studysprint/lib/screens/parent_tab.dart)**: Weekly KPI cards (`_ParentMetricTile`), Topic Quiz verification history ledger, editable reward goal, and Razorpay Test Mode Parent Pass checkout (`_payParentPass`, `_showSandboxConfirm`).
* **[`AuthScreen`](studysprint/lib/screens/auth_screen.dart)**: Sign In / Sign Up segmented switch, `AutofillGroup` with email/name/password hints, `Show/Hide` password icon button, Class &amp; Board/Exam dropdowns, Role selector (`Student` / `Parent`), post-interaction error validation (`_submit`), live error region, and Guest demo entry.
* **Modal &amp; Chart Widgets**:
  * [`ProfileSetupSheet`](studysprint/lib/widgets/profile_setup_sheet.dart): Exports `kStudentClasses` and `kBoardsAndExams`.
  * [`SessionEditorSheet`](studysprint/lib/widgets/session_editor_sheet.dart): Shared F1/F3 add/edit bottom sheet (`_pickDate`, `_submit`, `kConceptTags`, `kConfidenceLabels`).
  * [`TopicQuizDialog`](studysprint/lib/widgets/topic_quiz_dialog.dart): Async quiz loader (`_loadQuestions`), step-by-step checker (`_checkOrNext`), explanation feedback, and Focus Coin reward screen.
  * [`charts.dart`](studysprint/lib/widgets/charts.dart): `SubjectHoursChart`, `DailyStudyChart`, `ConfidenceTrendChart` + `_LineChartPainter` (custom canvas drawing 1/3/5 confidence guide lines and orange path), and `PomodoroRingPainter` (custom circular progress arc).

---

### 4.9 Cloudflare Workers Edge Runtime ([`studysprint/cloudflare/`](studysprint/cloudflare))

* **[`cloudflare.config.ts`](studysprint/cloudflare/cloudflare.config.ts)**: Uses `cf/config` `defineConfig`, sets `name: "studysprint"`, `compatibilityDate: "2026-12-08"`, `compatibilityFlags: ["nodejs_compat"]`, `notFoundHandling: "single-page-application"`, `runWorkerFirst: ["/api/*", "/auth", "/share/*"]`, full `observability` (logs + traces enabled), and declares `STUDY_KV: bindings.kv()` + `ASSETS: bindings.assets()`.
* **[`vite.config.ts`](studysprint/cloudflare/vite.config.ts)**: Configures `publicDir: "../build/web"` with `@cloudflare/vite-plugin` so Flutter Web assets bundle automatically on `cf deploy`.
* **[`src/index.ts`](studysprint/cloudflare/src/index.ts)** helper &amp; handler functions:
  * **HTTP &amp; Sanitization**: `jsonResponse`, `htmlResponse`, `corsHeaders`, `escapeHtml`, `requireWorkspaceId`, `readJsonBody`.
  * **Calendar &amp; Input Safety**: `isValidCalendarDate`, `localTodayIso` (`Date.now() + 14h` UTC offset so client timezones up to `UTC+14:00` are never blocked at midnight UTC), `validateSessionInput`.
  * **Web Crypto Security**: `bytesToHex`, `randomHex` (`crypto.getRandomValues`), `hashPassword` (**PBKDF2-SHA256**, `100,000` iterations, `256`-bit key), `constantTimeEqualHex`, `verifyPassword`, `hmacSha256Hex` (Razorpay signature check), and `getOptionalSecret` (`Reflect.get` for runtime-injected secrets).
  * **KV Storage &amp; Rendering**: `kvGetJson`, `kvPutJson`, `buildLocalCoachReply`, `defaultDemoGroup`, `renderAuthHtml`, `renderShareHtml`, and `default.fetch(request)`.

---

### 4.10 Express 5 + MongoDB / Atomic JSON Server ([`studysprint/server/`](studysprint/server))

* **[`server/index.mjs`](studysprint/server/index.mjs)**: Loads `WorkspaceStore`, initializes optional `MONGODB_URI`, mounts `createApp` serving both `/api/*` and static `build/web` on `0.0.0.0:4000` (enabling LAN mobile testing).
* **[`server/storage.mjs`](studysprint/server/storage.mjs) — `WorkspaceStore`**:
  * Dual adapter seamlessly switching between MongoDB (`workspaces`, `shares`, `focus_status`, `groups`, `users` collections) and Local JSON Store (`data/store.json`).
  * `_flushFile()`: Serializes writes on `_writeQueue` via atomic write-to-`.tmp` + `fs.rename`.
  * Methods: `init`, `getWorkspace`, `saveWorkspace`, `saveShare`, `getShare`, `setFocusStatus`, `getFocusStatus`, `getGroup`, `saveGroup`, `getUserByEmail`, `saveUser`, `close`.
* **[`server/app.mjs`](studysprint/server/app.mjs)**: Exports `isValidCalendarDate`, `localTodayIso` (`UTC+14:00` safe), `validateSessionInput`, and `createApp({ store, webDistDir, env })`, using `crypto.scryptSync` + `crypto.timingSafeEqual` for user auth and `crypto.createHmac('sha256', ...)` for Razorpay verification.

---

## RESTful API &amp; KV Key Schema Reference

### API Endpoints (Cloudflare Worker &amp; Express 5)

| Method | Endpoint | Auth / Scope | Purpose &amp; Behavior |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/health` | Public | Returns `{ ok, service, database, groqConfigured, razorpayTestConfigured }` |
| `POST` | `/api/auth/signup` | Optional `X-Workspace-Id` | Creates user with salted PBKDF2 (`Worker`) / scrypt (`Express`) hash, role, Class &amp; Board (`409` on duplicate email) |
| `POST` | `/api/auth/login` | Public | Constant-time password verification returning user profile &amp; linked `workspaceId` (`401` on mismatch) |
| `GET` | `/auth` | Public | Accessible SSR HTML Sign In / Sign Up portal (`autofill`, `:user-invalid`, `clamp()`, `100dvh`, `forced-colors`) |
| `GET` / `PUT` | `/api/workspace` | `X-Workspace-Id` | Reads or atomically validates &amp; saves the entire `WorkspaceData` snapshot |
| `POST` | `/api/sessions` | `X-Workspace-Id` | Validates calendar date/minutes/confidence (`400` on invalid) and prepends study session |
| `GET` / `POST` | `/api/focus-status` | `X-Workspace-Id` | Synchronizes active Pomodoro lock, subject, `blockedDomains`, and `blockShorts` for extension/clients |
| `POST` | `/api/coach/ask` | `X-Workspace-Id` | Calls Groq `llama-3.3-70b-versatile` or falls back to `buildLocalCoachReply` |
| `POST` | `/api/quiz/generate` | `X-Workspace-Id` | Requests `3–6` exam-calibrated MCQs from Groq JSON mode (`response_format: json_object`) |
| `GET` / `POST` | `/api/groups`, `/api/groups/:code`, `/:code/join`, `/:code/message` | `X-Workspace-Id` | Creates random-coded groups, syncs member leaderboard entries, and persists last 30 squad messages |
| `POST` | `/api/pledge/create-order` | `X-Workspace-Id` | Creates Razorpay Test Mode order (`₹10–₹5,000`) via Basic Auth or falls back to sandbox order ID |
| `POST` | `/api/pledge/verify` | `X-Workspace-Id` | Verifies Razorpay `orderId\|paymentId` HMAC-SHA256 signature (`sandbox_verified` allowed in sandbox mode) |
| `POST` / `GET` | `/api/share`, `/share/:shareId` | `X-Workspace-Id` (create) | Generates `5`-byte hex share IDs and serves accessible dark/light-mode mentor progress snapshots |

### Cloudflare Workers KV Key Naming (`STUDY_KV`)

| Key Pattern | Value Stored |
| :--- | :--- |
| `ws:<workspaceId>` | Full JSON `WorkspaceData` payload |
| `user:<lowercaseEmail>` | User account record (`name`, `email`, `role`, `studentClass`, `boardOrExam`, `workspaceId`, `salt`, `hash`) |
| `focus:<workspaceId>` | Active Focus Shield JSON (`active`, `subject`, `blockedDomains`, `blockShorts`) |
| `share:<shareId>` | Read-only progress snapshot payload rendered by `/share/:shareId` |
| `group:<CODE>` | Study group metadata, member leaderboard stats, and recent squad messages |

---

## Security, Accessibility &amp; Reliability Engineering

* **Zero Tracked Secrets**: API keys (`GROQ_API_KEY`, `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `MONGODB_URI`) are injected strictly via `.env` (gitignored) or Cloudflare Workers secrets (`cf deploy --secrets-file`), never committed to Git.
* **Cryptographic Auth &amp; Timing-Safe Comparisons**: Uses Web Crypto PBKDF2-SHA256 (`100k` rounds) on Edge Workers, `scryptSync` on Node, and constant-time equality (`constantTimeEqualHex` / `crypto.timingSafeEqual`) for passwords and HMAC webhooks.
* **Extension Security**: Zero inline `<script>` tags inside Chrome Extension pages (`blocked.html` loads external `blocked.js`), conforming strictly to Manifest V3 Content Security Policy.
* **Accessibility (WCAG 2.1 AA)**: High-contrast Orange/White palette (`#B83A06` / `#FFFFFF` = `5.76:1`), semantic headings &amp; live regions (`Semantics`, `aria-live="polite"`, `aria-invalid`), `>= 48dp` interactive hit areas, Show Password toggle, `prefers-color-scheme: dark`, `@media (forced-colors: active)`, and verified layouts at `2.0x` text scale on `375x812`.

---

## Tech Stack &amp; Core Competencies (ATS Skill Matrix)

| Domain | Technologies, Protocols &amp; Engineering Patterns |
| :--- | :--- |
| **Frontend &amp; Cross-Platform UI** | Flutter (`3.29+`), Dart (`^3.7.2`), Material 3, Custom Painting (`CustomPainter` Charts &amp; Rings), Reactive State (`ChangeNotifier`, `ListenableBuilder`), Responsive Web &amp; Mobile Architecture (`NavigationRail`, `NavigationBar`), Conditional Platform Imports (`dart.library.js_interop`), JS Interop (`package:web`), Progressive Web App (`manifest.json`), WCAG 2.1 AA Accessibility |
| **Cloud &amp; Serverless Edge** | Cloudflare Workers, Cloudflare CLI (`cf`), `@cloudflare/vite-plugin`, Workers Static Assets (`env.ASSETS`), Cloudflare Workers KV (`STUDY_KV`), Web Crypto API (`crypto.subtle` PBKDF2 &amp; HMAC-SHA256), Edge Observability (Structured JSON Logs &amp; Traces), Vitest + `@cloudflare/vitest-plugin` (`workerd` Runtime Tests) |
| **Backend &amp; Databases** | Node.js, Express (`^5.3.0`), RESTful API Design, CORS Middleware, Server-Side HTML Rendering (SSR), MongoDB (`^6.15.0`), Dual-Adapter Persistence (`WorkspaceStore`), Atomic Crash-Safe File Writes (`tmp` + `rename` Queue), `node:test` Integration Testing |
| **AI, Payments &amp; Security** | Groq LLM Inference (`llama-3.3-70b-versatile`, Structured JSON Output), Deterministic Rule-Based Fallback Engine, Razorpay Orders &amp; Checkout Integration (Test Mode), HMAC-SHA256 Signature Verification, PBKDF2 / Scrypt Salted Password Hashing, Constant-Time Equality Checks, Zero-Trust Secret Hygiene |
| **Browser &amp; Mobile Native** | Chrome Extensions (**Manifest V3**, Service Workers, `chrome.tabs`, `chrome.storage.local`, CSP Compliance), Android Kotlin (`MainActivity.kt`), Flutter `MethodChannel`, Android `UsageStatsManager` &amp; `AppOpsManager` |

---

## Repository Layout &amp; Developer Setup

```text
.
├── .gitignore                            # Ignores build outputs, dependencies, .env, .wrangler, .cloudflare, runtime JSON
├── LICENSE
├── README.md                             # Detailed system architecture, diagrams, API & function-level reference
└── studysprint/
    ├── android/.../MainActivity.kt       # Kotlin UsageStatsManager MethodChannel bridge
    ├── assets/images/                    # StudySprint brand logo (logo.svg, logo.jpg)
    ├── cloudflare/                       # Cloudflare Workers deployment (cf CLI + Vite plugin + KV)
    │   ├── cloudflare.config.ts
    │   ├── vite.config.ts
    │   ├── src/index.ts
    │   └── test/index.test.ts
    ├── extension/                        # Chrome Extension Manifest V3 distraction blocker
    │   ├── manifest.json
    │   ├── background.js
    │   ├── popup.html & popup.js
    │   └── blocked.html & blocked.js
    ├── lib/                              # Flutter Web & Android client source
    │   ├── core/                         # app_theme.dart, date_utils.dart, validators.dart
    │   ├── models/                       # study_models.dart
    │   ├── screens/                      # auth, home_shell, overview, focus, history, plan, groups, coach, parent
    │   ├── services/                     # analytics_engine, api_sync_service, curriculum_quiz_bank, focus_guard*, sample_data, storage_service
    │   ├── state/                        # study_state.dart
    │   └── widgets/                      # charts, profile_setup_sheet, session_editor_sheet, topic_quiz_dialog
    ├── server/                           # Self-hosted Node.js + Express 5 + MongoDB/JSON server
    │   ├── app.mjs
    │   ├── index.mjs
    │   ├── storage.mjs
    │   └── test/api.test.mjs
    ├── test/widget_test.dart             # Flutter unit, widget, auth, responsive & WCAG accessibility suite
    └── web/                              # Flutter Web PWA index, manifest, icons & Razorpay script tag
```

### Quick Start Options

#### Option A — Use Live Cloudflare Edge Deployment
Open [https://studysprint.developermeetratwani.workers.dev](https://studysprint.developermeetratwani.workers.dev) directly (no login needed, or click **Login / Sign Up** / visit `/auth`).

#### Option B — Run Locally with Express 5 Server
```bash
cd studysprint
flutter pub get
flutter build web --release

cd server
npm install
npm start
```
Open `http://localhost:4000` in your browser (or `http://<YOUR_LAN_IP>:4000` on your phone).

#### Option C — Deploy to Cloudflare Workers with `cf`
```bash
cd studysprint
flutter build web --release

cd cloudflare
npm install
cf deploy
```
Optional secrets (`GROQ_API_KEY`, `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`) can be uploaded per version using `cf deploy --secrets-file <path-to-ignored-json>`.

---

## Automated Testing &amp; Production Verification

| Suite | Command | Verified Result |
| :--- | :--- | :--- |
| **Flutter Static Analysis &amp; Widget/WCAG Suite** | `cd studysprint && flutter analyze && flutter test` | **0 analyzer issues**, **9/9 tests passed** (`StudyDateUtils`, `StudyValidators`, `AnalyticsEngine`, `CurriculumQuizBank`, `AuthScreen`, `375x812` mobile overflow &amp; `2.0x` text scale WCAG checks) |
| **Cloudflare Workers Typecheck &amp; `workerd` Suite** | `cd studysprint/cloudflare && npm run typecheck && npm test` | **0 TypeScript errors**, **1/1 `workerd` integration test passed** (`/api/health`, `/api/auth/signup`, `/api/auth/login`, impossible calendar rejection, `/auth` HTML) |
| **Express Backend Integration Suite** | `cd studysprint/server && npm test` | **2/2 suites passed** (`isValidCalendarDate`, `validateSessionInput`, REST workspace, sessions, coach, share snapshot, Razorpay sandbox order, quiz, groups, auth) |
| **Live Production Browser Check** | `https://studysprint.developermeetratwani.workers.dev` | **HTTP `200`** across `/`, `/auth`, `/api/health`, `PUT /api/workspace`, `POST /api/groups/SS-10CBSE/join`; **0 console errors**, **0 failed requests**, **0 overflow** at `1280x800` &amp; `375x812` |

See [`studysprint/README.md`](./studysprint/README.md), [`studysprint/prd.md`](./studysprint/prd.md), and [`studysprint/architecture.md`](./studysprint/architecture.md) for product requirements and planning history.
