<div align="center">
  <img src="studysprint/assets/images/logo.svg" alt="StudySprint Logo" width="112" height="112" />
  <h1>StudySprint — Smart Study Planner, AI Topic Coach &amp; Focus Shield</h1>
  <p>
    <strong>Full-Stack Offline-First Cross-Platform Study Operating System</strong><br />
    Flutter Web &amp; Android (Dart) &bull; Node.js &amp; Express 5 REST API &bull; MongoDB / Atomic JSON Store &bull; Groq LLaMA-3.3-70B &bull; Razorpay Test Mode &bull; Chrome Extension (Manifest V3)
  </p>

  <p>
    <strong>Live Demo (Cloudflare Workers + Edge KV):</strong>
    <a href="https://studysprint.developermeetratwani.workers.dev">https://studysprint.developermeetratwani.workers.dev</a>
    &bull; <a href="https://studysprint.developermeetratwani.workers.dev/auth">Web Auth Portal (/auth)</a>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.29%2B-02569B?logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-3.7%2B-0175C2?logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Node.js-Express%205-339933?logo=nodedotjs&logoColor=white" alt="Node.js Express 5" />
    <img src="https://img.shields.io/badge/Database-MongoDB%20%2B%20JSON%20Fallback-47A248?logo=mongodb&logoColor=white" alt="MongoDB" />
    <img src="https://img.shields.io/badge/AI-Groq%20LLaMA%203.3%2070B-EA580C" alt="Groq AI" />
    <img src="https://img.shields.io/badge/Payments-Razorpay%20Test%20HMAC-0C2451" alt="Razorpay" />
    <img src="https://img.shields.io/badge/Extension-Chrome%20Manifest%20V3-4285F4?logo=googlechrome&logoColor=white" alt="Chrome Manifest V3" />
    <img src="https://img.shields.io/badge/Accessibility-WCAG%202.1%20AA-166534" alt="WCAG 2.1 AA" />
  </p>
</div>

---

## Executive Summary

**StudySprint** is a production-structured, cross-platform educational productivity and distraction-control platform engineered for **IAIB 2026** (built inside [`studysprint/`](./studysprint)). It unifies **study telemetry, spaced-repetition scheduling, AI-generated board/entrance quizzes, Regain-style app/website blocking, peer study groups with live leaderboards, and a Parent Accountability Portal** behind an **offline-first hybrid architecture** that launches immediately with zero mandatory login wall.

### Engineering Highlights

* **Zero-Friction Offline-First Sync**: Persists immediately to browser `localStorage` (`shared_preferences`) while asynchronously synchronizing workspaces via anonymous `X-Workspace-Id` headers or optional **Student / Parent** accounts to **Node.js + Express 5 + MongoDB** (with automatic atomic JSON file fallback).
* **Multi-Surface Distraction Shield**: Combines Web Page Visibility detection, an isolated **Manifest V3 Chrome Extension** (service worker polling `/api/focus-status` with CSP-compliant scripts), and a **Kotlin Android `MethodChannel` bridge** wrapping `UsageStatsManager` for foreground app detection.
* **Syllabus-Aware AI & Deterministic Fallbacks**: Integrates **Groq Chat Completions (`llama-3.3-70b-versatile`)** for AI Study Coaching and MCQ Topic Quiz generation (`Class 6–12`, `CBSE`, `ICSE`, `State Board`, `JEE`, `NEET UG`, `CUET`, `Olympiad / NTSE`), backed by a built-in deterministic local coach and `CurriculumQuizBank` when offline.
* **Cryptographic Security & Payment Integrity**: Implements Node `crypto.scryptSync` + per-user random salt password hashing, constant-time `crypto.timingSafeEqual` verification, **Razorpay Test Mode** order creation, and **HMAC-SHA256** payment signature validation.
* **Accessible & Responsive UI/UX**: Verified against **WCAG 2.1 AA** tap target (`>= 48dp`), semantic labeling, and color contrast (`>= 4.5:1` / `#B83A06` on `#FFFFFF`) guidelines across desktop (`1280x800`), mobile (`375x812`), dark/forced-colors web portals, and `2.0x` accessibility text scaling.

---

## System Architecture

### 1. High-Level Hybrid Architecture

```mermaid
flowchart TD
    subgraph Client["Cross-Platform Client (Flutter 3.29 / Dart 3.7)"]
        UI["Responsive Material 3 UI (Overview, Focus, History, Plan, Groups, Coach, Parent, Auth)"]
        State["StudyState (ChangeNotifier State Engine)"]
        Domain["Domain & Analytics Engine (Validators, Neglect Alerts, SRS Queue, CustomPainter Charts)"]
        LocalDB["Offline Store (shared_preferences / localStorage)"]
        AndroidBridge["Kotlin MethodChannel (UsageStatsManager Foreground Guard)"]
    end

    subgraph Extension["Browser Companion (Chrome Extension Manifest V3)"]
        Worker["Service Worker (background.js + chrome.alarms)"]
        ShieldUI["CSP-Safe Shield UI (blocked.html + blocked.js + popup.html)"]
    end

    subgraph Backend["Node.js + Express 5 REST API (server/)"]
        API["REST Controller (/api/auth, /api/workspace, /api/focus-status, /api/quiz, /api/groups, /api/pledge, /share)"]
        SSR["Accessible HTML Portals (/auth, /share/:shareId)"]
        Store["WorkspaceStore Dual Adapter"]
    end

    subgraph External["Persistence & External APIs"]
        Mongo["MongoDB Cluster / Local Atomic JSON Store"]
        Groq["Groq LLM API (llama-3.3-70b-versatile)"]
        Razorpay["Razorpay Orders API (Test Mode + HMAC-SHA256)"]
    end

    UI --> State
    State --> Domain
    State --> LocalDB
    State --> AndroidBridge
    State -. "REST + X-Workspace-Id" .-> API
    Worker -. "Polls /api/focus-status" .-> API
    Worker --> ShieldUI
    API --> Store
    Store --> Mongo
    API -. "Coaching & MCQ Generation" .-> Groq
    API -. "Order Creation & Signature Verify" .-> Razorpay
    API --> SSR
```

### 2. Focus Shield, Quiz Verification & Parent Accountability Flow

```mermaid
sequenceDiagram
    actor Student
    participant App as "StudySprint App (Flutter)"
    participant API as "Express 5 Backend"
    participant Ext as "Chrome Extension / Android Guard"
    participant AI as "Groq LLM / CurriculumQuizBank"
    participant Parent as "Parent Portal + Razorpay"

    Student->>App: Select Class & Board/Exam, start 25m Focus Sprint
    App->>API: POST /api/focus-status (active=true, blockedDomains)
    Ext->>API: GET /api/focus-status (periodic poll)
    Ext-->>Student: Redirects distracting site to blocked.html
    Student->>App: Complete sprint & save study session
    App->>API: POST /api/quiz/generate (subject, topic, studentClass, boardOrExam)
    AI-->>App: Exam-calibrated MCQs (Groq or Local Fallback)
    Student->>App: Complete post-session quiz & record mastery %
    App->>API: PUT /api/workspace + POST /api/groups/:code/join (Leaderboard sync)
    Parent->>API: POST /api/pledge/create-order & /api/pledge/verify (HMAC-SHA256)
    Parent-->>Student: Unlocks Parent Progress Pass & reward goal tracking
```

### 3. Spaced Repetition & Smart Neglect Alert Engine

```mermaid
flowchart LR
    Log["Validated Study Session (Date, Subject, Topic, Minutes, Confidence 1-5)"] --> Validate["Strict Calendar & Input Validator (Rejects Feb 30 / Future Dates / <=0 mins)"]
    Validate --> Window["Rolling 7-Day UTC Day-Diff Window (0..6 days)"]
    Validate --> Conf["Latest Session Confidence Score"]

    Window --> GapCheck{"Remaining Goal > 0h?"}
    GapCheck -- "Yes" --> GapAlert["Alert: Weekly Hours Shortfall"]
    GapCheck -- "No" --> GoalMet["Status: Weekly Target Met"]

    Window --> NeglectCheck{"Days Since Subject >= 3?"}
    NeglectCheck -- "Yes" --> NeglectAlert["Priority Revision Reminder"]
    NeglectCheck -- "No" --> ClearAlert["Alert Cleared Automatically"]

    Conf -- "1 or 2" --> R1["SRS Next Review: +1 Day (Urgent)"]
    Conf -- "3" --> R3["SRS Next Review: +3 Days"]
    Conf -- "4" --> R5["SRS Next Review: +5 Days"]
    Conf -- "5" --> R7["SRS Next Review: +7 Days"]
```

---

## Core Features & Module Breakdown

| Module | Capabilities Delivered | Key Source Files |
| :--- | :--- | :--- |
| **F1–F6 Study Core** | Calendar-validated logging, newest-first persisted history, bottom-sheet edit & undo delete, search + multi-filter + CSV export, weekly hours goal KPIs, and date-based neglect/shortfall alerts | [`validators.dart`](studysprint/lib/core/validators.dart), [`date_utils.dart`](studysprint/lib/core/date_utils.dart), [`analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart), [`history_tab.dart`](studysprint/lib/screens/history_tab.dart), [`overview_tab.dart`](studysprint/lib/screens/overview_tab.dart) |
| **Student & Parent Auth** | Sign In / Sign Up (`Student` or `Parent` role), `Class 6–12` & `Board / Exam` onboarding, show/hide password toggle, scrypt salted hashing, plus 1-click **Guest / Demo** entry and standalone `/auth` web portal | [`auth_screen.dart`](studysprint/lib/screens/auth_screen.dart), [`profile_setup_sheet.dart`](studysprint/lib/widgets/profile_setup_sheet.dart), [`app.mjs`](studysprint/server/app.mjs) |
| **Regain Focus Shield** | Configurable Pomodoro timer (`15/25/45/50m`), Web Audio cue, tab/app-switch integrity score, Mind Dump scratchpad, Chrome Manifest V3 URL/Shorts blocker, and Android Kotlin `UsageStatsManager` hook | [`focus_tab.dart`](studysprint/lib/screens/focus_tab.dart), [`focus_guard_web.dart`](studysprint/lib/services/focus_guard_web.dart), [`MainActivity.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/MainActivity.kt), [`background.js`](studysprint/extension/background.js) |
| **AI Coach & Topic Quiz** | Dynamic practice quizzes tailored to Class & Board/Exam via Groq LLaMA-3.3-70B with deterministic curriculum fallback, plus AI study priority advisor | [`topic_quiz_dialog.dart`](studysprint/lib/widgets/topic_quiz_dialog.dart), [`curriculum_quiz_bank.dart`](studysprint/lib/services/curriculum_quiz_bank.dart), [`coach_tab.dart`](studysprint/lib/screens/coach_tab.dart) |
| **Planning & Analytics** | Subject -> chapter syllabus progress tree, Spaced Repetition revision queue, exam countdown pace calculator, Mon–Sun planned vs actual timetable, and `CustomPainter` charts | [`plan_tab.dart`](studysprint/lib/screens/plan_tab.dart), [`charts.dart`](studysprint/lib/widgets/charts.dart) |
| **Groups & Parent Portal** | Shareable group invite codes, live study leaderboard & group chat, Parent KPI overview, read-only mentor snapshot links (`/share/:id`), and Razorpay Test Mode pledge checkout | [`groups_tab.dart`](studysprint/lib/screens/groups_tab.dart), [`parent_tab.dart`](studysprint/lib/screens/parent_tab.dart), [`api_sync_service.dart`](studysprint/lib/services/api_sync_service.dart) |

---

## RESTful API Reference (`studysprint/server/app.mjs`)

| Method | Endpoint | Purpose |
| :--- | :--- | :--- |
| `GET` | `/api/health` | Service health check reporting active persistence engine (`MongoDB` or `Local JSON Store`) & configured integrations |
| `POST` | `/api/auth/signup` | Registers Student/Parent account with `scrypt` salted hash, role, Class, Board/Exam, and linked `workspaceId` |
| `POST` | `/api/auth/login` | Verifies email & password via `crypto.timingSafeEqual` and restores account profile & workspace |
| `GET` | `/auth` | Accessible semantic HTML Sign In / Sign Up portal (`autofill`, `:user-invalid`, `clamp()`, `dvh`, `forced-colors`) |
| `GET` / `PUT` | `/api/workspace` | Fetches or saves full workspace state scoped by `X-Workspace-Id` |
| `POST` | `/api/sessions` | Validates and appends a study session server-side (rejects impossible or future dates) |
| `GET` / `POST` | `/api/focus-status` | Publishes active sprint lock status & blocked domains for the Chrome Extension service worker |
| `POST` | `/api/coach/ask` | Generates study recommendations via Groq LLM or deterministic local heuristic fallback |
| `POST` | `/api/quiz/generate` | Generates Class & Board/Exam-aligned MCQs via Groq JSON mode with local fallback signal |
| `GET` / `POST` | `/api/groups`, `/api/groups/:code`, `/:code/join`, `/:code/message` | Creates study groups, syncs member leaderboard metrics, and posts real-time group messages |
| `POST` | `/api/pledge/create-order`, `/api/pledge/verify` | Creates Razorpay Test Mode / Sandbox orders and verifies HMAC-SHA256 payment signatures |
| `POST` / `GET` | `/api/share`, `/share/:shareId` | Generates and renders WCAG AA, dark-mode-ready read-only mentor progress snapshots |

---

## Tech Stack & Core Competencies

| Category | Technologies & Patterns |
| :--- | :--- |
| **Frontend & Mobile** | Flutter (`3.29+`), Dart (`^3.7.2`), Material 3 Design System, `CustomPainter`, `ChangeNotifier` / `ListenableBuilder`, Responsive Layout (`NavigationBar` / `NavigationRail`), Conditional Web/Native Imports, Progressive Web App (`manifest.json`), Accessibility (`WCAG 2.1 AA`, `Semantics`, `AutofillGroup`) |
| **Backend & Database** | Node.js, Express (`^5.3.0`), RESTful API Architecture, CORS Middleware, MongoDB Node Driver (`^6.15.0`), Atomic File I/O Persistence (`tmp` + `rename` write queue), Dual-Adapter Storage Pattern (`WorkspaceStore`) |
| **AI, Payments & Security** | Groq Inference API (`llama-3.3-70b-versatile`, structured JSON responses), Razorpay Test Mode Checkout & Orders API, HMAC-SHA256 Signature Verification, `crypto.scryptSync` Salted Password Hashing, `crypto.timingSafeEqual`, Zero-Secret Environment Isolation |
| **Browser & Native OS** | Chrome Extension **Manifest V3**, Service Workers (`background.js`), `chrome.tabs` / `chrome.storage.local` / `chrome.alarms`, Strict Extension CSP Compliance, Android Kotlin `MethodChannel`, `UsageStatsManager` |
| **Testing & Quality** | `flutter analyze` static analysis, Flutter Widget & Accessibility Guideline Tests (`androidTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`, `2.0x` font scale), Node.js Built-in Test Runner (`node --test`), Responsive Viewport Verification (`1280x800` & `375x812`) |

---

## Repository Structure

```text
.
├── .gitignore                        # Ignores dependencies, build outputs, .env files, and runtime JSON data
├── LICENSE
├── README.md                         # System overview, architecture diagrams, API docs & setup guide
└── studysprint/                      # Full-stack Flutter + Node.js + Chrome Extension workspace
    ├── assets/images/                # Brand logo (logo.svg, logo.jpg)
    ├── android/.../MainActivity.kt   # Kotlin UsageStatsManager MethodChannel for Android app guard
    ├── extension/                    # Chrome Extension Manifest V3 distraction blocker
    │   ├── manifest.json
    │   ├── background.js
    │   ├── popup.html & popup.js
    │   └── blocked.html & blocked.js
    ├── lib/
    │   ├── core/                     # WCAG AA theme tokens, strict calendar date math, input validators
    │   ├── models/                   # Typed workspace, session, quiz, group, profile & parent models
    │   ├── screens/                  # Overview, Focus, History, Plan, Groups, Coach, Parent, Auth screens
    │   ├── services/                 # Analytics, SRS, Groq/REST client, CurriculumQuizBank, FocusGuard
    │   ├── state/                    # Offline-first StudyState controller
    │   └── widgets/                  # CustomPainter charts, Profile sheet, Session editor, TopicQuizDialog
    ├── server/                       # Express 5 + MongoDB/JSON backend + SSR /auth and /share portals
    │   ├── app.mjs
    │   ├── index.mjs
    │   ├── storage.mjs
    │   └── test/api.test.mjs
    ├── test/widget_test.dart         # Unit, widget, responsive & WCAG accessibility test suite
    └── web/                          # Flutter Web PWA shell & Razorpay script hook
```

---

## Getting Started (Local Setup)

### 1. Build Flutter Web & Run the Express Backend

```bash
cd studysprint
flutter pub get
flutter build web --release

cd server
npm install
npm start
```

Open `http://localhost:4000` in a browser (no login required for demo mode, or visit `/auth` / click **Login / Sign Up** to test Student & Parent accounts).

### 2. Optional Server Environment Variables (`studysprint/server/.env`)

Never commit secrets to version control. Configure optional integrations in `studysprint/server/.env` (gitignored):

```env
PORT=4000
MONGODB_URI=your_mongodb_connection_string_optional
GROQ_API_KEY=your_groq_api_key_optional
RAZORPAY_KEY_ID=your_razorpay_test_key_id_optional
RAZORPAY_KEY_SECRET=your_razorpay_test_key_secret_optional
```

Without any environment variables, StudySprint automatically runs with browser `localStorage`, the local JSON store (`server/data/`), the Local Study Coach, `CurriculumQuizBank`, and Sandbox Pledge verification.

### 3. Load the Chrome Extension Blocker (Optional)

1. Open `chrome://extensions` and enable **Developer mode**.
2. Click **Load unpacked** and select `studysprint/extension`.
3. Open the extension popup, set `http://localhost:4000` (and optional Workspace ID), and click **Connect Shield**.

### 4. Run Automated Verification Suites

```bash
# Flutter static analysis & unit/widget/WCAG accessibility tests
cd studysprint
flutter analyze
flutter test

# Backend REST API & Auth integration tests
cd server
npm test
```

> **Verified Test Status**: `flutter analyze` (`0` issues), `flutter test` (`9/9` passing including WCAG 2.1 AA contrast, labeled tap targets, and `2.0x` text scaling on `375x812`), and `server` `npm test` (`2/2` suites passing).

See [`studysprint/README.md`](./studysprint/README.md), [`studysprint/prd.md`](./studysprint/prd.md), and [`studysprint/architecture.md`](./studysprint/architecture.md) for product specifications and design notes.
