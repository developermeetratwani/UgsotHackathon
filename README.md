<div align="center">
  <img src="docs/branding/studysprint-hero-banner.jpg" alt="StudySprint Hero Banner" width="100%" style="border-radius: 18px;" />
  <br /><br />
  <img src="docs/branding/studysprint-wordmark.svg" alt="StudySprint Wordmark" width="560" />
  <br /><br />
  <p>
    <strong>Cross-Platform Offline-First Academic Execution OS, AI Curriculum Coach, Native Android App-Blocker APK &amp; Chrome MV3 Extension</strong>
  </p>
  <p>
    <a href="https://studysprint.developermeetratwani.workers.dev"><strong>Live Web App</strong></a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/download"><strong>Download Android APK (v1.0.6+7)</strong></a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/auth"><strong>Auth Portal (/auth)</strong></a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/api/health"><strong>API Health (/api/health)</strong></a>
  </p>
  <p>
    <img src="https://img.shields.io/badge/Release-v1.0.6%2B7-83D65C?style=flat-square&labelColor=081106" alt="Release v1.0.6+7" />
    <img src="https://img.shields.io/badge/Flutter-3.29%2B%20%7C%20Dart%203.7.2-02569B?logo=flutter&logoColor=white" alt="Flutter & Dart" />
    <img src="https://img.shields.io/badge/Android%20APK-Kotlin%20Accessibility%20(23.0%20MB)-3DDC84?logo=android&logoColor=black" alt="Android Kotlin APK" />
    <img src="https://img.shields.io/badge/Chrome%20Extension-Manifest%20V3-4285F4?logo=googlechrome&logoColor=white" alt="Chrome Manifest V3" />
    <img src="https://img.shields.io/badge/Edge-Cloudflare%20Workers%20%2B%20KV-F38020?logo=cloudflare&logoColor=white" alt="Cloudflare Workers + KV" />
    <img src="https://img.shields.io/badge/Server-Node.js%20Express%205-339933?logo=nodedotjs&logoColor=white" alt="Node.js Express 5" />
    <img src="https://img.shields.io/badge/Database-MongoDB%20%7C%20KV%20%7C%20Atomic%20JSON-47A248?logo=mongodb&logoColor=white" alt="MongoDB" />
    <img src="https://img.shields.io/badge/AI-Groq%20LLaMA--3.3--70B-83D65C" alt="Groq AI" />
    <img src="https://img.shields.io/badge/Payments-Razorpay%20HMAC--SHA256-0C2451" alt="Razorpay Test Mode" />
    <img src="https://img.shields.io/badge/A11y-WCAG%202.1%20AA-166534" alt="WCAG 2.1 AA" />
  </p>
</div>

---

## Table of Contents

1. [Executive Overview &amp; Capability Comparison](#1-executive-overview--capability-comparison)
2. [Brand Identity &amp; Live Production Screenshots](#2-brand-identity--live-production-screenshots)
3. [System Architecture &amp; Technical Diagrams](#3-system-architecture--technical-diagrams)
4. [Complete Technical Specification of All 28 MVPs (`MVP-01`–`MVP-28`)](#4-complete-technical-specification-of-all-28-mvps-mvp-01mvp-28)
   - [Track A — Core Planner, Validation &amp; Analytics (`MVP-01`–`MVP-06`)](#track-a--core-planner-validation--analytics-mvp-01mvp-06)
   - [Track B — Custom 2D Charts, Graphs &amp; Gauges (`MVP-07`–`MVP-10`)](#track-b--custom-2d-charts-graphs--gauges-mvp-07mvp-10)
   - [Track C — Focus Timer, DSP Soundscapes &amp; Dual Blocker Suite (`MVP-11`–`MVP-18`)](#track-c--focus-timer-dsp-soundscapes--dual-blocker-suite-mvp-11mvp-18)
   - [Track D — Syllabus, Spaced Repetition, Exams, Timetable &amp; Badges (`MVP-19`–`MVP-23`)](#track-d--syllabus-spaced-repetition-exams-timetable--badges-mvp-19mvp-23)
   - [Track E — AI Coach, Quizzes, Social Squads, Auth, Parent Portal &amp; Checkout (`MVP-24`–`MVP-28`)](#track-e--ai-coach-quizzes-social-squads-auth-parent-portal--checkout-mvp-24mvp-28)
5. [Multi-Tier Database &amp; Persistence Architecture (MongoDB, Atomic JSON, Workers KV, LocalStorage)](#5-multi-tier-database--persistence-architecture)
6. [REST API, SSR Routes &amp; Sample JSON Payloads](#6-rest-api-ssr-routes--sample-json-payloads)
7. [Android Permissions, Manifest &amp; Chrome MV3 Extension Setup](#7-android-permissions-manifest--chrome-mv3-extension-setup)
8. [Security, Cryptographic Primitives &amp; WCAG 2.1 AA Compliance](#8-security-cryptographic-primitives--wcag-21-aa-compliance)
9. [ATS Technical Competency Matrix &amp; Codebase Map](#9-ats-technical-competency-matrix--codebase-map)
10. [Local Setup, Build, Deploy &amp; Verified Test Results](#10-local-setup-build-deploy--verified-test-results)
11. [Architecture Decisions, Failure-Mode Edge Cases, Test Traceability &amp; Roadmap](#11-architecture-decisions-failure-mode-edge-cases-test-traceability--roadmap)

---

## 1. Executive Overview &amp; Capability Comparison

**StudySprint** addresses three root causes of student inconsistency: **(1)** unvalidated, untracked study hours that obscure real weekly output; **(2)** neglected or low-confidence subjects slipping unnoticed until exam week; and **(3)** phone apps (`Instagram`, `YouTube Shorts`, `Snapchat`, mobile games) and browser tabs breaking deep-work sprints.

Instead of building a static browser checklist, StudySprint delivers **four synchronized runtimes** sharing one deterministic domain specification:
1. **Flutter 3.29+ Web PWA** (`#050505` / `#171817` / `#83D65C` / `#FCFFFA`, installable via `manifest.json` + `beforeinstallprompt`).
2. **Native Android Release APK (`v1.0.6+7`, `23.0 MB`)** distributed directly at [`/download`](https://studysprint.developermeetratwani.workers.dev/download), using Kotlin `AccessibilityService`, `UsageStatsManager`, `AudioTrack` PCM DSP synthesis, and an embedded Razorpay `WebView`.
3. **Desktop Chrome Extension (Manifest V3)** in [`studysprint/extension/`](studysprint/extension), synchronizing active Focus Lock rules to intercept distracting domains, YouTube Shorts, and Instagram Reels.
4. **Dual Parity Backends**: Global **Cloudflare Workers + Workers KV (`STUDY_KV`)** and self-hosted **Node.js Express 5 + MongoDB (`studysprint` DB)** with atomic JSON fallback.

| Capability | Generic Study Timer | Static To-Do App | Standalone Blocker | **StudySprint** |
| :--- | :---: | :---: | :---: | :---: |
| Strict calendar validation (`2026-02-30` / future rejected) | No | No | No | **Yes (Client + HTTP 400)** |
| Rolling 7-day charts + confidence trend line graph | No | No | No | **Yes (7 Custom Widgets)** |
| 3-day subject neglect &amp; weakest-subject auto-alerts | No | No | No | **Yes (Auto-clearing)** |
| Spaced repetition (`+1d / +3d / +5d / +7d`) &amp; exam pacing | No | Partial | No | **Yes** |
| Native Android APK `AccessibilityService` app blocker | No | No | Paid | **Yes (`studysprint.apk`)** |
| Granular YouTube Shorts / IG Reels ViewID blocker | No | No | Rare | **Yes (Lectures stay open)** |
| Desktop Chrome Extension (Manifest V3) web blocker | No | No | Paid | **Yes (`extension/`)** |
| Zero-asset offline DSP soundscapes (Web + Android PCM) | Rare | No | No | **Yes (5 Live Tracks)** |
| AI Coach + Class/Board MCQs (Groq + offline fallback) | No | No | No | **Yes (`llama-3.3-70b`)** |
| Study Groups Top-3 podium, chat &amp; WhatsApp sharing | No | No | No | **Yes** |
| Parent Portal, Reward Gate &amp; HMAC Razorpay Checkout | No | No | No | **Yes (Web + WebView)** |
| Dual Persistence (**MongoDB** + **Workers KV** + Offline) | No | No | No | **Yes (4 Tiers)** |

---

## 2. Brand Identity &amp; Live Production Screenshots

### Visual Brand System

<div align="center">
  <table>
    <tr>
      <td align="center" width="25%">
        <img src="studysprint/assets/images/logo.jpg" width="88" height="88" alt="StudySprint App Icon" style="border-radius: 18px;" /><br />
        <strong>App Icon</strong><br />
        <sub>Web PWA &amp; Android APK</sub>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/focus-shield-emblem.jpg" width="88" height="88" alt="Focus Shield Emblem" style="border-radius: 18px;" /><br />
        <strong>Focus Shield</strong><br />
        <sub>Accessibility &amp; UsageStats</sub>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/ai-coach-emblem.jpg" width="88" height="88" alt="AI Coach Emblem" style="border-radius: 18px;" /><br />
        <strong>AI Coach &amp; DSP</strong><br />
        <sub>Groq Tutor &amp; Audio Engine</sub>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/chrome-extension-badge.svg" width="88" height="88" alt="Chrome MV3 Extension Emblem" /><br />
        <strong>Chrome MV3</strong><br />
        <sub>Web-Presence Blocker</sub>
      </td>
    </tr>
  </table>
</div>

### Real Deployed Application Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center" width="28%">
        <img src="docs/screenshots/mobile-overview.png" height="360" alt="StudySprint Mobile Overview 375x812" /><br />
        <strong>Mobile Overview (375&times;812)</strong><br />
        <sub>Hero GlassCard, GoalRadialRing, 4 KPIs, unclipped AppBar &amp; Bottom Bar</sub>
      </td>
      <td align="center" width="44%">
        <img src="docs/screenshots/desktop-groups-podium.png" width="100%" alt="StudySprint Desktop Study Groups Podium" /><br />
        <strong>Desktop Groups &amp; Live Podium (1280&times;800)</strong><br />
        <sub>NavigationRail, Top-3 Trophy Podium, WhatsApp Share &amp; Live Rank</sub>
      </td>
      <td align="center" width="28%">
        <img src="docs/screenshots/apk-download-portal.png" height="360" alt="StudySprint Android APK Download Portal" /><br />
        <strong>APK Download Portal (/download)</strong><br />
        <sub>Direct <code>studysprint.apk</code> delivery + Accessibility setup steps</sub>
      </td>
    </tr>
  </table>
</div>

---

## 3. System Architecture &amp; Technical Diagrams

### 3.1 Four-Layer Full-Stack Architecture Diagram (Vector SVG)

<div align="center">
  <img src="docs/branding/system-architecture-diagram.svg" alt="StudySprint 4-Layer Multi-Surface System Architecture Diagram" width="100%" />
</div>

### 3.2 Deterministic Analytics, Graphs &amp; Dual Blocker Pipeline (Vector SVG)

<div align="center">
  <img src="docs/branding/distraction-blocker-and-analytics-flow.svg" alt="StudySprint Analytics Pipeline, Custom Graphs & Dual Blocker Flow" width="100%" />
</div>

### 3.3 End-to-End Runtime Sequence Diagram (Mermaid)

```mermaid
sequenceDiagram
    actor Student
    actor Parent
    participant UI as Flutter Client (Web PWA / APK)
    participant Bridge as FocusGuardPlatform / MethodChannel
    participant Android as Kotlin Accessibility & AudioTrack
    participant API as Workers KV / Express 5 + MongoDB
    participant Ext as Chrome MV3 Extension
    participant AI as Groq LLaMA-3.3-70B / QuizBank
    participant Pay as Razorpay Test Mode

    Student->>UI: Start 25m Sprint + Focus Lock + "Lofi Chords"
    UI->>Bridge: startAmbientSoundscape() + setFocusShield(packages, blockShorts=true)
    Bridge->>Android: AudioTrack 22.05kHz PCM + AccessibilityService rules saved
    UI->>API: POST /api/focus-status (X-Workspace-Id)
    Ext->>API: GET /api/focus-status (on tab update)
    Ext-->>Student: Redirects instagram.com & youtube.com/shorts -> blocked.html
    Student->>UI: Checks off Syllabus Chapter -> opens TopicQuizDialog
    UI->>AI: POST /api/quiz/generate (Class & Board JSON prompt)
    AI-->>UI: 3-6 MCQs -> scored -> updates QuizAvg & Group Leaderboard
    Student->>UI: Clicks WhatsApp Invite on GroupsTab
    UI->>Bridge: shareText(preferWhatsApp=true) -> wa.me / com.whatsapp
    Parent->>UI: Opens Parent Portal -> Pay INR 199 (Test Mode)
    UI->>API: POST /api/pledge/create-order -> Pay -> POST /api/pledge/verify
    API-->>Parent: Constant-time HMAC-SHA256 verified -> Parent Pass Active
```

### 3.4 Domain Entity-Relationship Diagram (Mermaid)

```mermaid
erDiagram
    WORKSPACE_DATA ||--|| STUDENT_PROFILE : owns
    WORKSPACE_DATA ||--|{ STUDY_SESSION : records
    WORKSPACE_DATA ||--|{ SYLLABUS_TOPIC : tracks
    WORKSPACE_DATA ||--|{ EXAM_TARGET : monitors
    WORKSPACE_DATA ||--|{ TIMETABLE_BLOCK : schedules
    WORKSPACE_DATA ||--|{ TOPIC_QUIZ_ATTEMPT : scores
    WORKSPACE_DATA ||--|{ BLOCKED_APP_RULE : enforces
    WORKSPACE_DATA ||--|| FOCUS_PLEDGE : stakes
    WORKSPACE_DATA ||--|| PARENT_PORTAL_CONFIG : configures
    STUDY_GROUP ||--|{ GROUP_MEMBER : ranks
    STUDY_GROUP ||--|{ GROUP_MESSAGE : logs

    STUDY_SESSION {
        string id
        string date
        string subject
        string topic
        int minutes
        int confidence
        string tag
        int focusIntegrity
        int distractionCount
        int createdAt
    }
    GROUP_MEMBER {
        string id
        string name
        string studentClass
        string boardOrExam
        int weeklyMinutes
        int quizAvgPercent
        int streakDays
        bool isFocusingNow
    }
    BLOCKED_APP_RULE {
        string id
        string appName
        string identifier
        string category
        bool blockedDuringFocus
        int dailyLimitMinutes
        int usedMinutesToday
    }
```

### 3.5 Validation, Alerting &amp; Spaced Repetition Decision Flow (Mermaid)

```mermaid
flowchart LR
    Log["Study Session Payload"] --> Check{"Date valid?\nDate <= Today?\nSubject 2..50 chars?\nMinutes 1..1440?\nConfidence 1..5?"}
    Check -- Invalid --> Reject["Inline Error / HTTP 400"]
    Check -- Valid --> Window["Rolling [today - 6d, today]\nUTC day delta"]
    Window --> Neg{"daysSince >= 3?"}
    Neg -- Yes --> NAlert["Revision Reminder\n(>=5d critical, 3-4d warning)"]
    Window --> Gap{"last7DaysHours < goalHours?"}
    Gap -- Yes --> GAlert["Weekly Target Gap Alert"]
    Window --> Ex{"Exam in 0..7 days?"}
    Ex -- Yes --> EAlert["Exam Proximity Alert (Xm/day)"]
    Window --> SRS{"Latest Confidence"}
    SRS -- "1 or 2" --> S1["+1 Day (Urgent)"]
    SRS -- "3" --> S3["+3 Days"]
    SRS -- "4" --> S5["+5 Days"]
    SRS -- "5" --> S7["+7 Days"]
```

---

## 4. Complete Technical Specification of All 28 MVPs (`MVP-01`–`MVP-28`)

Every feature implemented in this repository—major subsystems and smallest UX micro-features alike—is specified once below with its **Problem**, **Workflow &amp; Exact Logic / Formulas**, **Edge Cases**, and **Source Files**.

### Track A — Core Planner, Validation &amp; Analytics (`MVP-01`–`MVP-06`)

#### `MVP-01` — Study Session Logger with Strict Calendar &amp; Bounds Validation (`F1`)
* **Problem**: Invalid dates, blank subjects, or extreme durations silently corrupt weekly charts and alerts.
* **Workflow &amp; Logic**: Launching `+ Log Session` opens `SessionEditorSheet` (`Date` with Material `showDatePicker`, `Subject` quick-chips + custom entry, optional `Topic`, `Minutes`, `Confidence 1–5` labeled `Very Low / Low / Medium / Good / High`, and `Concept Tag` in `{None, Needs Practice, Formula Weak, Solved Mock}`). Both `StudyValidators` (Dart) and `validateSessionInput` (Workers &amp; Express 5) enforce identical rules.
* **Validation Truth Table**:
  * `2026-02-30`, `2026-02-29` (non-leap year), `2026-04-31` -> **Rejected** (`parseStrictDate` checks `DateTime` rollover parity)
  * `2024-02-29` (leap year) -> **Accepted**
  * Any date `&gt; today` -> **Rejected** (backend computes `localTodayIso` at `UTC+14:00` so IST/APAC "today" logs never false-reject)
  * Subject `""`, `"   "`, `&lt; 2` chars, or `&gt; 50` chars -> **Rejected**
  * Minutes `0`, `-10`, `45.5`, or `&gt; 1440` -> **Rejected** (`HTTP 400` on server)
* **Files**: [`session_editor_sheet.dart`](studysprint/lib/widgets/session_editor_sheet.dart), [`validators.dart`](studysprint/lib/core/validators.dart), [`date_utils.dart`](studysprint/lib/core/date_utils.dart).

#### `MVP-02` — Editable Weekly Study Goal &amp; Pacing Target (`F2`)
* **Problem**: Static hour goals fail students shifting between light weeks and exam weeks.
* **Workflow &amp; Logic**: Clicking the `Weekly Goal` KPI tile or `Edit Goal` opens a modal with 1-tap `6h`, `10h`, `14h`, and `20h` presets plus custom decimal input validated to `(0, 168]` (rejects `NaN`, `Infinity`, `&lt;= 0`, `&gt; 168`). Updating immediately recalculates `remainingHours`, `progressRatio`, `GoalRadialRing`, shortfall alerts, and Coach daily-minute advice.
* **Files**: [`overview_tab.dart`](studysprint/lib/screens/overview_tab.dart), [`study_state.dart`](studysprint/lib/state/study_state.dart).

#### `MVP-03` — DST-Immune Rolling 7-Day Window Engine (`F3`)
* **Problem**: Calendar-week resets hide Friday study sessions on Monday morning, and DST shifts break naive `Duration.inDays` math.
* **Workflow &amp; Logic**: Computes "This Week" strictly over `[today - 6 days, today]` using `DateTime.utc(y, m, d)` deltas (`0 <= daysBetween(entryDate, todayIso) <= 6`). Drives `last7DaysMinutes`, `last7DaysHours`, `dailyLast7Days`, and subject shares.
* **Files**: [`date_utils.dart`](studysprint/lib/core/date_utils.dart), [`analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart).

#### `MVP-04` — Deterministic Weakest Subject Detector &amp; Quick-Quiz Action (`F4`)
* **Problem**: Students gravitate toward strong subjects while weak subjects decay unseen.
* **Workflow &amp; Logic**: Ranks every studied subject by ascending `avgConfidence` &rarr; ascending `latestConfidence` &rarr; ascending `totalMinutes` &rarr; alphabetical tie-breaker. Colors the `Weakest Subject` KPI tile crimson (`#FF7B7B`) when `avgConfidence < 3.0`, emits a `Weakest Subject Alert`, and renders a 1-tap **`Quiz <Subject>`** button inside the Overview Hero `GlassCard`.
* **Files**: [`analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart), [`overview_tab.dart`](studysprint/lib/screens/overview_tab.dart).

#### `MVP-05` — Multi-Channel Smart Alerts with Instant Auto-Resolution (`F5`)
* **Problem**: Passive logs do not prompt timely course correction.
* **Workflow &amp; Logic**: `AnalyticsEngine.computeAlerts` emits prioritized alerts with left accent stripes: **(a) Neglect Alerts** (`daysSinceStudied >= 3` warning, `&gt;= 5` critical; caps at top 2 neglected subjects; flips to green `Balanced Routine` when all subjects are current), **(b) Weekly Target Gap** (`remainingHours > 0.05` vs `Weekly Goal Reached`), and **(c) Upcoming Exam Proximity** (`0..7` days left; critical at `&lt;= 3` days). Each subject alert exposes a 1-tap **`Revise`** button that configures and starts `FocusTab` for that subject; logging a qualifying session clears neglect immediately.
* **Files**: [`analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart), [`overview_tab.dart`](studysprint/lib/screens/overview_tab.dart).

#### `MVP-06` — Searchable History, `Weak Concepts` Filter, Edit, Undo Delete &amp; CSV Export (`F6`)
* **Problem**: Reviewing targeted weaknesses before exams and recovering from accidental deletes must be frictionless.
* **Workflow &amp; Logic**: Sorts sessions newest-first (`date` desc, `createdAt` desc) with relative labels (`Today`, `Yesterday`, `D Mon YYYY`). Combines 5 filters: keyword search (`subject + topic + tag`), `Subject` dropdown, `Concept / Tag` dropdown—featuring a smart **`Weak Concepts`** filter returning items where `confidence <= 2` OR tag is `Needs Practice` / `Formula Weak`—`From/To Date` inputs, and `All / Last 7 Days / Last 30 Days` presets plus `Clear Filters`. Per-row controls include `Quiz`, modal `Edit`, `Delete` with Material **`Undo` Snackbar** (`restoreSession()`), `ConfidenceDotBar`, `Focus Integrity %`, and **`Export CSV`** (`studysprint_sessions.csv` Blob download on Web; clipboard copy natively).
* **Files**: [`history_tab.dart`](studysprint/lib/screens/history_tab.dart), [`study_state.dart`](studysprint/lib/state/study_state.dart).

---

### Track B — Custom 2D Charts, Graphs &amp; Gauges (`MVP-07`–`MVP-10`)

All visualizations use lightweight Flutter `CustomPainter` / Material widgets inside `RepaintBoundary` layers—zero bloated third-party charting dependencies.

#### `MVP-07` — Animated Radial Gauge (`GoalRadialRing`)
* **Logic**: `TweenAnimationBuilder<double>` (`480ms`, `Curves.easeOutCubic`) animates `_RadialGaugePainter` arc sweeps from `0%` to `progressRatio`. Reused across the Overview Hero card, `PlanTab` syllabus header, and `ParentTab` status card.
* **File**: [`premium_ui.dart`](studysprint/lib/widgets/premium_ui.dart).

#### `MVP-08` — Last 7 Days Daily Column Bar Graph (`DailyStudyChart`)
* **Logic**: Displays 7 rounded vertical bars (`M T W T F S S` ending on `Today`), dynamically normalized against `max(60, peakMinutes)` with `280ms` `AnimatedContainer` heights, `FittedBox` minute tags, lime highlight on `Today`, and font-scale-aware height (`MediaQuery.textScalerOf(context).scale(46) + 92`) preventing overflow at `2.0x` text scale.
* **File**: [`charts.dart`](studysprint/lib/widgets/charts.dart).

#### `MVP-09` — Toggleable Subject Hours Bar Chart (`SubjectHoursChart`)
* **Logic**: Horizontal proportional bar chart sorted descending by minutes with a **`SegmentedButton` (`7 Days` vs `All Time`)** switcher and `Xh Ym` compact readouts.
* **File**: [`charts.dart`](studysprint/lib/widgets/charts.dart).

#### `MVP-10` — Chronological Confidence Progression Line Chart (`ConfidenceTrendChart`)
* **Logic**: Custom `_LineChartPainter` plots session confidence (`1–5` Y-axis with horizontal reference lines at `1`, `3`, and `5`), vertical lime `LinearGradient` area fill under the path, stroked circular data vertices, an interactive Subject dropdown filter (`All` + tracked subjects), and spoken `Semantics` summaries (e.g., `"X sessions, latest Y out of 5"`).
* **File**: [`charts.dart`](studysprint/lib/widgets/charts.dart).

*(Inline micro-meters **`ConfidenceDotBar`** [5-dot color-coded mastery indicator] and **`UsageMeterBar`** [daily distraction budget bar turning red at limit] also live in [`premium_ui.dart`](studysprint/lib/widgets/premium_ui.dart).)*

---

### Track C — Focus Timer, DSP Soundscapes &amp; Dual Blocker Suite (`MVP-11`–`MVP-18`)

#### `MVP-11` — Pomodoro Sprint Dial &amp; 1-Tap Session Logger
* **Workflow &amp; Logic**: `224x224` `PomodoroRingPainter` draws a `SweepGradient` arc (`brandLime -> crispWhite -> brandLime`) with a `MaskFilter.blur` emerald glow when running around a `tabularFigures` `MM:SS` countdown. Supports `15m / 25m / 45m / 50m` presets, Subject dropdown, Start/Pause/Reset, confidence picker (`1–5`), and **`Log Sprint`**, saving elapsed time, topic, confidence, and distraction integrity straight to history.
* **Files**: [`focus_tab.dart`](studysprint/lib/screens/focus_tab.dart), [`charts.dart`](studysprint/lib/widgets/charts.dart).

#### `MVP-12` — Focus Lock Switch-Integrity Monitor &amp; Test Alert
* **Workflow &amp; Logic**: Tracks mid-sprint leaves via browser `document.visibilitychange` (`focus_guard_web.dart`) and native `WidgetsBindingObserver.didChangeAppLifecycleState` (`HomeShell`). Each departure during active **Focus Lock (`Strict Mode`)** plays a warning chime and decrements `sprintFocusIntegrity = (100 - sprintDistractions * 8).clamp(20, 100)`. Includes a **`Test Switch Alert`** button during active sprints to verify alerting on demand.
* **Files**: [`focus_guard_web.dart`](studysprint/lib/services/focus_guard_web.dart), [`home_shell.dart`](studysprint/lib/screens/home_shell.dart), [`study_state.dart`](studysprint/lib/state/study_state.dart).

#### `MVP-13` — Native Android APK OS-Level App Blocker (`FocusAccessibilityService.kt`)
* **Problem**: Web timers cannot close Instagram or games on a student's phone.
* **Workflow &amp; Logic**: Shipped in the downloadable `studysprint.apk` (`v1.0.6+7`, `23.0 MB`). `FocusAccessibilityService` receives `typeWindowStateChanged | typeWindowContentChanged` events (`notificationTimeout="120"`), reads active targets from `FocusShieldService.loadShieldRules()`, and renders a full-screen **`WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY`** shield UI displaying the active sprint subject with **`Return to StudySprint`** and **`Exit App to Home`** (`GLOBAL_ACTION_HOME`) buttons—zero background-launch delay.
* **File**: [`FocusAccessibilityService.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/FocusAccessibilityService.kt).

#### `MVP-14` — Granular YouTube Shorts &amp; Instagram Reels Node Blocker + Study Mode
* **Problem**: Blocking all of YouTube stops students from watching legitimate exam lectures.
* **Workflow &amp; Logic**: Traverses `rootInActiveWindow` with `findAccessibilityNodeInfosByViewId` for:
  * **YouTube Shorts**: `com.google.android.youtube:id/reel_recycler`, `reel_watch_fragment_root`, `shorts_player_view`
  * **Instagram Reels**: `com.instagram.android:id/clips_viewer_view_pager`, `clips_tab`
  * Paired inside `FocusTab` with the **YouTube Study Mode** 3-toggle panel (`Block Reels & YouTube Shorts`, `Block Homepage Feed`, `Only Study Channels`).
* **Files**: [`FocusAccessibilityService.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/FocusAccessibilityService.kt), [`focus_tab.dart`](studysprint/lib/screens/focus_tab.dart).

#### `MVP-15` — Always-On Foreground Shield, Usage Bars, Restricted Settings Fix &amp; Block Preview
* **Workflow &amp; Logic**: `FocusShieldService.kt` runs a `specialUse` `ForegroundService` (`NOTIFICATION_ID = 4102`) polling `UsageStatsManager.queryEvents(...)`, backed by `APP_SYNONYMS` normalizing 14 keywords (`instagram`, `youtube`, `shorts`, `snapchat`, `whatsapp`, `facebook`, `twitter`, `x.com`, `reddit`, `pubg`, `bgmi`, `freefire`, `games`, `telegram`, `discord`, `netflix`) into exact Android package IDs in `studysprint_shield_prefs`. UI provides:
  * **Always-On App Blocker** switch (enforces blocks even while timer is paused)
  * **5 Pre-Seeded Apps** (`Instagram 14/20m`, `YouTube Shorts 18/25m`, `Snapchat 9/15m`, `WhatsApp 22/45m`, `Mobile Games / Reels 0/15m`) with `UsageMeterBar` budgets + custom app/domain adder
  * **Minutes Reclaimed chip** (`55m saved` baseline, incrementing on simulated blocks) + per-app **`Dialog.fullscreen` Shield Preview**
  * **Android 13/14+ Restricted Settings Self-Help UI** (`1. Enable Accessibility Shield`, `Open App Info (Restricted Fix)`, `2. Usage Access`, `3. Display Over Apps`, `Recheck`).
* **Files**: [`FocusShieldService.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/FocusShieldService.kt), [`focus_tab.dart`](studysprint/lib/screens/focus_tab.dart).

#### `MVP-16` — Desktop Chrome Extension Web-Presence Blocker (Manifest V3)
* **Workflow &amp; Logic**: `background.js` runs as a Chrome MV3 service worker synced to `POST/GET /api/focus-status` via `X-Workspace-Id`. On every `chrome.tabs.onUpdated`, `isDistractingUrl` checks `extractDomains()` (defaults: `instagram.com`, `snapchat.com`, `reddit.com`, `x.com`, `twitter.com`) plus `youtube.com/shorts` and `instagram.com/reels`, redirecting blocked tabs to `blocked.html?subject=<Subject>`. Both `popup.html` and `blocked.html` feature CSP-compliant external JS, `forced-colors: active` accessibility rules, and HTML5 Constraint Validation.
* **Files**: [`studysprint/extension/`](studysprint/extension) (`manifest.json`, `background.js`, `popup.html`, `popup.js`, `blocked.html`, `blocked.js`).

#### `MVP-17` — Mid-Sprint Mind Dump Scratchpad (`Park Distractions`)
* **Workflow &amp; Logic**: Lets students park distracting urges (`"Check physics lab dates after timer"`) directly inside `FocusTab` (`addMindDumpNote` / `removeMindDumpNote`) and check them off after completing the sprint.
* **File**: [`focus_tab.dart`](studysprint/lib/screens/focus_tab.dart).

#### `MVP-18` — Zero-Asset Offline Procedural Ambient Soundscape DSP Engine
* **Problem**: Bundled MP3 files bloat APK/Web downloads and fail offline.
* **Exact Synthesis Algorithms (`FocusAudioEngine.kt`, `22,050 Hz` 16-bit mono PCM, `bufSamples = 2048`, `Random(42)` + mirrored Web Audio API `focus_guard_web.dart`)**:
  * **`Soft Rain`**: 2-stage cascaded 1-pole low-pass noise (`0.86/0.14` &rarr; `0.72/0.28`, gain `1.45`).
  * **`Forest Wind`**: Ultra-slow low-pass noise (`0.94/0.06`) modulated by a `0.14 Hz` sine LFO (`0.55 + 0.45 * sin(2π * 0.14 * t)`).
  * **`White Noise`**: Warm-filtered noise (`0.65/0.35`, gain `0.95`).
  * **`Deep Focus 40Hz`**: Beat-frequency harmonic drone combining `180 Hz` (`0.4`) + `220 Hz` (`0.4`) = **`40 Hz` gamma interference** + `90 Hz` sub-harmonic (`0.2`).
  * **`Lofi Chords`**: 4-bar (`4.0s`/chord) sine progression: **Fmaj7** (`174.61, 220, 261.63, 329.63 Hz`) &rarr; **G6** (`196, 246.94, 293.66, 329.63 Hz`) &rarr; **Em7** (`164.81, 196, 246.94, 293.66 Hz`) &rarr; **Am7** (`220, 261.63, 329.63, 392 Hz`) with `0.25 Hz` breathing pulse.
* **UI Controls**: Live `ChoiceChip` preview selector, `AnimatedSize` Volume Slider (`0.1–1.0`), and 1-tap `Stop`.
* **Files**: [`FocusAudioEngine.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/FocusAudioEngine.kt), [`focus_guard_web.dart`](studysprint/lib/services/focus_guard_web.dart).

---

### Track D — Syllabus, Spaced Repetition, Exams, Timetable &amp; Badges (`MVP-19`–`MVP-23`)

#### `MVP-19` — Subject &rarr; Chapter Syllabus Tree with Auto-Triggered Mastery Quiz
* **Workflow &amp; Logic**: Displays a `GoalRadialRing` completion % alongside chapter rows (`Subject — Chapter`, `1★–5★` confidence dropdown, `Quiz`, remove button, `Add` chapter modal). **Checking off any chapter as completed automatically launches `TopicQuizDialog`** on that exact topic to enforce active recall verification.
* **Files**: [`plan_tab.dart`](studysprint/lib/screens/plan_tab.dart), [`study_models.dart`](studysprint/lib/models/study_models.dart).

#### `MVP-20` — Confidence-Driven Spaced Repetition Revision Queue
* **Workflow &amp; Logic**: `AnalyticsEngine.computeRevisionQueue` inspects the most recent session per subject and computes next review date: confidence `1–2` &rarr; `+1 day`, `3` &rarr; `+3 days`, `4` &rarr; `+5 days`, `5` &rarr; `+7 days`. Sorts most overdue first with `Overdue Xd` (red), `Due Today` (red), or `In Xd` (green/amber) badges and 1-tap `Revise` sprint button.
* **Files**: [`analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart), [`plan_tab.dart`](studysprint/lib/screens/plan_tab.dart).

#### `MVP-21` — Exam Countdowns &amp; Daily Study Minute Target Calculator
* **Workflow &amp; Logic**: Validates future/today exam dates (`StudyValidators.validateExamDate`), displays circular days-left badges (`Xd` / `Today!`), and injects proximity warnings (`aim for Xm/day`) into `OverviewTab` alerts and AI Coach tips.
* **Files**: [`plan_tab.dart`](studysprint/lib/screens/plan_tab.dart), [`validators.dart`](studysprint/lib/core/validators.dart).

#### `MVP-22` — Weekly `Mon–Sun` Study Timetable (Planned vs. Actual)
* **Workflow &amp; Logic**: Assigns deletable weekday study block chips (`Mon–Sun · Subject (Xm)`), aggregates weekly planned minutes per subject, and compares them visually against logged 7-day actual minutes via color-shifting `LinearProgressIndicator` bars.
* **File**: [`plan_tab.dart`](studysprint/lib/screens/plan_tab.dart).

#### `MVP-23` — Study Streak Engine, Focus Coins &amp; 5 Mastery Badges
* **Workflow &amp; Logic**: `_computeStreak` counts consecutive active calendar days backwards from today (or yesterday if unlogged today). Displays `focusCoins` (`120` seeded) and 5 unlockable cards in `CoachTab`: **`First Sprint`**, **`3-Day Consistency`** (`streak >= 3`), **`Weekly Target Hit`** (`last7Hours >= goal`), **`Deep Focus Guard`** (zero-distraction `100%` sprint), and **`Comeback Kid`** (every subject `avgConfidence >= 3.5`).
* **Files**: [`analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart), [`coach_tab.dart`](studysprint/lib/screens/coach_tab.dart).

---

### Track E — AI Coach, Quizzes, Social Squads, Auth, Parent Portal &amp; Checkout (`MVP-24`–`MVP-28`)

#### `MVP-24` — Hybrid Groq `llama-3.3-70b-versatile` + Zero-Key Heuristic AI Coach
* **Workflow &amp; Logic**: Renders instant offline advice (`AnalyticsEngine.computeLocalCoach`) with a 1-tap `Start Xm <Subject>` sprint trigger, paired with an interactive prompt calling `POST /api/coach/ask` (Groq `llama-3.3-70b-versatile` grounded in live 7-day stats) rendered inside an accessible `liveRegion: true` card.
* **Files**: [`coach_tab.dart`](studysprint/lib/screens/coach_tab.dart), [`api_sync_service.dart`](studysprint/lib/services/api_sync_service.dart).

#### `MVP-25` — Class &amp; Board-Calibrated Post-Study Topic Quiz Engine
* **Workflow &amp; Logic**: Invoked from `OverviewTab`, `PlanTab`, `HistoryTab`, or Syllabus completion. `TopicQuizDialog` requests 3–6 MCQs via `POST /api/quiz/generate` (Groq JSON mode) calibrated to `Class 6–12` / `Dropper` and `CBSE`, `ICSE`, `State Board`, `JEE (Main & Adv)`, `NEET UG`, `CUET`, or `Olympiad / NTSE`. Falls back offline to `CurriculumQuizBank` across Maths, Science (Physics/Chemistry/Biology), Computer Science, English, and general topics, showing per-question explanations and logging `TopicQuizAttempt` scores to Parent &amp; Group views.
* **Files**: [`topic_quiz_dialog.dart`](studysprint/lib/widgets/topic_quiz_dialog.dart), [`curriculum_quiz_bank.dart`](studysprint/lib/services/curriculum_quiz_bank.dart).

#### `MVP-26` — Study Groups, Top-3 Live Study Room Podium, Ranked Leaderboard &amp; WhatsApp Share
* **Workflow &amp; Logic**: Create custom squads (`>= 3` chars + weekly target minutes), join via code or `?group=CODE` URL, inspect live `X studying now` indicators, compete inside the Top-3 `_StudyRoomPodium` (`#2` left, `#1` trophy crown center, `#3` right), and rank members with the exact formula: **`points = weeklyMinutes + (quizAvgPercent * 2) + (streakDays * 15)`**. Includes 3 quick check-in `ActionChip`s (`Starting 25m Pomodoro!`, `Just passed a Topic Quiz!`, `Who is revising Science?`), speech-bubble chat history, manual `Update Rank` sync, and direct **WhatsApp (`wa.me` / `com.whatsapp`)** + OS Share Sheet (`navigator.share` / `Intent.createChooser`) invites.
* **Files**: [`groups_tab.dart`](studysprint/lib/screens/groups_tab.dart), [`study_models.dart`](studysprint/lib/models/study_models.dart).

#### `MVP-27` — Salted Crypto Auth, 1-Click Demo Mode &amp; `144x144` Cropped Account Avatars
* **Workflow &amp; Logic**: `AuthScreen` and SSR `/auth`, `/login`, `/signup` provide email/password auth with Show/Hide password toggle and a 4-tier **Password Strength Meter** (`Weak` `0.25`, `Fair` `0.55`, `Good` `0.80`, `Strong` `1.0` scoring length `&gt;= 8`, digit `[0-9]`, and uppercase/symbol). Captures `Role` (`Student` vs `Parent` — Parents auto-route to `ParentTab`), Class, Board/Exam, and Profile Avatar (`5` `kAvatarPresets` or photo upload compressed client-side to **`144x144` square JPEG Data URIs** via HTML5 `<canvas>` on Web and Kotlin `BitmapFactory` on Android). Includes 1-click **Student / Parent Demo** entry.
* **Files**: [`auth_screen.dart`](studysprint/lib/screens/auth_screen.dart), [`brand_logo.dart`](studysprint/lib/widgets/brand_logo.dart), [`profile_setup_sheet.dart`](studysprint/lib/widgets/profile_setup_sheet.dart), [`MainActivity.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/MainActivity.kt).

#### `MVP-28` — Parent Progress Portal, Reward Milestone Gate, Share Snapshots &amp; Dual-Mode Razorpay Checkout
* **Workflow &amp; Logic**: `ParentTab` shows a `PASS ACTIVE` vs `PREVIEW` badge, `GoalRadialRing`, 4-tile **Weekly Student Snapshot** (`Hours (7 Days)`, `Topic Quiz Avg`, `Focus Integrity`, `Weakest Subject`), top-2 Attention Needed alerts, editable Reward Goal, topic quiz breakdown, and Copy/WhatsApp weekly reports. Reward automatically unlocks (`Reward Unlocked!`) when **`progressRatio >= 1.0 && avgQuizPercent >= 75`**. Unlocks **`₹199 / Month`**, **`₹499 / Term`**, or Focus Pledges (`₹50 / ₹100 / ₹250`, awarding `+50` &amp; `+100 Focus Coins`) via Razorpay Test Mode orders (`https://api.razorpay.com/v1/orders`) and HMAC-SHA256 verification (`checkout.js` on Web; dark-mode **`RazorpayCheckoutActivity`** `WebView` with `@JavascriptInterface` + UPI intent routing on Android APK). Also includes anonymous SSR read-only **`/share/:shareId`** progress pages and `CoachTab` PWA `Install App` + `Reset Sample Data` + `Clear All Data` controls.
* **Files**: [`parent_tab.dart`](studysprint/lib/screens/parent_tab.dart), [`RazorpayCheckoutActivity.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/RazorpayCheckoutActivity.kt), [`coach_tab.dart`](studysprint/lib/screens/coach_tab.dart).

---

## 5. Multi-Tier Database &amp; Persistence Architecture

StudySprint supports **4 synchronized persistence engines** designed for zero-downtime operation offline, locally, on MongoDB clusters, and globally at the Cloudflare edge:

| Tier | Engine &amp; Implementation | Exact Collections / Keys | Resilience &amp; Write Strategy |
| :--- | :--- | :--- | :--- |
| **Primary Origin DB** | **MongoDB (`studysprint` DB)** ([`storage.mjs`](studysprint/server/storage.mjs)) | **5 Collections**: `workspaces`, `users`, `shares`, `focus_status`, `groups` | `MongoClient(MONGODB_URI, { serverSelectionTimeoutMS: 4000 })`; reads via `findOne`, writes via `updateOne(..., { upsert: true })` and `insertOne`. |
| **Zero-Config Fallback** | **Atomic JSON Store (`data/store.json`)** ([`storage.mjs`](studysprint/server/storage.mjs)) | Mirrored in-memory maps (`workspaces`, `shares`, `focusStatus`, `groups`, `users`) | Engages automatically if `MONGODB_URI` is unset/unreachable. Serializes mutations via `_writeQueue`, writes to `store.json.tmp`, and commits via atomic `fs.rename`. |
| **Global Edge Store** | **Cloudflare Workers KV (`STUDY_KV`)** ([`src/index.ts`](studysprint/cloudflare/src/index.ts)) | `ws:<workspaceId>`, `user:<email>`, `focus:<workspaceId>`, `share:<shareId>`, `group:<CODE>` | Bound directly to `env.STUDY_KV` for globally replicated edge JSON persistence. |
| **Client Offline Store** | **`SharedPreferences` / `localStorage`** ([`storage_service.dart`](studysprint/lib/services/storage_service.dart)) | `studysprint_workspace_v1`, `studysprint_initialized_v1`, `studysprint_ws_id_v1`, `studysprint_api_url_v1` | Persists every state change immediately on-device and creates cryptographically random `ss_<12-hex>` IDs via `Random.secure()`. |

---

## 6. REST API, SSR Routes &amp; Sample JSON Payloads

All routes execute identically on **Cloudflare Workers** ([`cloudflare/src/index.ts`](studysprint/cloudflare/src/index.ts)) and **Express 5** ([`server/app.mjs`](studysprint/server/app.mjs)):

| Method | Path | Scope | Purpose |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/health` | Public | Returns service readiness, DB engine, and AI/Razorpay availability flags |
| `POST` | `/api/auth/signup` | Public / Optional `X-Workspace-Id` | Creates user with salted hash + Class/Board; clones or links workspace |
| `POST` | `/api/auth/login` | Public | Constant-time credential verification returning `{ workspaceId, profile }` |
| `GET` | `/auth`, `/login`, `/signup`, `/download`, `/apk` | Public | Dark-mode SSR authentication portals &amp; Android APK download landing page |
| `GET` / `PUT` | `/api/workspace` | `X-Workspace-Id` | Hydrates or persists full `WorkspaceData` snapshot |
| `POST` | `/api/sessions` | `X-Workspace-Id` | Strict calendar/bounds check (`HTTP 400` on invalid) + prepends session |
| `GET` / `POST` | `/api/focus-status` | `X-Workspace-Id` | Syncs active Focus Lock, blocked domains/packages, and Shorts flag |
| `POST` | `/api/coach/ask` | `X-Workspace-Id` | Calls Groq `llama-3.3-70b-versatile` or local deterministic fallback |
| `POST` | `/api/quiz/generate` | `X-Workspace-Id` | Generates 3–6 Class/Board MCQs in JSON mode (`CurriculumQuizBank` fallback) |
| `GET` / `POST` | `/api/groups/:code`, `/api/groups`, `/:code/join`, `/:code/message` | `X-Workspace-Id` | Group creation, lookup, leaderboard sync, and live check-in stream |
| `POST` | `/api/pledge/create-order`, `/api/pledge/verify` | `X-Workspace-Id` | Creates Razorpay Test orders (`INR 10–5000`) &amp; verifies HMAC-SHA256 |
| `POST` / `GET` | `/api/share`, `/share/:shareId` | `X-Workspace-Id` (create) | Generates &amp; renders anonymous read-only progress snapshot HTML |

### Sample Payloads

```json
// GET /api/health (HTTP 200)
{
  "ok": true,
  "service": "StudySprint API",
  "database": "Cloudflare Workers KV",
  "groqConfigured": true,
  "razorpayTestConfigured": true
}

// POST /api/sessions — Invalid impossible date (HTTP 400)
{ "date": "2026-02-30", "subject": "Science", "minutes": 45, "confidence": 3 }
// Response: { "error": "Invalid or impossible calendar date." }

// POST /api/pledge/verify — Razorpay HMAC formula:
// expectedSignature = HMAC_SHA256(RAZORPAY_KEY_SECRET, `${orderId}|${paymentId}`)
```

---

## 7. Android Permissions, Manifest &amp; Chrome MV3 Extension Setup

* **Android Permissions ([`AndroidManifest.xml`](studysprint/android/app/src/main/AndroidManifest.xml))**: `INTERNET`, `PACKAGE_USAGE_STATS`, `SYSTEM_ALERT_WINDOW`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, `POST_NOTIFICATIONS`, plus `FocusAccessibilityService` (`BIND_ACCESSIBILITY_SERVICE`, `foregroundServiceType="specialUse"` subtype property declared).
* **Accessibility Config ([`accessibility_service_config.xml`](studysprint/android/app/src/main/res/xml/accessibility_service_config.xml))**: `typeWindowStateChanged|typeWindowContentChanged`, `flagReportViewIds|flagRetrieveInteractiveWindows`, `canRetrieveWindowContent="true"`, `notificationTimeout="120"`.
* **PWA Config ([`web/manifest.json`](studysprint/web/manifest.json))**: `display: "standalone"`, `background_color: "#050505"`, `theme_color: "#83D65C"`, standard + maskable `192x192` &amp; `512x512` icons.
* **Side-Load Chrome MV3 Extension**: Open `chrome://extensions` &rarr; enable **Developer mode** &rarr; **Load unpacked** &rarr; select `studysprint/extension/` &rarr; click the StudySprint Shield icon &rarr; enter API URL (`http://localhost:4000` or `https://studysprint.developermeetratwani.workers.dev`) and optional Workspace ID.

---

## 8. Security, Cryptographic Primitives &amp; WCAG 2.1 AA Compliance

* **Zero Tracked Secrets**: `GROQ_API_KEY`, `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, and `MONGODB_URI` remain strictly inside gitignored `.env` files or Cloudflare runtime secrets (`.wrangler/`, `.cloudflare/`, `node_modules/`, `build/`, and `web/downloads/` stay untracked).
* **Constant-Time Auth &amp; Payment Verification**:
  * **Cloudflare Workers**: Web Crypto `PBKDF2-SHA256` (`100,000` rounds, random 16-byte salt) + constant-time equality + Web Crypto `HMAC-SHA256`.
  * **Express 5 Origin**: `crypto.scryptSync` (`64-byte` key) + `crypto.timingSafeEqual` + `crypto.createHmac('sha256', ...)`.
* **WCAG 2.1 AA Verified**: `#83D65C` lime on `#171817` (`&gt; 9.6:1`), `#FCFFFA` primary text on `#171817` (`&gt; 14:1`), `#0D0D0D` ink on `#83D65C` CTAs (`10.8:1`), `#A1A69F` muted labels on `#171817` (`&gt;= 6.7:1`). Tested via Flutter `androidTapTargetGuideline`, `labeledTapTargetGuideline`, and `textContrastGuideline` at **`375x812`** and **`2.0x` text scale** (both Auth landing screen and Guest dashboard).

---

## 9. ATS Technical Competency Matrix &amp; Codebase Map

| Engineering Domain | Technologies, APIs &amp; Architectural Patterns |
| :--- | :--- |
| **Cross-Platform Client** | Flutter `3.29+`, Dart `^3.7.2`, Material Design 3, Custom 2D `CustomPainter` Charts &amp; Gauges, `ChangeNotifier` / `ListenableBuilder`, Responsive `NavigationRail` / `NavigationBar`, PWA, Conditional JS-Interop (`package:web`) |
| **Android Native Systems** | Kotlin, Android SDK, `AccessibilityService` (`TYPE_ACCESSIBILITY_OVERLAY`), `AccessibilityNodeInfo` Tree Traversal, `ForegroundService` (`specialUse`), `UsageStatsManager` (`UsageEvents`), `AudioTrack` Real-Time PCM DSP, Android `WebView` + `@JavascriptInterface`, `BitmapFactory` JPEG Compression, Flutter `MethodChannel` |
| **Browser Extensions** | Chrome Extension **Manifest V3 (MV3)**, Service Workers, `chrome.tabs`, `chrome.storage.local`, `chrome.alarms`, CSP Hardening, ARIA Live Regions |
| **Edge, Cloud &amp; Backend** | Cloudflare Workers, Cloudflare Workers KV (`STUDY_KV`), `cf` CLI, `@cloudflare/vite-plugin`, TypeScript, Node.js, Express 5, REST API Design, Server-Side Rendering (SSR) |
| **Databases &amp; Persistence** | **MongoDB** (`MongoClient`, 5 Collections, Upserts), Atomic JSON File Queue (`.tmp` + `fs.rename`), Workers KV, `SharedPreferences` / Browser `localStorage` |
| **AI, FinTech &amp; AppSec** | Groq API (`llama-3.3-70b-versatile`), JSON-Mode Prompting, Razorpay Orders API v1 &amp; Checkout, `PBKDF2-SHA256`, `scryptSync`, `timingSafeEqual`, `HMAC-SHA256` |
| **Testing &amp; Accessibility** | `flutter analyze`, `flutter_test` (Unit, Widget, Responsive &amp; WCAG AA), Vitest (`@cloudflare/vitest-plugin` `workerd`), Node.js `node:test`, WCAG 2.1 AA |

```text
.
├── .gitignore
├── LICENSE
├── README.md                                              # Exhaustive architecture, 28-MVP spec, DB & ATS dossier
├── docs/
│   ├── branding/                                          # Vector SVG architecture diagrams & dark-forest brand kit
│   │   ├── system-architecture-diagram.svg                # 4-layer system architecture (validated XML)
│   │   ├── distraction-blocker-and-analytics-flow.svg     # Analytics + dual blocker pipeline (validated XML)
│   │   ├── studysprint-hero-banner.jpg
│   │   ├── studysprint-wordmark.svg
│   │   ├── focus-shield-emblem.jpg
│   │   ├── ai-coach-emblem.jpg
│   │   └── chrome-extension-badge.svg
│   └── screenshots/                                       # Verified live production screenshots
│       ├── mobile-overview.png                            # 375x812 live mobile Overview
│       ├── desktop-groups-podium.png                      # 1280x800 live Groups & Top-3 Podium
│       └── apk-download-portal.png                        # Live /download APK landing page
└── studysprint/
    ├── android/app/src/main/kotlin/com/example/studysprint/
    │   ├── MainActivity.kt                                # MethodChannel bridge (14+ handlers)
    │   ├── FocusAccessibilityService.kt                   # Instant overlay + Shorts/Reels ViewID blocker
    │   ├── FocusShieldService.kt                          # Foreground UsageEvents backup + APP_SYNONYMS
    │   ├── FocusAudioEngine.kt                            # 22.05 kHz Mono PCM DSP soundscape synthesizer
    │   └── RazorpayCheckoutActivity.kt                    # Native WebView checkout + UPI intent router
    ├── assets/images/logo.jpg                             # Packaged launcher icon
    ├── cloudflare/                                        # Workers + KV + Vite + Vitest suite
    ├── extension/                                         # Chrome Extension (Manifest V3) blocker
    ├── lib/                                               # core, models, screens, services, state, widgets
    ├── server/                                            # Express 5 + MongoDB / Atomic JSON backend & tests
    ├── test/widget_test.dart                              # Automated unit, widget, responsive & WCAG AA suite
    └── web/                                               # PWA shell, icons & packaged APK (/downloads/studysprint.apk)
```

---

## 10. Local Setup, Build, Deploy &amp; Verified Test Results

### Environment Variables (Never Committed)
* **`PORT`** (Express, default `4000`) &bull; **`MONGODB_URI`** (Express MongoDB URI; falls back to `data/store.json` if omitted) &bull; **`GROQ_API_KEY`** (Express &amp; Cloudflare; uses deterministic/bank fallback if omitted) &bull; **`RAZORPAY_KEY_ID` / `RAZORPAY_KEY_SECRET`** (Express &amp; Cloudflare Test Mode).

```bash
# 1. Flutter Analysis, Tests, Web PWA & Android Release APK
cd studysprint && flutter pub get && flutter analyze && flutter test
flutter build web --release && flutter build apk --release

# 2. Express 5 + MongoDB / Atomic JSON Backend
cd studysprint/server && npm install && npm test && npm start

# 3. Cloudflare Workers Typecheck, workerd Tests & cf Deploy
cd studysprint/cloudflare && npm install && npm run typecheck && npm test && npm run deploy
```

| Verification Suite | Command | Latest Observed Result |
| :--- | :--- | :--- |
| **Flutter Static Analysis** | `cd studysprint && flutter analyze` | **0 issues** (`No issues found!`) |
| **Flutter Unit, Widget &amp; WCAG AA** | `cd studysprint && flutter test --no-pub` | **9/9 passed** (dates, F1–F6 alerts, SRS, quiz/leaderboard, `375x812`, `2.0x` text scale WCAG checks, Auth flow) |
| **Express 5 API Integration** | `cd studysprint/server && npm test` | **2/2 passed** (`node --test test/api.test.mjs`) |
| **Cloudflare Typecheck &amp; `workerd`** | `cd studysprint/cloudflare && npm run typecheck && npm test` | **0 TS errors** across 5 files; **1/1 passed** (`vp test`) |
| **Live Edge Deploy (`cf deploy`)** | `https://studysprint.developermeetratwani.workers.dev` | Version `48ff46df-7d6c-4169-84b1-a2463d3031a8` serving Web `v1.0.6+7` &amp; APK (`24,125,769` bytes / `23.0 MB`); **0 console errors**, **0 HTTP 4xx/5xx** |

---

## 11. Architecture Decisions, Failure-Mode Edge Cases, Test Traceability &amp; Roadmap

### 11.1 Failure-Mode &amp; Synchronization Edge-Case Matrix

| Failure / Edge-Case Scenario | Detection Mechanism | Exact Graceful Fallback Path |
| :--- | :--- | :--- |
| **`MONGODB_URI` missing or unreachable** | `MongoClient` `serverSelectionTimeoutMS: 4000` | `WorkspaceStore` logs warning and falls back to `data/store.json` with serialized `_writeQueue` (`.tmp` &rarr; atomic `fs.rename`). |
| **`GROQ_API_KEY` omitted or AI timeout** | Env guard &amp; `try/catch` around Groq fetch | `/api/coach/ask` returns deterministic rule-based advice (`source: 'local'`); quizzes degrade cleanly to `CurriculumQuizBank.generate`. |
| **Razorpay keys missing or checkout error** | Env guard &amp; `onError` callback | `/api/pledge/create-order` returns `{ mode: 'sandbox', amountPaise }`; UI shows sandbox test-mode confirmation dialog (`sandbox_verified`). |
| **Backend offline / static Web launch** | `ApiSyncService.checkHealth` (`3s` timeout) | Marks `backendOnline = false`; all CRUD, charts, timers, quizzes, and audio stay operational via `SharedPreferences` / `localStorage`. |
| **Android overlay draw fails (`wm.addView`)** | `try/catch` in `FocusAccessibilityService.kt` | Clears `overlayView`, executes `performGlobalAction(GLOBAL_ACTION_HOME)`, and brings StudySprint back to foreground (`launchStudySprint()`). |
| **WhatsApp not installed or Web Share unavailable** | Native `ActivityNotFound` / JS fallback | Falls back cleanly from `com.whatsapp` &rarr; `Intent.createChooser` &rarr; `Clipboard.setData` (`wa.me` link on web). |
| **IST / APAC client vs. UTC Edge clock skew** | `localTodayIso()` helper on Edge &amp; Express | Shifts server upper bound to `UTC+14:00` so valid "today" study logs in `IST` (`UTC+05:30`) never fail validation as future dates. |
| **Android 13/14+ sideloaded Restricted Settings** | `!_androidAccessibility` check in `FocusTab` | Renders in-app **Restricted Fix** guide opening `ACTION_APPLICATION_DETAILS_SETTINGS` so users can unlock Accessibility cleanly. |

### 11.2 Key Architecture Decision Records (ADRs)

* **ADR-01 — `ChangeNotifier` + `ListenableBuilder` over heavy state packages**: Keeps bundle weight tiny, eliminates code-generation overhead, and maps directly onto Flutter's built-in reactive tree while cleanly isolating domain math inside pure static helpers (`AnalyticsEngine`, `StudyDateUtils`, `StudyValidators`).
* **ADR-02 — Custom 2D `CustomPainter` charts over charting libraries**: Guarantees exact `#050505` / `#83D65C` styling, `RepaintBoundary` frame isolation, zero resize glitches at `375px` mobile or `2.0x` font scaling, and explicit `Semantics` accessibility nodes.
* **ADR-03 — `TYPE_ACCESSIBILITY_OVERLAY` over `SYSTEM_ALERT_WINDOW` polling**: Enables instant interception of distracting packages plus `AccessibilityNodeInfo` view-ID scanning for YouTube Shorts and Instagram Reels without background-activity-launch blocks, while retaining `FocusShieldService` (`UsageStatsManager`) as backup.
* **ADR-04 — Real-Time Procedural DSP Audio (`AudioTrack` / `AudioContext`) over bundled MP3s**: Eliminates megabytes of static media assets from the APK and static web deploy while providing instant offline switching across 5 ambient study soundscapes.
* **ADR-05 — Dual Parity Edge (`STUDY_KV`) + Origin (`MongoDB` / Atomic JSON)**: Demonstrates both zero-cold-start global edge deployment via `cf CLI` and traditional persistent document-database hosting (`studysprint` DB, 5 collections) behind one identical REST contract.

### 11.3 Requirement-to-Automated-Test Traceability Matrix

| Automated Test Case | Suite File | Requirements Verified |
| :--- | :--- | :--- |
| `rejects impossible calendar dates and future dates` | [`test/widget_test.dart`](studysprint/test/widget_test.dart) | `MVP-01` (`2026-02-30`, `2026-02-29`, leap `2024-02-29`, `2026-04-31`, future dates) |
| `rejects blank subjects, negative/zero minutes, and invalid goals` | [`test/widget_test.dart`](studysprint/test/widget_test.dart) | `MVP-01`, `MVP-02` (`StudyValidators`) |
| `last 7 days window includes today and 6 preceding days only` | [`test/widget_test.dart`](studysprint/test/widget_test.dart) | `MVP-03` (inclusive `[today - 6d, today]`) |
| `Riya sample shows 3h studied, 7h short, Science 3-day neglect, and clears on new Science log` | [`test/widget_test.dart`](studysprint/test/widget_test.dart) | `MVP-03`, `MVP-04`, `MVP-05` (auto-clearing neglect alert) |
| `spaced repetition schedules earlier review for lower confidence` | [`test/widget_test.dart`](studysprint/test/widget_test.dart) | `MVP-20` (`+1d` vs `+7d` interval ranking) |
| `updates Class/Board, generates curriculum quiz, scores attempt, and updates Parent & Leaderboard` | [`test/widget_test.dart`](studysprint/test/widget_test.dart) | `MVP-25`, `MVP-26`, `MVP-27`, `MVP-28` |
| `renders all tabs without overflow on 375px mobile including Groups, Coach, Parent` | [`test/widget_test.dart`](studysprint/test/widget_test.dart) | Responsive layout across all 7 tabs + Auth landing |
| `meets WCAG tap target, labeled target, contrast guidelines and 2.0x text scaling` | [`test/widget_test.dart`](studysprint/test/widget_test.dart) | WCAG 2.1 AA (`androidTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`) |
| `opens Login / Sign Up page on launch and updates Class & Board locally` | [`test/widget_test.dart`](studysprint/test/widget_test.dart) | `MVP-27` onboarding flow |
| `date & session validator rejects impossible and future dates` | [`server/test/api.test.mjs`](studysprint/server/test/api.test.mjs) | Express server-side calendar & bounds parity |
| `Express REST API persists sessions, validates input, and creates share links` | [`server/test/api.test.mjs`](studysprint/server/test/api.test.mjs) | `/api/health`, `/api/sessions` (`400`/`201`), `/api/workspace`, `/api/coach/ask`, `/api/share`, `/api/pledge/create-order` |
| `serves /api/health, auth signup/login, session validation, and /auth HTML` | [`cloudflare/test/index.test.ts`](studysprint/cloudflare/test/index.test.ts) | `workerd` edge parity, `PBKDF2` auth, `/auth`, `/login`, `/signup`, `/download` |

### 11.4 Known Constraints &amp; Production Roadmap

* **Current Constraints**: Workspace sync uses **last-write-wins full-snapshot replacement (`PUT /api/workspace`)** rather than record-level CRDT merges; sideloaded Android APKs require one-time user activation of **Restricted Settings** on Android 13+; browser-only blocking requires the unpacked Chrome MV3 extension because web sandboxes prohibit closing native desktop apps.
* **Next Engineering Milestones**: **(1)** Record-level delta sync with conflict timestamps &amp; optimistic ETag checks; **(2)** Web Push &amp; Firebase Cloud Messaging (FCM) reminders for overdue Spaced Repetition items and parent weekly digests; **(3)** Automated GitHub Actions CI running `flutter analyze`, `flutter test`, `vp test`, `node:test`, and Playwright visual checks; **(4)** Play Store-compliant Usage-Access onboarding flow &amp; Chrome Web Store MV3 publication.
