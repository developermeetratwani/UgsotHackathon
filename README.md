<div align="center">
  <img src="studysprint/assets/images/logo.jpg" alt="StudySprint Logo" width="120" height="120" style="border-radius: 24px;" />
  <h1>StudySprint — Cross-Platform Study Planner, AI Coach, Native Android APK Blocker &amp; Chrome MV3 Extension</h1>
  <p>
    <strong>Production Offline-First EdTech &amp; Digital Wellbeing Platform</strong><br />
    Flutter (Web PWA &amp; Android) &bull; Native Android Kotlin (<code>AccessibilityService</code> + <code>UsageStatsManager</code> + <code>AudioTrack</code> + <code>WebView</code>) &bull; Chrome Extension (Manifest V3) &bull; Cloudflare Workers + Edge KV &bull; Node.js / Express 5 + MongoDB &bull; Groq LLaMA-3.3-70B &bull; Razorpay HMAC Checkout
  </p>
  <p>
    <a href="https://studysprint.developermeetratwani.workers.dev">Live Web App</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/download">Download Android APK (v1.0.6+7)</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/auth">SSR Auth Portal (/auth)</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/api/health">Edge Health (/api/health)</a>
  </p>
  <p>
    <img src="https://img.shields.io/badge/Release-v1.0.6%2B7-83D65C?style=flat-square&labelColor=081106" alt="Release v1.0.6+7" />
    <img src="https://img.shields.io/badge/Flutter-3.29%2B%20%7C%20Dart%203.7-02569B?logo=flutter&logoColor=white" alt="Flutter 3.29+ / Dart 3.7" />
    <img src="https://img.shields.io/badge/Android%20APK-Kotlin%20Accessibility%20Shield%20(23.0%20MB)-3DDC84?logo=android&logoColor=black" alt="Android Kotlin APK" />
    <img src="https://img.shields.io/badge/Chrome%20Extension-Manifest%20V3%20Web%20Blocker-4285F4?logo=googlechrome&logoColor=white" alt="Chrome Extension Manifest V3" />
    <img src="https://img.shields.io/badge/Edge-Cloudflare%20Workers%20%2B%20KV-F38020?logo=cloudflare&logoColor=white" alt="Cloudflare Workers + KV" />
    <img src="https://img.shields.io/badge/Backend-Express%205%20%2B%20MongoDB-339933?logo=nodedotjs&logoColor=white" alt="Node.js Express 5 + MongoDB" />
    <img src="https://img.shields.io/badge/AI-Groq%20LLaMA--3.3--70B-83D65C" alt="Groq LLaMA 3.3 70B" />
    <img src="https://img.shields.io/badge/Payments-Razorpay%20HMAC--SHA256-0C2451" alt="Razorpay Test Mode" />
    <img src="https://img.shields.io/badge/Accessibility-WCAG%202.1%20AA%20Verified-166534" alt="WCAG 2.1 AA" />
  </p>
</div>

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [Native Android APK &amp; Chrome MV3 Extension Distraction-Blocking Suite](#native-android-apk--chrome-mv3-extension-distraction-blocking-suite)
3. [Complete MVP &amp; Extended Features Inventory](#complete-mvp--extended-features-inventory)
4. [Senior-Level System Architecture &amp; Engineering Diagrams](#senior-level-system-architecture--engineering-diagrams)
5. [Core Codebase Modules &amp; Function Architecture](#core-codebase-modules--function-architecture)
6. [REST API &amp; Storage Data Contracts](#rest-api--storage-data-contracts)
7. [Security, Cryptographic Auth &amp; WCAG 2.1 AA Accessibility](#security-cryptographic-auth--wcag-21-aa-accessibility)
8. [ATS Technical Skills &amp; Engineering Competency Matrix](#ats-technical-skills--engineering-competency-matrix)
9. [Clean Repository Structure &amp; Local Development](#clean-repository-structure--local-development)
10. [Verified Quality Gates &amp; Live Deployment Evidence](#verified-quality-gates--live-deployment-evidence)

---

## Executive Summary

**StudySprint** is a full-stack, offline-first academic execution and digital wellbeing operating system built across **four synchronized runtimes**: a responsive Flutter Web PWA and Material 3 client, a **native Android APK (`v1.0.6+7`)**, a **Chrome Extension (Manifest V3)** for web distraction blocking, and dual interchangeable backends (**Cloudflare Workers + KV** at the edge and **Node.js / Express 5 + MongoDB** for self-hosted deployments).

Students lose consistency not from lack of content, but from invisible subject neglect and unguarded digital distractions. StudySprint closes that loop:

* **Deterministic Academic Engine (`F1–F6`)**: Validates every log against real calendar geometry (`StudyValidators`), evaluates rolling 7-day study windows (`[today - 6d, today]`), triggers **3-day subject neglect** and **weekly shortfall** alerts, computes spaced-repetition queues (`+1d` / `+3d` / `+5d` / `+7d`), and renders custom 2D visualizations (`SubjectHoursChart`, `ConfidenceLineChart`, `PomodoroRingPainter`, `GoalRadialRing`).
* **Real Device-Level + Browser-Level Blocking**: Ships an actual **Android APK** (`FocusAccessibilityService` + `FocusShieldService`) for OS-level app/Shorts blocking AND a **Chrome MV3 Extension** (`background.js`) for browser domain/Reels/Shorts interception—backed by an in-app Page Visibility focus integrity monitor.
* **Curriculum AI Coach, Topic Quizzes, WhatsApp Squads &amp; Parent Pass**: Powered by **Groq `llama-3.3-70b-versatile`** (with zero-downtime local fallbacks), direct **WhatsApp / native OS sharing**, and **HMAC-SHA256 verified Razorpay Test Mode** checkout across both web browsers and Android WebView (`RazorpayCheckoutActivity`).

---

## Native Android APK &amp; Chrome MV3 Extension Distraction-Blocking Suite

Unlike web-only planners that merely show a timer, StudySprint ships **two dedicated native/browser enforcement surfaces** synchronized over `/api/focus-status`:

### 1. Native Android Application (`studysprint.apk` — `v1.0.6+7`, `23.0 MB`)
* **Distribution**: Packaged inside static assets at `web/downloads/studysprint.apk` and served directly via SSR landing page [`/download`](https://studysprint.developermeetratwani.workers.dev/download).
* **Primary Instant Blocker (`FocusAccessibilityService.kt`)**: Uses Android `AccessibilityService` (`TYPE_ACCESSIBILITY_OVERLAY`) to detect foreground package switches immediately—blocking target distracting apps (Instagram, Snapchat, X/Twitter, Reddit, games, custom package IDs) **and inspecting accessibility UI node trees** (`containsShortsNode` / `containsReelsNode`) to block **YouTube Shorts** and **Instagram Reels** without blocking educational long-form study lectures.
* **Foreground Backup Engine (`FocusShieldService.kt`)**: Runs a persistent Android `ForegroundService` backed by `UsageStatsManager` (`UsageEvents`) and shared `SharedPreferences` (`studysprint_shield_prefs`) with an `APP_SYNONYMS` normalizer mapping friendly app names (`instagram`, `youtube`, `snapchat`, etc.) to Android package IDs.
* **Native Audio &amp; Payment Bridges**:
  * `FocusAudioEngine.kt`: Streams procedural PCM soundscapes directly through Android `AudioTrack` (`22050 Hz`, `CHANNEL_OUT_MONO`, `ENCODING_PCM_16BIT`) for offline background study audio.
  * `RazorpayCheckoutActivity.kt`: Opens Razorpay Checkout in a native Android `WebView` with `@JavascriptInterface` completion callbacks and UPI intent routing (`Intent.ACTION_VIEW` for non-HTTP payment schemes) so mobile checkout works identically to desktop.

### 2. Desktop Web-Presence Extension (`studysprint/extension/` — Chrome Manifest V3)
* **Architecture**: Built strictly to **Chrome Extension Manifest V3** standards (`manifest.json`, service worker `background.js`, CSP-safe `popup.html` / `popup.js`, accessible dark-mode `blocked.html` / `blocked.js`, and bundled PNG icons).
* **Host Sync**: Grants `tabs`, `storage`, and `alarms` permissions and connects to both `http://localhost:4000/*` and `https://studysprint.developermeetratwani.workers.dev/*` via `X-Workspace-Id`.
* **Enforcement Logic (`isDistractingUrl`)**: When Focus Lock is active (`status.active`), intercepts distracting domains (`instagram.com`, `snapchat.com`, `reddit.com`, `x.com`, `twitter.com`, or user-configured entries) as well as `youtube.com/shorts` and `instagram.com/reels`, redirecting blocked tabs to `blocked.html` displaying the active study subject and a one-click return button.

```bash
# Install Chrome Extension locally in 3 steps:
# 1. Open chrome://extensions and enable "Developer mode"
# 2. Click "Load unpacked" -> select studysprint/extension/
# 3. Click the StudySprint Shield icon -> paste your Workspace ID & API URL (localhost:4000 or workers.dev)
```

---

## Complete MVP &amp; Extended Features Inventory

### Core MVP Requirements (`F1–F6`)
* **`F1` — Study Session Logging &amp; Strict Validation**: Log `Date` (`YYYY-MM-DD`), `Subject`, `Topic`, `Minutes` (`1–1440`), `Confidence` (`1–5`), and optional `Concept Tag`; rejects blank subjects, non-positive/overflow minutes, impossible calendar dates (e.g., `2026-02-30`), and future study dates (`StudyValidators`).
* **`F2` — Editable Weekly Study Goal &amp; Progress Visualization**: Custom weekly hour target (`0.1–168h`), reactive `GoalRadialRing` completion indicator, and 7-day / all-time breakdown.
* **`F3` — Rolling 7-Day Window Analytics &amp; Custom Charts**: Exact `[today - 6d, today]` window computation (`AnalyticsEngine.compute`) powering responsive `SubjectHoursChart`, 7-day daily consistency bars, and `ConfidenceDotBar`.
* **`F4` — Weakest Subject Detection &amp; Priority Surfacing**: Automatically identifies the lowest-confidence subject across recorded sessions and surfaces corrective recommendations immediately on Overview &amp; Coach views.
* **`F5` — 3-Day Subject Neglect &amp; Weekly Shortfall Smart Alerts**: Real-time `SmartAlert` engine flagging any tracked subject unstudied for `&gt;= 3` calendar days (`critical`/`warning`) plus weekly goal pacing deficits—dynamically clearing as soon as a qualifying session is logged.
* **`F6` — Full History Log with Search, Filters, Inline Edit, Undo Delete &amp; CSV Export**: Newest-first timeline with instant keyword search, Subject/Concept-Tag/Date filters, bottom-sheet editor (`SessionEditorSheet`), accidental-delete recovery (`Undo` Snackbar), and downloadable CSV export.

### Full-Stack Extensions &amp; Student Engagement Features
* **Pomodoro &amp; Deep-Work Focus Timer (`FocusTab`)**: Configurable presets (`25/5`, `50/10`, or custom duration) with animated `PomodoroRingPainter`, Mind Dump distraction scratchpad, Focus Integrity score (`100% - 8% * distractions`), and one-tap **Save Sprint to Study Log**.
* **Subject → Chapter Syllabus Tree (`PlanTab`)**: Track per-chapter completion states and confidence scores across subjects.
* **Spaced Repetition Revision Queue**: Auto-schedules next revision date (`+1d` confidence `1–2`, `+3d` confidence `3`, `+5d` confidence `4`, `+7d` confidence `5`) and highlights overdue/due-today topics.
* **Exam Countdowns &amp; Daily Minute Pacing**: Tracks upcoming exam dates (`ExamTarget`), days remaining, and required daily minutes per subject.
* **Weekly Study Timetable (Planned vs. Actual)**: Assign `Mon–Sun` target blocks (`TimetableBlock`) and compare planned vs. actual hours logged.
* **Confidence Progression Chart (`ConfidenceLineChart`)**: Multi-session trend visualization proving subject mastery growth over time.
* **Study Streaks &amp; Mastery Badges**: Computes consecutive active study days and unlocks milestones (`First Sprint`, `3-Day Streak`, `10-Hr Week`, `Comeback Kid`, `Deep Focus`).
* **Offline Ambient Focus Soundscapes**: Zero-external-asset procedural audio engine (`Lofi Chords`, `Soft Rain`, `Forest Wind`, `Deep Focus 40Hz`, `White Noise`) with live volume slider via Web Audio API (`FocusGuardPlatform`) and Android `AudioTrack` (`FocusAudioEngine`).
* **Cross-Platform Authentication &amp; Academic Onboarding (`AuthScreen` + `/auth`)**: Email/password signup and login persisted via PBKDF2-SHA256 / scrypt with Class (`Class 6–12`) and Board/Track (`CBSE`, `ICSE`, `JEE`, `NEET`, `CUET`) selection; includes guest/sample-data launch (`SampleData.createRiyaSample()`).
* **Custom Profile Avatar Upload &amp; Presets (`UserAvatar`)**: Cross-platform photo upload compressed client-side to `144x144` JPEG (HTML `<canvas>` / Android `BitmapFactory`) plus 5 high-contrast preset avatars (`kAvatarPresets`).
* **Curriculum AI Coach &amp; Post-Study Topic Quizzes (`CoachTab` + `TopicQuizDialog`)**: Groq `llama-3.3-70b-versatile` study advice and 3–6 Class/Board-calibrated MCQs (backed offline by `CurriculumQuizBank`), automatically updating topic confidence after quiz completion.
* **Study Groups, Deep-Link Invites, Squad Chat &amp; Live Leaderboard (`GroupsTab`)**: Create or join groups via code or `?group=CODE` URL, post live check-ins, rank members by study hours, and trigger **one-tap WhatsApp (`wa.me` / `com.whatsapp`) or native OS Share Sheets**.
* **Parent Progress Portal, Read-Only Share Links &amp; Razorpay Test Checkout (`ParentTab`)**: Parent reward-goal tracker, anonymous server-rendered progress snapshots (`/share/:shareId`), and Focus Pledge / Parent AI Pass payments verified via Razorpay HMAC-SHA256 (`checkout.js` on web, `RazorpayCheckoutActivity` on Android).

---

## Senior-Level System Architecture &amp; Engineering Diagrams

### 1. Multi-Surface Platform Architecture

```mermaid
flowchart TD
    subgraph Client["Cross-Platform Flutter Client (Web PWA & Android)"]
        Shell["StudySprintApp -> AuthScreen / HomeShell (NavigationRail & NavigationBar)"]
        Tabs["Overview | Focus | History | Plan | Groups | Coach | Parent"]
        State["StudyState (ChangeNotifier) + AnalyticsEngine + StudyValidators"]
        Local["StorageService (SharedPreferences / LocalStorage)"]
        Guard["FocusGuardPlatform Conditional Export (Web JS Interop vs Native Channel)"]
    end

    subgraph AndroidAPK["Android Kotlin Runtime (studysprint.apk v1.0.6+7)"]
        Channel["MainActivity (MethodChannel: studysprint/app_blocker)"]
        Access["FocusAccessibilityService (Package + Shorts/Reels Node Blocker)"]
        Shield["FocusShieldService (Foreground UsageEvents Fallback)"]
        Audio["FocusAudioEngine (AudioTrack PCM Synthesizer)"]
        Pay["RazorpayCheckoutActivity (In-App WebView + UPI Handler)"]
    end

    subgraph ChromeExt["Desktop Browser Extension (Manifest V3)"]
        BG["background.js Service Worker (Tabs + Storage + Alarms)"]
        ExtUI["popup.html / blocked.html (CSP-Compliant Shield UI)"]
    end

    subgraph EdgeCloud["Cloudflare Workers Deployment (cf CLI + Vite Plugin)"]
        Assets["Workers Static Assets (Flutter Web + /downloads/studysprint.apk)"]
        Worker["Edge REST & SSR Worker (cloudflare/src/index.ts)"]
        KV["Cloudflare Workers KV (STUDY_KV Namespace)"]
    end

    subgraph NodeBackend["Self-Hosted Backend (Node.js + Express 5)"]
        Express["Express 5 REST + SSR Server (server/app.mjs)"]
        Store["WorkspaceStore (MongoDB Driver / Atomic JSON Queue)"]
    end

    Shell --> Tabs --> State
    State --> Local
    State <--> Guard
    Guard <--> Channel
    Channel --> Access & Shield & Audio & Pay
    State -. "REST Sync (X-Workspace-Id)" .-> Worker
    State -. "REST Sync (X-Workspace-Id)" .-> Express
    BG -. "Poll /api/focus-status" .-> Worker
    BG -. "Poll /api/focus-status" .-> Express
    BG --> ExtUI
    Worker --> KV
    Worker --> Assets
    Express --> Store
```

### 2. Focus Shield, Ambient Audio, AI Quiz &amp; WhatsApp Share Sequence

```mermaid
sequenceDiagram
    actor Student
    participant UI as Flutter Focus/Groups/Plan UI
    participant Bridge as FocusGuardPlatform / MethodChannel
    participant Native as Android Accessibility & AudioTrack
    participant API as Workers KV / Express + Groq API
    participant Ext as Chrome MV3 Extension

    Student->>UI: Enable Focus Lock + Start 25m Sprint + Select Soundscape
    UI->>Bridge: startAmbientSoundscape() + startFocusShield(packages, blockShorts)
    Bridge->>Native: AudioTrack PCM stream + AccessibilityService rules active
    UI->>API: POST /api/focus-status (X-Workspace-Id)
    Ext->>API: GET /api/focus-status (on tab navigation)
    Ext-->>Student: Redirects instagram.com / youtube.com/shorts -> blocked.html
    Student->>UI: Finish Sprint -> Launch Topic Quiz
    UI->>API: POST /api/quiz/generate (Groq LLaMA-3.3-70B -> local fallback)
    API-->>UI: Class/Board-calibrated MCQs (JSON)
    Student->>UI: Share Squad Invite
    UI->>Bridge: shareWithWhatsAppOrSystem(url, message)
    Bridge-->>Student: Launches wa.me / Android Intent.createChooser
```

### 3. Date Validation, Smart Alerts &amp; Spaced Repetition Logic

```mermaid
flowchart LR
    Log["Study Session Input"] --> Val{"StudyValidators\nValid Date, <=Today,\n1..1440m, Conf 1..5?"}
    Val -- No --> Reject["Reject Inline / HTTP 400"]
    Val -- Yes --> Engine["AnalyticsEngine.compute\n[today - 6d, today]"]
    Engine --> Neglect{"Any subject\ndaysSince >= 3?"}
    Neglect -- Yes --> AlertN["Raise 3-Day Neglect Alert"]
    Engine --> Short{"weeklyMinutes < goalMinutes?"}
    Short -- Yes --> AlertS["Raise Weekly Shortfall Alert"]
    Engine --> SRS{"Last Confidence (1..5)"}
    SRS -- "1-2" --> R1["Due +1 Day (Urgent)"]
    SRS -- "3" --> R3["Due +3 Days"]
    SRS -- "4" --> R5["Due +5 Days"]
    SRS -- "5" --> R7["Due +7 Days"]
```

---

## Core Codebase Modules &amp; Function Architecture

| Layer | Key Files | Key Classes, Services &amp; Responsibilities |
| :--- | :--- | :--- |
| **Core &amp; Domain** | [`core/`](studysprint/lib/core), [`models/study_models.dart`](studysprint/lib/models/study_models.dart) | `AppTheme` (`#050505` / `#171817` / `#83D65C` / `#FCFFFA`), `StudyDateUtils` (`parseStrictDate`, `daysBetween`, `last7DaysWindow`), `StudyValidators`, immutable `WorkspaceData`, `StudySession`, `SyllabusTopic`, `ExamTarget`, `TimetableBlock`, `QuizQuestion`, `StudyGroup`, `ParentPortalState` |
| **State &amp; Analytics** | [`state/study_state.dart`](studysprint/lib/state/study_state.dart), [`services/analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart) | `StudyState` (`ChangeNotifier`), `AnalyticsEngine` (`compute`, `computeAlerts`, `computeRevisionQueue`, `computeLocalCoach`, `computeBadges`), `CurriculumQuizBank`, `SampleData`, `StorageService`, `ApiSyncService` |
| **UI &amp; Visuals** | [`screens/`](studysprint/lib/screens), [`widgets/`](studysprint/lib/widgets) | `AuthScreen`, `HomeShell` (responsive `NavigationRail` + mobile `NavigationBar`), 7 domain tabs (`OverviewTab`, `FocusTab`, `HistoryTab`, `PlanTab`, `GroupsTab`, `CoachTab`, `ParentTab`), `GlassCard`, `GoalRadialRing`, `ConfidenceDotBar`, `UsageMeterBar`, `SubjectHoursChart`, `ConfidenceLineChart`, `PomodoroRingPainter`, `StudySprintLogo`, `UserAvatar` |
| **Cross-Platform Bridge** | [`services/focus_guard.dart`](studysprint/lib/services/focus_guard.dart), [`focus_guard_web.dart`](studysprint/lib/services/focus_guard_web.dart), [`focus_guard_native.dart`](studysprint/lib/services/focus_guard_native.dart) | Conditional JS-interop / MethodChannel facade for `Page Visibility`, `Fullscreen`, procedural Web Audio soundscapes, HTML `<canvas>` avatar cropper, WhatsApp/Web Share, Razorpay JS interop |
| **Android Kotlin Native** | [`studysprint/android/.../studysprint/`](studysprint/android/app/src/main/kotlin/com/example/studysprint) | `MainActivity.kt` (`studysprint/app_blocker` channel), `FocusAccessibilityService.kt` (package + Shorts/Reels overlay blocker), `FocusShieldService.kt` (`ForegroundService` + `UsageStatsManager`), `FocusAudioEngine.kt` (`AudioTrack` PCM), `RazorpayCheckoutActivity.kt` (Android `WebView` + UPI intent routing) |
| **Chrome Extension MV3** | [`studysprint/extension/`](studysprint/extension) | `manifest.json`, `background.js` (tab interceptor + `/api/focus-status` sync), `popup.html` / `popup.js`, `blocked.html` / `blocked.js` |
| **Cloudflare Edge** | [`studysprint/cloudflare/`](studysprint/cloudflare) | [`src/index.ts`](studysprint/cloudflare/src/index.ts), [`cloudflare.config.ts`](studysprint/cloudflare/cloudflare.config.ts), [`vite.config.ts`](studysprint/cloudflare/vite.config.ts), Workers KV namespace `STUDY_KV`, static SPA + APK serving |
| **Node / Express Server** | [`studysprint/server/`](studysprint/server) | [`app.mjs`](studysprint/server/app.mjs), [`index.mjs`](studysprint/server/index.mjs), [`storage.mjs`](studysprint/server/storage.mjs) (`WorkspaceStore` supporting MongoDB collections and atomic `.tmp` + `rename` JSON persistence) |

---

## REST API &amp; Storage Data Contracts

### API Endpoints (Implemented Paritatively Across Workers &amp; Express 5)

| Method | Route | Auth / Workspace Scope | Purpose &amp; Behavior |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/health` | Public | Returns service readiness, storage backend, and AI/Razorpay availability flags |
| `POST` | `/api/auth/signup` | Public / `X-Workspace-Id` | Registers user with salted PBKDF2 (`Worker`) / `scryptSync` (`Express`) password hash + Class/Board metadata |
| `POST` | `/api/auth/login` | Public | Constant-time credential verification returning linked `workspaceId` &amp; profile |
| `GET` | `/auth`, `/login`, `/signup`, `/download` | Public | Server-rendered dark-mode authentication portals &amp; native Android APK download page |
| `GET` / `PUT` | `/api/workspace` | `X-Workspace-Id` | Hydrates or persists serialized `WorkspaceData` snapshot |
| `POST` | `/api/sessions` | `X-Workspace-Id` | Enforces `validateSessionInput` (`400` on invalid calendar/bounds) and prepends study session |
| `GET` / `POST` | `/api/focus-status` | `X-Workspace-Id` | Syncs active Focus Lock state, blocked domains/packages, and Shorts/Reels flag for APK &amp; Chrome MV3 extension |
| `POST` | `/api/coach/ask` | `X-Workspace-Id` | Invokes Groq `llama-3.3-70b-versatile` study coach with deterministic local rule fallback |
| `POST` | `/api/quiz/generate` | `X-Workspace-Id` | Generates 3–6 Class/Board-specific MCQs in JSON mode with `CurriculumQuizBank` fallback |
| `GET` / `POST` | `/api/groups`, `/api/groups/:code`, `/:code/join`, `/:code/message` | `X-Workspace-Id` | Group creation, invite-code lookup, squad check-ins, and ranked Leaderboard state |
| `POST` | `/api/pledge/create-order`, `/api/pledge/verify` | `X-Workspace-Id` | Creates Razorpay Test orders (`INR 10–5000`) &amp; verifies HMAC-SHA256 payment signatures |
| `POST` / `GET` | `/api/share`, `/share/:shareId` | `X-Workspace-Id` (create) | Generates &amp; renders anonymous read-only student progress reports |

**Cloudflare Workers KV Key Topology (`STUDY_KV`)**: `ws:<workspaceId>` &bull; `user:<lowercaseEmail>` &bull; `focus:<workspaceId>` &bull; `share:<shareId>` &bull; `group:<CODE>`.

---

## Security, Cryptographic Auth &amp; WCAG 2.1 AA Accessibility

* **Zero Secrets in Source Control**: `GROQ_API_KEY`, `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, and `MONGODB_URI` remain strictly in gitignored `.env` files or Cloudflare runtime secrets; `.wrangler/`, `.cloudflare/`, `node_modules/`, `build/`, and `web/downloads/` stay untracked.
* **Cryptographic Integrity**: `PBKDF2-SHA256` (`100,000` iterations) via Web Crypto on Edge Workers, `crypto.scryptSync` + `crypto.timingSafeEqual` on Express 5, and constant-time HMAC-SHA256 verification on Razorpay payment callbacks.
* **WCAG 2.1 AA Verified**: `#050505` / `#171817` canvas paired with `#83D65C` lime (`> 9.6:1` contrast), `#FCFFFA` body ink (`> 14:1`), `#0D0D0D` ink on `#83D65C` primary controls (`10.8:1`), `>= 48dp` interactive tap targets, full `Semantics` announcements, and verified zero overflow at **`375x812`** mobile and **`2.0x` font scaling**.

---

## ATS Technical Skills &amp; Engineering Competency Matrix

| Engineering Domain | Verified Technologies, APIs &amp; Architectural Patterns |
| :--- | :--- |
| **Cross-Platform Client** | Flutter `3.29+`, Dart `3.7+`, Material 3, Custom 2D `CustomPainter` Charts &amp; Rings, `ChangeNotifier` State Management, Responsive `NavigationRail` / `NavigationBar`, Progressive Web App (PWA), Conditional Platform Imports |
| **Android Systems Engineering** | Kotlin, Android SDK, `AccessibilityService` (`TYPE_ACCESSIBILITY_OVERLAY`), `ForegroundService`, `UsageStatsManager` (`UsageEvents`), `AudioTrack` Real-Time PCM Synthesis, `WebView` + `@JavascriptInterface`, `BitmapFactory` Image Compression, Flutter `MethodChannel` |
| **Browser Extension Engineering** | Chrome Extension **Manifest V3 (MV3)**, Background Service Workers, `chrome.tabs` / `chrome.storage` / `chrome.alarms`, Content Security Policy (CSP) Compliance |
| **Serverless Edge &amp; Backend** | Cloudflare Workers, Cloudflare Workers KV, `cf` CLI, `@cloudflare/vite-plugin`, TypeScript, Node.js, Express 5, MongoDB Driver, Atomic File I/O Persistence, RESTful API Design, Server-Side Rendering (SSR) |
| **AI, Payments &amp; Auth Security** | Groq Inference API (`llama-3.3-70b-versatile`), Structured JSON Prompting, Razorpay Orders API &amp; Checkout (`checkout.js`), HMAC-SHA256 Signature Verification, PBKDF2-SHA256 &amp; `scryptSync` Password Hashing |
| **Testing, CI &amp; Accessibility** | `flutter analyze`, `flutter_test` (Unit, Widget, Responsive &amp; WCAG `AccessibilityGuideline`), `vitest` (`@cloudflare/vitest-plugin` `workerd`), Node.js Built-in `node:test`, WCAG 2.1 AA Compliance |

---

## Clean Repository Structure &amp; Local Development

```text
.
├── .gitignore
├── LICENSE
├── README.md
└── studysprint/
    ├── analysis_options.yaml
    ├── pubspec.yaml
    ├── pubspec.lock
    ├── README.md
    ├── assets/images/logo.jpg               # Brand icon asset
    ├── android/                             # Native Kotlin APK source (Accessibility, Shield, Audio, Razorpay)
    ├── cloudflare/                          # Cloudflare Workers + KV + Vite + Vitest suite
    ├── extension/                           # Chrome Extension (Manifest V3) website & Shorts/Reels blocker
    ├── lib/                                 # Clean Dart client architecture (core, models, screens, services, state, widgets)
    ├── server/                              # Express 5 + MongoDB / JSON server & node:test suite
    ├── test/widget_test.dart                # Unit, responsive layout, & WCAG 2.1 AA test suite
    └── web/                                 # PWA shell, icons & packaged Android APK download route
```

### Quick Start Commands

```bash
# 1. Flutter Static Analysis, Test Suite, Web & Android APK Builds
cd studysprint
flutter pub get
flutter analyze
flutter test
flutter build web --release
flutter build apk --release

# 2. Express 5 + MongoDB / Atomic JSON Server
cd studysprint/server
npm install && npm test
npm start

# 3. Cloudflare Workers Typecheck, workerd Tests & cf Deploy
cd studysprint/cloudflare
npm install
npm run typecheck && npm test
npm run deploy
```

---

## Verified Quality Gates &amp; Live Deployment Evidence

| Verification Gate | Exact Command | Latest Observed Result |
| :--- | :--- | :--- |
| **Flutter Static Analysis** | `cd studysprint && flutter analyze` | **0 issues** (`No issues found!`) |
| **Flutter Unit, Widget &amp; WCAG AA Suite** | `cd studysprint && flutter test --no-pub` | **9/9 passed** (dates, F1–F6 alerts, SRS, quiz/leaderboard, `375x812` mobile overflow, `2.0x` text scale WCAG tap-target/labeled-target/contrast checks, auth flow) |
| **Express 5 API Integration Tests** | `cd studysprint/server && npm test` | **2/2 passed** (`node --test test/api.test.mjs`) |
| **Cloudflare Worker Typecheck &amp; `workerd` Suite** | `cd studysprint/cloudflare && npm run typecheck && npm test` | **0 TypeScript errors** across 5 files; **1/1 passed** (`vp test`) |
| **Packaged Release APK &amp; Live Edge URL** | `studysprint.apk` / `https://studysprint.developermeetratwani.workers.dev` | `v1.0.6+7` (`24,125,769` bytes / `23.0 MB`) served at `/download` alongside live Flutter Web PWA, `/auth`, Groq AI, KV sync &amp; Razorpay Test Mode |
