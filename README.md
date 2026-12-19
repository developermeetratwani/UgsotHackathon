<div align="center">
  <img src="docs/branding/studysprint-hero-banner.jpg" alt="StudySprint Hero Banner — Dark Forest & Electric Lime" width="100%" style="border-radius: 20px;" />
  <br /><br />
  <img src="docs/branding/studysprint-wordmark.svg" alt="StudySprint Brand Wordmark — AI Study OS, Android APK Blocker & Chrome MV3 Shield" width="580" />
  <br /><br />
  <p>
    <strong>Full-Stack, Offline-First Academic Execution Platform, AI Curriculum Coach, Native Android Distraction Blocker APK &amp; Chrome MV3 Extension</strong><br />
    Flutter 3.29+ (Web PWA &amp; Android) &bull; Native Android Kotlin (<code>AccessibilityService</code> + <code>UsageStatsManager</code> + <code>AudioTrack</code> + <code>WebView</code>) &bull; Chrome Extension (Manifest V3) &bull; Cloudflare Workers + Workers KV &bull; Node.js / Express 5 + MongoDB &bull; Groq LLaMA-3.3-70B &bull; Razorpay HMAC-SHA256 Checkout
  </p>
  <p>
    <a href="https://studysprint.developermeetratwani.workers.dev">Live Production Web App</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/download">Download Android APK (v1.0.6+7, 23.0 MB)</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/auth">SSR Auth Portal (/auth)</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/api/health">Edge Health Check (/api/health)</a>
  </p>
  <p>
    <img src="https://img.shields.io/badge/Release-v1.0.6%2B7-83D65C?style=flat-square&labelColor=081106" alt="Release v1.0.6+7" />
    <img src="https://img.shields.io/badge/Flutter-3.29%2B%20%7C%20Dart%203.7.2-02569B?logo=flutter&logoColor=white" alt="Flutter 3.29+ / Dart 3.7.2" />
    <img src="https://img.shields.io/badge/Android%20APK-Kotlin%20Accessibility%20Shield%20(23.0%20MB)-3DDC84?logo=android&logoColor=black" alt="Android Kotlin APK" />
    <img src="https://img.shields.io/badge/Chrome%20Extension-Manifest%20V3%20Web%20Blocker-4285F4?logo=googlechrome&logoColor=white" alt="Chrome Extension Manifest V3" />
    <img src="https://img.shields.io/badge/Cloudflare-Workers%20%2B%20Workers%20KV-F38020?logo=cloudflare&logoColor=white" alt="Cloudflare Workers + KV" />
    <img src="https://img.shields.io/badge/Backend-Node.js%20%2B%20Express%205-339933?logo=nodedotjs&logoColor=white" alt="Node.js Express 5" />
    <img src="https://img.shields.io/badge/Database-MongoDB%20%7C%20Workers%20KV%20%7C%20Atomic%20JSON-47A248?logo=mongodb&logoColor=white" alt="MongoDB + Workers KV + JSON" />
    <img src="https://img.shields.io/badge/AI-Groq%20LLaMA--3.3--70B%20Versatile-83D65C" alt="Groq LLaMA 3.3 70B" />
    <img src="https://img.shields.io/badge/Payments-Razorpay%20Test%20Mode%20HMAC--SHA256-0C2451" alt="Razorpay Test Mode" />
    <img src="https://img.shields.io/badge/Accessibility-WCAG%202.1%20AA%20Verified-166534" alt="WCAG 2.1 AA Verified" />
  </p>
</div>

---

## Brand Identity &amp; Multi-Surface Visual Assets

StudySprint enforces a unified dark-forest &amp; electric-lime design system (`#050505` obsidian canvas, `#171817` card surface, `#162312` mossy highlight tint, `#83D65C` lime accent, `#FCFFFA` primary text) across the Flutter Web PWA, Android APK, SSR portals, and Chrome Manifest V3 extension:

<div align="center">
  <table>
    <tr>
      <td align="center" width="25%">
        <img src="studysprint/assets/images/logo.jpg" width="96" height="96" alt="StudySprint Primary App Icon" style="border-radius: 20px;" /><br />
        <strong>Primary App Icon</strong><br />
        <sub>Flutter Web PWA &amp; Android Launcher</sub><br />
        <code>studysprint/assets/images/logo.jpg</code>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/focus-shield-emblem.jpg" width="96" height="96" alt="Focus Shield Emblem" style="border-radius: 20px;" /><br />
        <strong>Focus Shield Emblem</strong><br />
        <sub>Android Accessibility + APK</sub><br />
        <code>docs/branding/focus-shield-emblem.jpg</code>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/ai-coach-emblem.jpg" width="96" height="96" alt="AI Coach & Soundscape Emblem" style="border-radius: 20px;" /><br />
        <strong>AI Coach &amp; Audio Engine</strong><br />
        <sub>Groq LLaMA-3.3 + PCM Soundscapes</sub><br />
        <code>docs/branding/ai-coach-emblem.jpg</code>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/chrome-extension-badge.svg" width="96" height="96" alt="Chrome MV3 Extension Emblem" /><br />
        <strong>Chrome MV3 Extension</strong><br />
        <sub>Desktop Web-Presence Blocker</sub><br />
        <code>docs/branding/chrome-extension-badge.svg</code>
      </td>
    </tr>
  </table>
</div>

---

## Table of Contents

1. [Executive Summary &amp; Problem Statement Solved](#executive-summary--problem-statement-solved)
2. [System Architecture Diagrams (Visual SVG, ASCII &amp; Mermaid)](#system-architecture-diagrams)
   - [2.1 Full-Stack End-to-End Architecture Diagram (Visual SVG)](#21-full-stack-end-to-end-architecture-diagram)
   - [2.2 Analytics, Graphs &amp; Dual Distraction Blocker Pipeline Diagram (Visual SVG)](#22-analytics-graphs--dual-distraction-blocker-pipeline-diagram)
   - [2.3 Multi-Surface Interactive Flow &amp; Sequence Diagrams (Mermaid)](#23-multi-surface-interactive-flow--sequence-diagrams)
   - [2.4 Domain Entity-Relationship &amp; Validation Decision Diagrams](#24-domain-entity-relationship--validation-decision-diagrams)
3. [Exhaustive MVP Catalog (Every Major &amp; Micro-Feature Implemented)](#exhaustive-mvp-catalog)
   - [3.1 Core Academic &amp; Validation MVPs (`F1–F6`)](#31-core-academic--validation-mvps-f1f6)
   - [3.2 All 7 Custom Data Visualizations, Graphs &amp; Progress Gauges](#32-all-7-custom-data-visualizations-graphs--progress-gauges)
   - [3.3 Native Android APK Blocker &amp; Chrome MV3 Extension Suite](#33-native-android-apk-blocker--chrome-mv3-extension-suite)
   - [3.4 Deep-Dive Product &amp; Engineering Specs for All 28 Implemented MVPs (`MVP-01` to `MVP-28`)](#34-deep-dive-product--engineering-specs-for-all-28-implemented-mvps-mvp-01-to-mvp-28)
   - [3.5 Offline Procedural Ambient Soundscape DSP Engine](#35-offline-procedural-ambient-soundscape-dsp-engine)
   - [3.6 AI Coach, Class/Board Quiz Engine, Social Squads &amp; Parent Portal](#36-ai-coach-classboard-quiz-engine-social-squads--parent-portal)
   - [3.7 Razorpay Test Mode Checkout, Focus Coins &amp; Account Avatar System](#37-razorpay-test-mode-checkout-focus-coins--account-avatar-system)
4. [Multi-Tier Database &amp; Persistence Architecture (MongoDB, Workers KV, Atomic JSON &amp; LocalStorage)](#multi-tier-database--persistence-architecture)
5. [Complete Function-by-Function Engineering Reference](#complete-function-by-function-engineering-reference)
6. [Full REST API &amp; Server-Side Rendering (SSR) Specification](#full-rest-api--server-side-rendering-ssr-specification)
7. [Security, Cryptographic Auth &amp; WCAG 2.1 AA Accessibility](#security-cryptographic-auth--wcag-21-aa-accessibility)
8. [ATS Technical Skills, Keywords &amp; Competency Matrix](#ats-technical-skills--keywords--competency-matrix)
9. [Repository Structure, Environment Setup &amp; Build/Deploy Commands](#repository-structure-environment-setup--builddeploy-commands)
10. [Automated Verification Gates &amp; Live Deployment Evidence](#automated-verification-gates--live-deployment-evidence)

---

## Executive Summary &amp; Problem Statement Solved

Students fail study schedules for three compounding reasons: **(1)** they have no strict measurement of where weekly hours actually go, **(2)** low-confidence or neglected subjects slip silently until right before exams, and **(3)** phone apps (`Instagram`, `YouTube Shorts`, `Snapchat`, mobile games) and browser tabs derail deep-work sprints within minutes.

**StudySprint** solves all three problems inside a **single unified, offline-first, zero-secret cross-platform ecosystem**:

* **Zero Single Point of Failure**: Every core academic calculation—calendar validation, rolling 7-day metrics (`[today - 6d, today]`), spaced-repetition scheduling (`+1d`, `+3d`, `+5d`, `+7d`), weakest-subject ranking, 3-day neglect alerting, local rule-based coaching, curriculum MCQ fallback (`CurriculumQuizBank`), and procedural ambient soundscapes—runs 100% deterministically on-device via `SharedPreferences` / `localStorage`, while synchronizing automatically over HTTP to **MongoDB**, **Atomic JSON Storage**, or **Cloudflare Workers KV**.
* **True Multi-Surface Enforcement**: Goes beyond web timers by shipping BOTH a **23.0 MB downloadable Native Android APK (`v1.0.6+7`, `/download`)** powered by Kotlin `AccessibilityService` + `UsageStatsManager` AND a **Chrome Extension (Manifest V3)** inside `studysprint/extension/` for browser domain, YouTube Shorts, and Instagram Reels blocking.
* **Complete Student → Peer → Parent Ecosystem**: Integrates **Class (`6–12`) &amp; Board/Entrance Exam (`CBSE`, `ICSE`, `JEE`, `NEET`, `CUET`, `Olympiad`)** profiles, custom cropped photo avatars, **Groq `llama-3.3-70b-versatile`** coaching &amp; post-chapter practice quizzes, ranked **Study Groups with WhatsApp deep-links**, a **Parent Progress Portal** with reward gating, and **HMAC-SHA256 verified Razorpay Test Mode** transactions across both web browsers and Android `WebView`.

---

## System Architecture Diagrams

### 2.1 Full-Stack End-to-End Architecture Diagram

<div align="center">
  <img src="docs/branding/system-architecture-diagram.svg" alt="StudySprint End-to-End Multi-Surface System Architecture Diagram" width="100%" />
</div>

### 2.2 Analytics, Graphs &amp; Dual Distraction Blocker Pipeline Diagram

<div align="center">
  <img src="docs/branding/distraction-blocker-and-analytics-flow.svg" alt="StudySprint Deterministic Analytics Pipeline, Custom Graphs and Dual Blocker Flow" width="100%" />
</div>

### 2.3 Multi-Surface Interactive Flow &amp; Sequence Diagrams

```mermaid
flowchart TD
    subgraph Client["1. Cross-Platform Flutter Client (Web PWA & Android APK)"]
        Entry["main.dart -> StudySprintApp (BouncingScrollPhysics, AnimatedSwitcher)"]
        Auth["AuthScreen (Login / SignUp / Student & Parent Demo / Class & Board)"]
        Shell["HomeShell (NavigationRail >=880px / 5-Tab Bottom NavigationBar)"]
        Tabs["OverviewTab | FocusTab | HistoryTab | PlanTab | GroupsTab | CoachTab | ParentTab"]
        State["StudyState (ChangeNotifier + Pomodoro Ticker + Optimistic Persistence)"]
        Engine["AnalyticsEngine + StudyDateUtils + StudyValidators + CurriculumQuizBank"]
        Charts["GoalRadialRing | DailyStudyChart | SubjectHoursChart | ConfidenceTrendChart | PomodoroRingPainter"]
        Prefs["StorageService (SharedPreferences / browser localStorage)"]
        Bridge["FocusGuardPlatform Conditional Export (focus_guard_web vs focus_guard_native)"]
    end

    subgraph AndroidNative["2. Native Android Kotlin Subsystem (studysprint.apk v1.0.6+7)"]
        MainAct["MainActivity (MethodChannel: studysprint/app_blocker)"]
        AccSvc["FocusAccessibilityService (TYPE_ACCESSIBILITY_OVERLAY + Shorts/Reels ViewId Blocker)"]
        FgSvc["FocusShieldService (ForegroundService + UsageStatsManager UsageEvents Polling)"]
        AudioEng["FocusAudioEngine (AudioTrack 22.05kHz Mono PCM Ambient Synthesizer)"]
        PayAct["RazorpayCheckoutActivity (Dark WebView + @JavascriptInterface + UPI Intent Router)"]
    end

    subgraph ChromeMV3["3. Chrome Extension (Manifest V3 Web-Presence Shield)"]
        BG["background.js Service Worker (tabs, storage, alarms)"]
        Popup["popup.html / popup.js (URL Constraint Validator + Workspace Sync)"]
        Blocked["blocked.html / blocked.js (CSP-Compliant Dark Redirect Screen)"]
    end

    subgraph EdgeCloud["4. Cloudflare Workers Edge Deployment (cf CLI + Vite Plugin)"]
        Assets["Workers Static Assets (build/web + /downloads/studysprint.apk)"]
        Worker["Edge REST & SSR Worker (cloudflare/src/index.ts)"]
        KV["Cloudflare Workers KV (STUDY_KV Namespace)"]
    end

    subgraph NodeOrigin["5. Node.js + Express 5 + MongoDB Backend (studysprint/server)"]
        Express["Express 5 REST & SSR Server (server/app.mjs)"]
        Store["WorkspaceStore (server/storage.mjs)"]
        Mongo[("MongoDB 'studysprint' DB\nworkspaces | users | shares | focus_status | groups")]
        JsonDB[("Atomic JSON Store (data/store.json)\nWrite Queue + .tmp -> fs.rename")]
    end

    subgraph External["6. AI, FinTech & Social Integrations"]
        Groq["Groq API (llama-3.3-70b-versatile Chat & JSON MCQ Mode)"]
        Razorpay["Razorpay Orders API v1 & Checkout (HMAC-SHA256 Test Mode)"]
        WhatsApp["WhatsApp Deep Links (wa.me / com.whatsapp) & OS Share Sheet"]
    end

    Entry --> Auth & Shell
    Shell --> Tabs --> State
    Tabs --> Charts
    State --> Engine & Prefs
    State <--> Bridge
    Bridge <--> MainAct
    MainAct --> AccSvc & FgSvc & AudioEng & PayAct
    State -. "REST Sync (X-Workspace-Id)" .-> Worker & Express
    BG -. "Poll GET /api/focus-status" .-> Worker & Express
    BG --> Popup & Blocked
    Worker --> KV & Assets
    Express --> Store
    Store -- "MONGODB_URI configured" --> Mongo
    Store -- "Zero-config fallback" --> JsonDB
    Worker & Express --> Groq & Razorpay
    Bridge --> WhatsApp
```

```mermaid
sequenceDiagram
    actor Student
    actor Parent
    participant UI as Flutter Focus / Plan / Groups UI
    participant Bridge as FocusGuardPlatform / MethodChannel
    participant Android as AccessibilityService & AudioTrack
    participant API as Workers KV / Express + MongoDB
    participant Ext as Chrome MV3 Extension
    participant AI as Groq LLaMA-3.3-70B / QuizBank
    participant Pay as Razorpay Test Checkout

    Student->>UI: Select "Lofi Chords", arm Focus Lock, click Start Sprint
    UI->>Bridge: startAmbientSoundscape("Lofi Chords") + setFocusShield(packages, blockShorts=true)
    Bridge->>Android: AudioTrack PCM stream + Accessibility overlay rules committed to prefs
    UI->>API: POST /api/focus-status (X-Workspace-Id)
    Ext->>API: GET /api/focus-status (chrome.tabs.onUpdated)
    Ext-->>Student: Intercepts instagram.com & youtube.com/shorts -> blocked.html
    Student->>UI: Complete Syllabus chapter -> auto-opens TopicQuizDialog
    UI->>AI: POST /api/quiz/generate (Class + Board calibrated)
    AI-->>Student: 3-6 MCQs -> scored -> mastery & confidence auto-updated
    Student->>UI: Share Group Invite (SS-10CBSE)
    UI->>Bridge: shareText(preferWhatsApp=true) -> launches wa.me / com.whatsapp
    Parent->>UI: Open Parent Portal -> Pay ₹199 (Test Mode)
    UI->>API: POST /api/pledge/create-order -> Pay -> POST /api/pledge/verify (HMAC-SHA256)
    API-->>Parent: Parent Pass Activated + Topic Scorecards + Reward Milestone Unlocked
```

### 2.4 Domain Entity-Relationship &amp; Validation Decision Diagrams

```mermaid
erDiagram
    WORKSPACE_DATA ||--|| STUDENT_PROFILE : owns
    WORKSPACE_DATA ||--|{ STUDY_SESSION : contains
    WORKSPACE_DATA ||--|{ SYLLABUS_TOPIC : tracks
    WORKSPACE_DATA ||--|{ EXAM_TARGET : counts_down
    WORKSPACE_DATA ||--|{ TIMETABLE_BLOCK : plans
    WORKSPACE_DATA ||--|{ TOPIC_QUIZ_ATTEMPT : records
    WORKSPACE_DATA ||--|{ BLOCKED_APP_RULE : enforces
    WORKSPACE_DATA ||--|| FOCUS_PLEDGE : stakes
    WORKSPACE_DATA ||--|| PARENT_PORTAL_CONFIG : configures
    STUDY_GROUP ||--|{ GROUP_MEMBER : ranks
    STUDY_GROUP ||--|{ GROUP_MESSAGE : streams

    STUDENT_PROFILE {
        string name
        string studentClass
        string boardOrExam
        string role
        string email
        string avatarData
        bool isLoggedIn
        bool profileCustomized
    }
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
    BLOCKED_APP_RULE {
        string id
        string appName
        string identifier
        string category
        bool blockedDuringFocus
        int dailyLimitMinutes
        int usedMinutesToday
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
        int points_computed
    }
```

```mermaid
flowchart LR
    In["New/Edited Study Session"] --> Val{"StudyValidators\nDate valid? <= Today?\nSubject 2-50 chars?\nMinutes 1-1440? Conf 1-5?"}
    Val -- Fails --> Err["Inline Form Error / Server HTTP 400"]
    Val -- Passes --> Engine["AnalyticsEngine.compute\nRolling [today - 6d, today]"]
    Engine --> Neg{"daysSinceStudied >= 3?"}
    Neg -- Yes --> Warn["SmartAlert: Revision Reminder\n(>=5d critical, 3-4d warning)"]
    Engine --> Goal{"last7DaysHours < goalHours?"}
    Goal -- Yes --> Short["SmartAlert: Weekly Target Gap"]
    Engine --> Exam{"Exam within 0-7 days?"}
    Exam -- Yes --> ExAlert["SmartAlert: Upcoming Exam (Xm/day)"]
    Engine --> SRS{"Latest Confidence Rating"}
    SRS -- "1 or 2" --> D1["Spaced Repetition: +1 Day (Urgent)"]
    SRS -- "3" --> D3["Spaced Repetition: +3 Days"]
    SRS -- "4" --> D5["Spaced Repetition: +5 Days"]
    SRS -- "5" --> D7["Spaced Repetition: +7 Days"]
```

---

## Exhaustive MVP Catalog

Every single MVP and micro-feature below exists cleanly in the repository, is connected across UI, state, native/browser bridges, and backends, and can be traced directly to source files.

### 3.1 Core Academic &amp; Validation MVPs (`F1–F6`)

1. **`F1` — Add Study Session with Calendar &amp; Bounds Integrity (`SessionEditorSheet`)**:
   * Captures **Date** (`YYYY-MM-DD`, with native Material `showDatePicker`), **Subject** (1-tap chips populated dynamically from `knownSubjects` including `Maths`, `Science`, `English`, `History`, `Physics`, `Computer Science`, plus custom subject input), **Topic** (optional), **Minutes** (`1–1440`), **Confidence (`1–5`)** (`Very Low`, `Low`, `Medium`, `Good`, `High`), and **Concept Tag** (`None`, `Needs Practice`, `Formula Weak`, `Solved Mock`).
   * **Strict Validation Parity** (`StudyValidators` on client + `validateSessionInput` on both Express 5 &amp; Cloudflare Worker): rejects blank/whitespace subjects, subjects `&lt; 2` or `&gt; 50` chars, `0` / negative / non-integer / `&gt; 1440` minutes, invalid calendar dates (e.g., `2026-02-30`, non-leap `2026-02-29`, `2026-04-31`, out-of-range years), and future study dates (`daysBetween(today, date) &gt; 0`), returning inline validation messages or `HTTP 400`.
2. **`F2` — Editable Weekly Goal &amp; Target Tracking (`OverviewTab`)**:
   * Clickable `Weekly Goal` KPI card &amp; `Edit Goal` button launch a goal modal validating hours `(0, 168]` (`StudyValidators.validateWeeklyGoalHours`, rejecting `NaN`, `Infinity`, `&lt;= 0`, `&gt; 168`) with 1-tap `6h`, `10h`, `14h`, `20h` preset chips.
3. **`F3` — Exact Rolling 7-Day Window Analytics (`AnalyticsEngine.compute`)**:
   * "This Week" strictly equals `[today - 6 calendar days, today]` (`0 <= StudyDateUtils.daysBetween(entryDate, todayIso) <= 6`) normalized via `DateTime.utc(...)` so DST clock changes never distort calculations. Compute metrics update total 7-day hours, remaining goal hours, daily breakdown, and per-subject share.
4. **`F4` — Deterministic Weakest Subject Detection**:
   * Ranks subjects deterministically by lowest `avgConfidence` -> lowest `latestConfidence` -> lowest `totalMinutes` -> alphabetical tie-breaker, displaying the weakest subject on Overview KPI cards, `Weakest Subject Alert`, and 1-tap `Quiz <Subject>` CTA.
5. **`F5` — 3-Day Subject Neglect, Shortfall &amp; Exam Proximity Smart Alerts (`AnalyticsEngine.computeAlerts`)**:
   * Automatically flags subjects unstudied for `&gt;= 3` calendar days (`warning` for `3–4` days, `critical` for `&gt;= 5` days), flags weekly hour shortfall (`remainingHours &gt; 0.05`), alerts exams within `0–7` days (`critical` if `&lt;= 3` days left), and immediately clears neglect alerts the moment a qualifying session for that subject is logged. Each alert includes a 1-tap `Revise` button that jumps to `FocusTab` pre-configured for that subject.
6. **`F6` — Full History Log with Search, Multi-Filter, Inline Edit, Undo Delete &amp; CSV Export (`HistoryTab`)**:
   * Displays sessions **newest-first** (`date` descending, tie-broken by `createdAt` descending).
   * **5 Combined Filters**: Live search across `subject + topic + tag`, `Subject` dropdown, `Concept / Tag` dropdown (including a specialized **`Weak Concepts`** smart virtual filter returning sessions where `confidence <= 2` OR tag is `Needs Practice` / `Formula Weak`), `From Date` &amp; `To Date` bounds, and `All / Last 7 Days / Last 30 Days` choice presets + `Clear Filters`.
   * **CRUD + Export**: Per-session `Quiz` launcher, modal `Edit`, instant `Delete` with Material **`Undo` Snackbar** restoring deleted sessions cleanly, and **RFC-safe CSV export** (`studysprint_sessions.csv` blob download on Web or clipboard fallback natively).

---

### 3.2 All 7 Custom Data Visualizations, Graphs &amp; Progress Gauges

StudySprint renders **7 custom, responsive, WCAG-accessible charts and meters** without heavy third-party charting dependencies (`lib/widgets/charts.dart` &amp; `lib/widgets/premium_ui.dart`):

| # | Visualization Widget / Painter | File Location | Visual Behavior &amp; Data Driven |
| :--- | :--- | :--- | :--- |
| **1** | **`GoalRadialRing`** (`_RadialGaugePainter`) | [`premium_ui.dart`](studysprint/lib/widgets/premium_ui.dart) | Animated `TweenAnimationBuilder<double>` (`480ms`, `Curves.easeOutCubic`) 2D `CustomPaint` circular gauge with bright lime progress arc and rounded cap inside Hero `GlassCard`, `PlanTab` syllabus card, and `ParentTab`. |
| **2** | **`DailyStudyChart`** (7-Day Column Bar Graph) | [`charts.dart`](studysprint/lib/widgets/charts.dart) | 7-day rolling vertical bar histogram (`M T W T F S S` ending on `Today`), dynamic `maxMins` scaling, `280ms` `AnimatedContainer` bar heights, zero-minute baseline stubs, text-scale-adaptive container height (`textScaler`), and distinct lime highlight on `Today`. |
| **3** | **`SubjectHoursChart`** (Horizontal Subject Bar Chart) | [`charts.dart`](studysprint/lib/widgets/charts.dart) | Interactive **`SegmentedButton` (`7 Days` vs. `All Time`)** switcher ranking subjects descending by study minutes, rendering proportional rounded fill bars and formatted `Xh Ym` badges. |
| **4** | **`ConfidenceTrendChart`** (`_LineChartPainter`) | [`charts.dart`](studysprint/lib/widgets/charts.dart) | Multi-session chronological line graph (`1–5` Y-axis) with subject filter dropdown (`All` or specific subject), dashed horizontal baseline grid at ratings `1`, `3`, `5`, lime vertical `LinearGradient` area fill under curve, stroked circular vertices, and spoken `Semantics` summary. |
| **5** | **`ConfidenceDotBar`** (5-Dot Mastery Meter) | [`premium_ui.dart`](studysprint/lib/widgets/premium_ui.dart) | Semantic 5-dot inline rating meter (`8px` circular badges) color-coded by mastery (`&lt;= 2` crimson danger, `3` amber warning, `&gt;= 4` lime success) shown inside History session cards. |
| **6** | **`PomodoroRingPainter`** (Sprint Dial Gauge) | [`charts.dart`](studysprint/lib/widgets/charts.dart) | `224x224` SweepGradient countdown arc (`brandLime -> crispWhite -> brandLime`) around `tabularFigures` `MM:SS` readout, radiating a `MaskFilter.blur` emerald ambient glow when active. |
| **7** | **`UsageMeterBar` &amp; Planned-vs-Actual Bars** | [`premium_ui.dart`](studysprint/lib/widgets/premium_ui.dart) / [`plan_tab.dart`](studysprint/lib/screens/plan_tab.dart) | Real-time screen-time budget consumption bars in `FocusTab` (turning `#FF7B7B` when daily limit hit) plus 7-Day Actual-vs-Planned `LinearProgressIndicator` bars in `PlanTab` and Group Goal target bars in `GroupsTab`. |

---

### 3.3 Native Android APK Blocker &amp; Chrome MV3 Extension Suite

<table>
  <tr>
    <td width="50%" valign="top">
      <h4>Android Native Distraction Blocker APK (<code>studysprint.apk</code> &bull; <code>v1.0.6+7</code> &bull; <code>23.0 MB</code>)</h4>
      <ul>
        <li><strong>Direct Distribution Page (<a href="https://studysprint.developermeetratwani.workers.dev/download"><code>/download</code></a>)</strong>: Serves the packaged release binary (<code>24,125,769</code> bytes at <code>web/downloads/studysprint.apk</code>) with step-by-step setup instructions and <code>application/vnd.android.package-archive</code> headers.</li>
        <li><strong>Zero-Latency Accessibility Blocker (<code>FocusAccessibilityService.kt</code>)</strong>: Uses <code>TYPE_ACCESSIBILITY_OVERLAY</code> on window state/content changes to draw a full-screen StudySprint shield lock UI over distracting apps instantly, with <code>Return to StudySprint</code> and <code>Exit App to Home</code> (<code>GLOBAL_ACTION_HOME</code>) actions.</li>
        <li><strong>Granular Shorts &amp; Reels Node Inspection</strong>: Scans live accessibility view trees via <code>findAccessibilityNodeInfosByViewId</code> matching <code>com.google.android.youtube:id/reel_recycler</code>, <code>reel_watch_fragment_root</code>, <code>shorts_player_view</code>, <code>com.instagram.android:id/clips_viewer_view_pager</code>, and <code>clips_tab</code>—blocking short-form loops while keeping educational long-form YouTube videos playable.</li>
        <li><strong>Foreground UsageStats Backup (<code>FocusShieldService.kt</code>)</strong>: Persistent <code>ForegroundService</code> polling <code>UsageEvents</code> via <code>UsageStatsManager</code> + <code>APP_SYNONYMS</code> mapping (Instagram, YouTube, Shorts, Snapchat, WhatsApp, Facebook, Twitter/X, Reddit, PUBG/BGMI, Free Fire, Telegram, Discord, Netflix) stored in <code>studysprint_shield_prefs</code>.</li>
        <li><strong>Android 13/14+ Restricted Settings Self-Help UI</strong>: <code>FocusTab</code> displays live permission telemetry (<code>Accessibility · Usage · Overlay</code>) and provides 1-tap buttons for <code>1. Enable Accessibility Shield</code>, <code>Open App Info (Restricted Fix)</code>, <code>2. Usage Access</code>, <code>3. Display Over Apps</code>, and <code>Recheck</code>.</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h4>Desktop Chrome Extension (Manifest V3 Web-Presence Blocker)</h4>
      <ul>
        <li><strong>Strict Manifest V3 Spec (<code>studysprint/extension/</code>)</strong>: Runs <code>background.js</code> as an ephemeral MV3 service worker requesting minimal permissions (<code>tabs</code>, <code>storage</code>, <code>alarms</code>) and host permissions for both local Express (<code>http://localhost:4000/*</code>) and production Edge (<code>https://studysprint.developermeetratwani.workers.dev/*</code>).</li>
        <li><strong>Workspace-Synchronized Tab Interception</strong>: Polls <code>GET /api/focus-status</code> using your <code>X-Workspace-Id</code> header whenever <code>chrome.tabs.onUpdated</code> triggers.</li>
        <li><strong>Domain &amp; URL Path Filtering (<code>extractDomains</code> &amp; <code>isDistractingUrl</code>)</strong>: Parses comma/dot-delimited target entries (defaulting to <code>instagram.com</code>, <code>snapchat.com</code>, <code>reddit.com</code>, <code>x.com</code>, <code>twitter.com</code>) AND explicitly intercepts <code>youtube.com/shorts</code> + <code>instagram.com/reels</code> when <code>status.blockShorts</code> is active.</li>
        <li><strong>CSP-Strict Accessible UI</strong>: Redirects blocked URLs to <code>blocked.html?subject=&lt;SprintSubject&gt;</code> (dark forest theme, high contrast, <code>forced-colors: active</code> media support, 1-click return button) paired with <code>popup.html</code> / <code>popup.js</code> featuring HTML5 Constraint Validation + <code>aria-invalid</code> error feedback.</li>
      </ul>
    </td>
  </tr>
</table>

```bash
# Install Chrome Extension Locally (Manifest V3):
# 1. Open chrome://extensions -> enable "Developer mode"
# 2. Click "Load unpacked" -> select studysprint/extension/
# 3. Click StudySprint Shield extension icon -> enter API URL + optional Workspace ID
```

---

### 3.4 Deep-Dive Product &amp; Engineering Specs for All 28 Implemented MVPs (`MVP-01` to `MVP-28`)

Every feature below—from the core academic engine to the smallest UI/UX micro-interaction—is broken down into **Problem Solved**, **Detailed Workflow &amp; Logic**, and **Code/API Mapping**.

#### Track A — Core Study Planner, Validation &amp; Analytics (`MVP-01` to `MVP-06`)

* **`MVP-01` — Strict Study Session Logger &amp; Calendar Gatekeeper (`F1`)**
  * **Problem Solved**: Prevents corrupted study analytics caused by zero-minute logs, blank subjects, rolled-over impossible dates (`2026-02-30`), or future-dated entries.
  * **How It Works**: Opening `+ Log Session` (`HomeShell` / `OverviewTab`) launches `SessionEditorSheet`, capturing **Date** (`YYYY-MM-DD` + native `showDatePicker`), **Subject** (1-tap chips for `Maths`, `Science`, `English`, `History`, `Physics`, `Computer Science` or custom text), optional **Topic**, **Minutes**, **Confidence (`1–5`)** (`Very Low` to `High`), and **Concept Tag** (`None`, `Needs Practice`, `Formula Weak`, `Solved Mock`). Both client (`StudyValidators`) and server (`validateSessionInput`) enforce `2–50` non-blank characters, whole integers `1–1440`, real Gregorian calendar geometry (`2000–2100`, catching non-leap `2026-02-29` and `2026-04-31`), and `date <= today`, rejecting violations inline or with `HTTP 400`.
  * **Files**: `lib/widgets/session_editor_sheet.dart`, `lib/core/validators.dart`, `server/app.mjs`, `cloudflare/src/index.ts`.

* **`MVP-02` — Editable Weekly Study Goal &amp; Pacing Target (`F2`)**
  * **Problem Solved**: Gives students an adaptive weekly benchmark instead of static hardcoded targets.
  * **How It Works**: Clicking the `Weekly Goal` KPI card or `Edit Goal` button on `OverviewTab` opens an interactive dialog pre-populated with current target hours and 1-tap `6h`, `10h`, `14h`, and `20h` choice chips. `StudyValidators.validateWeeklyGoalHours` accepts decimals strictly within `(0, 168]` hours (rejecting `NaN`, `Infinity`, `&lt;= 0`, `&gt; 168`) and immediately recomputes remaining hours, completion percentage (`GoalRadialRing`), and Coach daily pace recommendations.
  * **Files**: `lib/screens/overview_tab.dart`, `lib/state/study_state.dart` (`updateWeeklyGoal`).

* **`MVP-03` — DST-Immune Rolling 7-Day Window Engine (`F3`)**
  * **Problem Solved**: Avoids timezone drift and Sunday-reset bugs when measuring weekly study consistency.
  * **How It Works**: Defines "This Week" strictly as the inclusive 7-calendar-day window `[today - 6 days, today]`. `StudyDateUtils.daysBetween` parses local dates and converts both endpoints into `DateTime.utc(...)` before taking `.inDays`, making window filtering (`0 <= diff <= 6`) completely immune to Daylight Saving Time transitions and server UTC offsets (Edge/Express backends adjust `localTodayIso` up to `UTC+14:00` so IST/APAC "today" logs never fail as "future dates").
  * **Files**: `lib/core/date_utils.dart`, `lib/services/analytics_engine.dart`.

* **`MVP-04` — Deterministic Weakest Subject Detection &amp; One-Tap Remediation (`F4`)**
  * **Problem Solved**: Highlights hidden low-confidence subjects before exams instead of letting students over-study strong subjects.
  * **How It Works**: `AnalyticsEngine.compute` aggregates per-subject metrics (`totalMinutes`, `last7DaysMinutes`, `sessionCount`, `avgConfidence`, `minConfidence`, `latestConfidence`, `daysSinceStudied`) and sorts deterministically by ascending `avgConfidence`, then ascending `latestConfidence`, then ascending `totalMinutes`. The detected weakest subject drives the `Weakest Subject` KPI card (tinted red if `&lt; 3.0`), surfaces a targeted alert banner, and enables a 1-tap **`Quiz &lt;Subject&gt;`** button directly on the Overview Hero `GlassCard`.
  * **Files**: `lib/services/analytics_engine.dart`, `lib/screens/overview_tab.dart`.

* **`MVP-05` — Multi-Rule Smart Alerts with Auto-Resolution (`F5`)**
  * **Problem Solved**: Warns students immediately when habits drift and rewards them by clearing alerts upon action.
  * **How It Works**: `AnalyticsEngine.computeAlerts` evaluates three live channels: **(a) Neglect Alerts** flagging any subject with `daysSinceStudied >= 3` (`warning` at `3–4` days, `critical` at `&gt;= 5` days, showing top 2 neglect warnings—or a green `Balanced Routine` card when every subject is current), **(b) Weekly Goal Gap** showing exact remaining hours (`warning` vs `Weekly Goal Reached`), and **(c) Upcoming Exam Alerts** for exams within `0–7` days (`critical` if `&lt;= 3` days). Logging a new session for a neglected subject clears its warning instantaneously, and each alert exposes a 1-tap **`Revise`** button that configures and starts `FocusTab` for that subject.
  * **Files**: `lib/services/analytics_engine.dart`, `lib/screens/overview_tab.dart`.

* **`MVP-06` — Searchable History, Smart `Weak Concepts` Filter, Inline Edit, Undo Delete &amp; CSV Export (`F6`)**
  * **Problem Solved**: Makes historical revision lookup effortless and protects users from accidental data loss.
  * **How It Works**: Renders sessions newest-first (`date` desc, `createdAt` desc) with friendly relative labels (`Today`, `Yesterday`, `D Mon YYYY`). Combines 5 live filters: substring search (`subject + topic + tag`), `Subject` dropdown, `Concept / Tag` dropdown—including a smart **`Weak Concepts`** filter returning entries with `confidence <= 2` or tagged `Needs Practice` / `Formula Weak`—`From/To Date` text filters, and `All / Last 7 Days / Last 30 Days` presets. Each row supports `Quiz`, modal `Edit`, and `Delete` with a Material **`Undo` Snackbar** calling `restoreSession()`. Clicking `Export CSV` invokes `buildCsvExport()` to download `studysprint_sessions.csv` (or copy CSV to clipboard on non-web targets).
  * **Files**: `lib/screens/history_tab.dart`, `lib/state/study_state.dart`.

#### Track B — Visual Analytics &amp; Custom Graphs (`MVP-07` to `MVP-10`)

* **`MVP-07` — Animated Radial Goal &amp; Syllabus Completion Ring (`GoalRadialRing`)**
  * **How It Works**: Uses `TweenAnimationBuilder<double>` (`480ms`, `Curves.easeOutCubic`) wrapped in `RepaintBoundary` driving `_RadialGaugePainter` (`CustomPainter`) to render rounded lime progress arcs across the Overview Hero card, `PlanTab` syllabus mastery header, and `ParentTab` status card.

* **`MVP-08` — 7-Day Daily Consistency Bar Graph (`DailyStudyChart`)**
  * **How It Works**: Plots 7 vertical rounded bars (`M T W T F S S` ending with highlighted `Today`) across `[today - 6d, today]`, dynamically scaled against `max(60, peakMinutes)` with smooth `280ms` `AnimatedContainer` transitions, minute labels scaled via `FittedBox`, and `MediaQuery.textScalerOf` height expansion so `2.0x` large fonts never clip.

* **`MVP-09` — Interactive Subject Hours Breakdown Graph (`SubjectHoursChart`)**
  * **How It Works**: Horizontal rounded bar chart with an embedded **`SegmentedButton` (`7 Days` vs. `All Time`)** toggle that re-sorts and animates proportional bars and `Xh Ym` readouts across all studied subjects.

* **`MVP-10` — Chronological Confidence Progression Line Chart (`ConfidenceTrendChart`)**
  * **How It Works**: Custom `_LineChartPainter` renders longitudinal confidence trajectory (`1–5` Y-axis with dashed reference lines at `1`, `3`, and `5`), lime linear-gradient area fill beneath the curve, stroked circular session markers, an interactive Subject dropdown filter (`All` + per-subject curves), and spoken `Semantics` summaries for screen readers.

#### Track C — Deep-Work Timer, Ambient Audio &amp; Dual Blocker Suite (`MVP-11` to `MVP-18`)

* **`MVP-11` — Pomodoro Countdown Dial &amp; 1-Tap Sprint Logger**
  * **How It Works**: `224x224` `PomodoroRingPainter` (with glowing `MaskFilter.blur` aura while active) + `tabularFigures` `MM:SS` readout. Includes `15m / 25m / 45m / 50m` presets, Subject dropdown, Start/Pause/Reset controls, confidence selector (`1–5`), and 1-tap **`Log Sprint`** persisting elapsed minutes, topic, confidence, and measured `focusIntegrity` directly to session history.

* **`MVP-12` — Browser Tab/App Switch Integrity Engine &amp; Switch Simulator**
  * **How It Works**: Combines Web `document.visibilitychange` (`focus_guard_web.dart`) and native `WidgetsBindingObserver.didChangeAppLifecycleState` (`HomeShell`) to count mid-sprint app/tab leaves whenever **Focus Lock** (`Strict Mode`) is active. Automatically plays a focus chime (`playFocusChime`), updates **`Focus Integrity %`** (`(100 - sprintDistractions * 8).clamp(20, 100)`), and provides a **`Test Switch Alert`** button while running for instant UX testing.

* **`MVP-13` — Native Android APK OS-Level App Blocker (`FocusAccessibilityService.kt`)**
  * **How It Works**: Distributed via `/download` (`studysprint.apk`, `v1.0.6+7`, `23.0 MB`). Listens to real-time `AccessibilityEvent` foreground package transitions and compares against expanded target package IDs (`FocusShieldService.loadShieldRules`). On match, draws a full-screen `WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY` shield banner displaying the current sprint subject with **`Return to StudySprint`** and **`Exit App to Home`** (`GLOBAL_ACTION_HOME`) actions—bypassing `SYSTEM_ALERT_WINDOW` background restrictions reliably.

* **`MVP-14` — Granular YouTube Shorts &amp; Instagram Reels Node Inspector + YouTube Study Mode**
  * **How It Works**: Rather than blocking all of YouTube (which hurts students watching lectures), `FocusAccessibilityService` recursively queries `AccessibilityNodeInfo.findAccessibilityNodeInfosByViewId` for `com.google.android.youtube:id/reel_recycler`, `reel_watch_fragment_root`, `shorts_player_view`, `com.instagram.android:id/clips_viewer_view_pager`, and `clips_tab`, locking **only vertical Shorts/Reels feeds**. On the UI, `FocusTab` groups **YouTube Study Mode** with 3 dedicated switches: `Block Reels & YouTube Shorts`, `Block Homepage Feed`, and `Only Study Channels`.

* **`MVP-15` — Always-On Foreground Shield, Per-App Daily Usage Bars, Self-Help Wizard &amp; Block Preview**
  * **How It Works**: `FocusShieldService.kt` runs a `ForegroundService` (`NOTIFICATION_ID = 4102`) polling `UsageStatsManager.queryEvents(...)`, using `APP_SYNONYMS` to map natural keywords (`instagram`, `shorts`, `snapchat`, `whatsapp`, `facebook`, `x.com`, `reddit`, `pubg`, `bgmi`, `freefire`, `games`, `telegram`, `discord`, `netflix`) into exact Android package IDs persisted in `studysprint_shield_prefs`. Includes an **Always-On App Blocker** toggle (locks apps even when timer is paused), 5 pre-seeded apps with **`UsageMeterBar`** daily-budget meters (`usedMinutesToday / dailyLimitMinutes`), custom distracting app/domain adder, reclaimed-time badge (`minutesReclaimed` `"saved"`), an interactive **`Dialog.fullscreen` Shield Preview** per app, and a 3-button **Android 13/14+ Restricted Settings Fix** wizard (`1. Enable Accessibility Shield`, `Open App Info (Restricted Fix)`, `2. Usage Access`, `3. Display Over Apps`, `Recheck`).

* **`MVP-16` — Desktop Chrome Extension Web-Presence Blocker (Manifest V3)**
  * **How It Works**: Packaged in `studysprint/extension/` (`manifest.json` MV3, `background.js`, `popup.html`/`popup.js`, `blocked.html`/`blocked.js`). On `chrome.tabs.onUpdated`, `fetchFocusState()` queries `GET /api/focus-status` with `X-Workspace-Id` against either `http://localhost:4000/*` or `https://studysprint.developermeetratwani.workers.dev/*`. `isDistractingUrl` checks `extractDomains()` (defaulting to `instagram.com`, `snapchat.com`, `reddit.com`, `x.com`, `twitter.com`) plus `youtube.com/shorts` and `instagram.com/reels`, redirecting matched tabs to `blocked.html?subject=...`.

* **`MVP-17` — Mid-Sprint Mind Dump Scratchpad (`Park Distractions`)**
  * **How It Works**: Allows students to jot intrusive temptations (`"Reply to friend after sprint..."`) inside `FocusTab` (`addMindDumpNote` / `removeMindDumpNote`), offloading working-memory urges without leaving the timer screen.

* **`MVP-18` — Offline Zero-Asset Procedural Ambient Focus Soundscapes**
  * **How It Works**: Generates 5 calming soundtracks (**`Lofi Chords`**, **`Soft Rain`**, **`Forest Wind`**, **`Deep Focus 40Hz`**, **`White Noise`**) plus `No Music` in real time using zero external MP3s. **Web** uses Web Audio API (`AudioContext` + `GainNode` + `AudioBuffer` filtered noise/oscillators) in `focus_guard_web.dart`; **Android APK** streams daemon-thread `ShortArray` 16-bit mono PCM buffers (`22,050 Hz`) via `AudioTrack` (`FocusAudioEngine.kt`), complete with an `AnimatedSize` live Volume Slider (`0.1–1.0`) and `Stop` button.

#### Track D — Syllabus, Spaced Repetition, Exams, Timetable &amp; Gamification (`MVP-19` to `MVP-23`)

* **`MVP-19` — Subject → Chapter Syllabus Tree with Auto-Quiz on Completion**
  * **How It Works**: Manages per-chapter completion &amp; `1★–5★` confidence inside `PlanTab` with a live `GoalRadialRing` completion percentage. Toggling a chapter checkbox from unchecked to completed **automatically opens `TopicQuizDialog`** on that exact chapter so completion is verified with active recall.

* **`MVP-20` — Confidence-Driven Spaced Repetition Revision Queue**
  * **How It Works**: `AnalyticsEngine.computeRevisionQueue` reads the latest session per subject and assigns dynamic memory-retention intervals: confidence `1–2` = `+1 day`, `3` = `+3 days`, `4` = `+5 days`, `5` = `+7 days`. Sorts most overdue items to the top with semantic status pills (`Overdue Xd`, `Due Today`, `In Xd`) and 1-tap `Revise` sprint triggers.

* **`MVP-21` — Exam Countdowns &amp; Daily Study Minute Target Calculator**
  * **How It Works**: `PlanTab` creates future/today-validated `ExamTarget` entries (`StudyValidators.validateExamDate`), renders circular days-remaining badges (`Xd` / `Today!`), and injects proximity reminders (`aim for Xm/day`) into `OverviewTab` alerts &amp; AI Coach tips.

* **`MVP-22` — Weekly Mon–Sun Timetable with Planned-vs-Actual Tracking**
  * **How It Works**: Schedules weekday blocks (`Mon–Sun` + subject + target minutes) rendered as deletable `Chip` tags, automatically computing **`7-Day Actual vs Planned Minutes`** progress bars (`LinearProgressIndicator`) turning lime when weekly target is met.

* **`MVP-23` — Study Streak Engine, Focus Coins &amp; 5 Mastery Badges**
  * **How It Works**: `_computeStreak` counts contiguous study calendar days backward from today (or yesterday if today isn't logged yet). Unlocks 5 achievement cards inside `CoachTab` (`First Sprint`, `3-Day Consistency`, `Weekly Target Hit`, `Deep Focus Guard`, `Comeback Kid`) alongside the student's `focusCoins` balance.

#### Track E — AI Coach, Curriculum Quizzes, Social Squads, Parent Portal &amp; Checkout (`MVP-24` to `MVP-28`)

* **`MVP-24` — Hybrid Groq LLaMA-3.3-70B + Deterministic Rule-Based AI Coach**
  * **How It Works**: `CoachTab` pairs zero-key instant prioritization (`AnalyticsEngine.computeLocalCoach` recommending exact subject + sprint duration + actionable tips) with interactive prompt queries (`POST /api/coach/ask`) powered by Groq `llama-3.3-70b-versatile` fed live 7-day workspace context, seamlessly falling back offline if no key is configured.

* **`MVP-25` — Class &amp; Board-Calibrated Post-Study Topic Quiz Engine**
  * **How It Works**: Triggered from `PlanTab`, `OverviewTab`, `HistoryTab`, or chapter completion. `TopicQuizDialog` invokes `POST /api/quiz/generate` (Groq JSON mode calibrated to `Class 6..12` / `Dropper` and `CBSE`, `ICSE`, `State Board`, `JEE`, `NEET`, `CUET`, `Olympiad`), with offline `CurriculumQuizBank.generate` backup across Maths, Science (Physics/Chemistry/Biology), Computer Science, English, and general topics. Grades each question interactively with detailed explanations and saves `TopicQuizAttempt` scores directly to Parent &amp; Group metrics.

* **`MVP-26` — Study Groups, Top-3 Live Room Podium, Ranked Leaderboard &amp; WhatsApp Invites**
  * **How It Works**: `GroupsTab` enables creating custom groups, joining via code or `?group=CODE` URL, monitoring real-time `X studying now` status, competing inside the visual **`_StudyRoomPodium`** (`#2` silver / `#1` `starGold` crown / `#3` lime) + ranked leaderboard (`points = weeklyMinutes + (quizAvgPercent * 2) + (streakDays * 15)`), sending 1-tap quick-reply ActionChips or custom messages in **Study Together Check-ins**, and launching direct **WhatsApp (`wa.me` / `com.whatsapp`)** or OS Share Sheet invites.

* **`MVP-27` — Salted Crypto Auth, Guest Demo Launcher &amp; `144x144` Cropped Account Avatars**
  * **How It Works**: `AuthScreen` and SSR `/auth`, `/login`, `/signup` validate emails &amp; passwords with a live strength meter and Show/Hide toggle, storing hashed credentials (`PBKDF2-SHA256` `100k` rounds on Cloudflare Workers; `scryptSync` + `timingSafeEqual` on Express 5). Captures Role (`Student`/`Parent`), Class, Board/Exam, and Profile Avatar—supporting 5 `kAvatarPresets` or photo upload compressed client-side into **`144x144` square JPEG Data URIs** via HTML5 `<canvas>` (Web) and Kotlin `Bitmap.createScaledBitmap` (`MainActivity.cropAndEncodeBase64`). Includes 1-click **Student / Parent Demo** entry (`SampleData.createRiyaSample()`).

* **`MVP-28` — Parent Progress Portal, Reward Milestone Gate, Read-Only Share Links &amp; Dual-Mode Razorpay Checkout**
  * **How It Works**: `ParentTab` displays a `PASS ACTIVE` vs `PREVIEW` badge, `GoalRadialRing`, 4-tile **Weekly Student Snapshot** (`Hours (7 Days)`, `Topic Quiz Avg`, `Focus Integrity`, `Weakest Subject`), Attention Needed alerts, editable Reward Goal, scored topic quiz cards, Copy/WhatsApp weekly reports, and an automatic **Reward Milestone Gate** (`Reward Unlocked!` when `weeklyGoal >= 100%` AND `avgQuizPercent >= 75%`). Unlocks `₹199/Month` / `₹499/Term` passes or Focus Pledges (`₹50 / ₹100 / ₹250`, awarding `+50` &amp; `+100 Focus Coins`) via Razorpay Orders API (`v1/orders`) + HMAC-SHA256 verification (`/api/pledge/verify`) rendered cleanly via `checkout.js` (Web) and `RazorpayCheckoutActivity` (`WebView` + UPI intent router on Android APK). Also includes anonymous read-only **`/share/:shareId`** SSR progress pages.

---

### 3.5 Offline Procedural Ambient Soundscape DSP Engine

StudySprint requires **zero downloadable MP3/WAV audio assets**—synthesizing soothing study soundscapes in real time on both platforms:
* **Tracks Available**: `No Music`, `Lofi Chords`, `Soft Rain`, `Forest Wind`, `Deep Focus 40Hz`, and `White Noise` with live volume control (`0.1` to `1.0`) and 1-tap `Stop`.
* **Web Implementation (`focus_guard_web.dart`)**: Uses browser `AudioContext`, master `GainNode`, procedural `AudioBuffer` white/brown-filtered noise + ambient chord oscillators with smooth `setTargetAtTime` transitions.
* **Android APK Implementation (`FocusAudioEngine.kt`)**: Spawns a daemon thread (`FocusAudioThread`) synthesizing 16-bit mono PCM `ShortArray` frames at `22,050 Hz` streamed via Android `AudioTrack` (`AudioAttributes.USAGE_MEDIA`, `AudioTrack.MODE_STREAM`).

---

### 3.6 AI Coach, Class/Board Quiz Engine, Social Squads &amp; Parent Portal

* **AI Provider (`llama-3.3-70b-versatile` via Groq)**: Both Cloudflare Workers (`src/index.ts`) and Express 5 (`server/app.mjs`) call Groq Chat Completions using live workspace metrics (`last7DaysHours`, `goalHours`, `weakestSubject`) for `/api/coach/ask` and strict JSON mode for `/api/quiz/generate`.
* **Zero-Key Deterministic Resilience**: If `GROQ_API_KEY` is omitted or offline, StudySprint falls back cleanly to `AnalyticsEngine.computeLocalCoach` and `CurriculumQuizBank.generate` (tailored offline MCQs scaled to `Class 6–12` vs `JEE`/`NEET`/`Olympiad`).

---

### 3.7 Razorpay Test Mode Checkout, Focus Coins &amp; Account Avatar System

* **Dual-Mode Razorpay Test Checkout**:
  1. Client calls `POST /api/pledge/create-order` (`INR 10–5000` clamped). Backend calls `https://api.razorpay.com/v1/orders` with Basic Auth (`RAZORPAY_KEY_ID:RAZORPAY_KEY_SECRET`), returning `{ mode: 'razorpay_test', orderId, keyId, amountPaise }` (or graceful sandbox fallback).
  2. On **Web**, `focus_guard_web.dart` opens Razorpay's official JS modal (`https://checkout.razorpay.com/v1/checkout.js`). On **Android APK**, `MainActivity.kt` launches `RazorpayCheckoutActivity.kt` hosting Razorpay Checkout inside a dark-mode Android `WebView` with `@JavascriptInterface` completion callbacks and UPI intent delegation (`Intent.ACTION_VIEW`).
  3. Client verifies payment cryptographically via `POST /api/pledge/verify` using constant-time HMAC-SHA256 (`orderId|paymentId`).
* **Custom Account Avatar Compression (`UserAvatar`)**: Compresses uploaded photos client-side into square **`144x144` JPEG base64 Data URIs** via HTML `<canvas>` (`image/jpeg`) on Web and `Bitmap.createScaledBitmap` (`JPEG` quality `82`) on Android, alongside 5 high-contrast presets (`Forest Lime`, `Ocean Sky`, `Sun Gold`, `Dusk Violet`, `Coral Flame`).

---

## Multi-Tier Database &amp; Persistence Architecture

StudySprint supports **4 synchronized persistence tiers** across local devices, self-hosted MongoDB clusters, atomic JSON storage, and global Cloudflare Edge KV:

| Tier | Engine / File | Schema / Collections / Keys | How It Works &amp; Resilience Guarantee |
| :--- | :--- | :--- | :--- |
| **Primary Origin DB** | **MongoDB (`studysprint` DB)** ([`storage.mjs`](studysprint/server/storage.mjs)) | **5 Collections**: `workspaces`, `users`, `shares`, `focus_status`, `groups` | Connects via `MongoClient(MONGODB_URI, { serverSelectionTimeoutMS: 4000 })`. Reads via `findOne` and writes atomically via `updateOne(..., { upsert: true })` / `insertOne`. |
| **Zero-Config Server Fallback** | **Atomic JSON Store (`data/store.json`)** ([`storage.mjs`](studysprint/server/storage.mjs)) | In-memory mirrored maps flushed to disk sequentially | Automatically activates when `MONGODB_URI` is unset or unreachable. Serializes writes through `_writeQueue`, writes to `store.json.tmp`, and commits via atomic `fs.rename` to prevent partial-write corruption. |
| **Global Edge Store** | **Cloudflare Workers KV (`STUDY_KV`)** ([`cloudflare/src/index.ts`](studysprint/cloudflare/src/index.ts)) | `ws:<workspaceId>`, `user:<email>`, `focus:<workspaceId>`, `share:<shareId>`, `group:<CODE>` | Low-latency edge key-value storage bound directly to `env.STUDY_KV` for global serverless reads/writes. |
| **Client Offline Store** | **`SharedPreferences` / Web `localStorage`** ([`storage_service.dart`](studysprint/lib/services/storage_service.dart)) | `studysprint_workspace_v1`, `studysprint_initialized_v1`, `studysprint_ws_id_v1`, `studysprint_api_url_v1` | Stores full workspace snapshot locally on every mutation and generates secure `ss_<12-hex>` workspace IDs via `Random.secure()` for instant offline functionality. |

---

## Complete Function-by-Function Engineering Reference

### Client Architecture (`studysprint/lib/`)
* **`core/app_theme.dart` (`AppTheme`)**: Central dark-forest &amp; lime palette constants (`#050505`, `#111111`, `#171817`, `#113601`, `#162312`, `#83D65C`, `#A3E882`, `#FCFFFA`, `#0D0D0D`, `#A1A69F`) and `buildTheme()`.
* **`core/date_utils.dart` (`StudyDateUtils`)**: `todayIso`, `formatLocalDate`, `parseStrictDate` (rejects leap/month rollovers), `daysBetween` (UTC delta), `addDays`, `isWithinLast7Days` (`0..6`), `formatFriendly`, `formatHours`, `formatMinutesCompact`.
* **`core/validators.dart` (`StudyValidators`)**: `validateStudyDate`, `validateExamDate`, `validateSubject`, `validateMinutes`, `validateConfidence`, `validateWeeklyGoalHours`.
* **`models/study_models.dart`**: `StudySession`, `StudentProfile`, `TopicQuizQuestion`, `TopicQuizAttempt`, `ParentPortalConfig`, `GroupMember` (`points` formula), `GroupMessage`, `StudyGroup` (`rankedMembers`, `totalGroupMinutes`), `SyllabusTopic`, `ExamTarget`, `TimetableBlock`, `BlockedAppRule`, `FocusPledge`, `WorkspaceData`.
* **`services/analytics_engine.dart` (`AnalyticsEngine`)**: `sortNewestFirst`, `compute`, `_computeStreak`, `computeAlerts`, `computeRevisionQueue`, `computeLocalCoach`.
* **`services/curriculum_quiz_bank.dart` (`CurriculumQuizBank`)**: `generate(subject, topic, studentClass, boardOrExam)`.
* **`services/sample_data.dart` (`SampleData`)**: `createRiyaSample({todayIso})` (seeds relative-to-today sessions totaling `3.0h` in last 7 days vs `10h` goal + 3-day neglected `Science`, syllabus chapters, exams, timetable, 5 blocked apps, quiz attempt, and mind dump).
* **`services/api_sync_service.dart` (`ApiSyncService`)**: `resolveBaseUrl`, `checkHealth`, `fetchWorkspace`, `syncWorkspace`, `pushFocusStatus`, `askCoach`, `generateQuiz`, `createGroup`, `joinGroup`, `sendGroupMessage`, `createPledgeOrder`, `verifyPledge`, `createShareLink`, plus Auth endpoints &amp; live `recentLogs` tracker (last 25 HTTP calls).
* **`state/study_state.dart` (`StudyState`)**: Reactive `ChangeNotifier` managing initialization, CRUD with undo restoration, Pomodoro ticker, soundscapes (`setSoundscape`, `previewSoundscape`, `setSoundscapeVolume`), YouTube filters, Focus Shield sync (`_shieldShouldBeActive`), Quizzes, Groups, Coach, Parent Portal, and CSV generation (`buildCsvExport`).

### Native Android Kotlin (`studysprint/android/app/src/main/kotlin/com/example/studysprint/`)
* **`MainActivity.kt`**: `MethodChannel("studysprint/app_blocker")` dispatcher for `hasUsageAccess`, `openUsageAccessSettings`, `hasOverlayPermission`, `openOverlaySettings`, `hasAccessibilityPermission`, `openAccessibilitySettings`, `openAppSettings`, `setFocusShield`, `openRazorpayCheckout`, `startSoundscape`, `stopSoundscape`, `setSoundscapeVolume`, `pickAvatarImage` (`cropAndEncodeBase64`), and `shareText` (`com.whatsapp` + `Intent.createChooser`).
* **`FocusAccessibilityService.kt`**: `onAccessibilityEvent`, `showBlockingOverlay`, `launchStudySprint`, `dismissOverlay`, `containsShortsNode`, `containsReelsNode`.
* **`FocusShieldService.kt`**: `expandBlockedPackages`, `saveShieldRules`, `loadShieldRules`, `APP_SYNONYMS`, `UsageEvents` foreground monitoring loop.
* **`FocusAudioEngine.kt`**: `start(track, initialVolume)`, `setVolume(v)`, `stop()`, procedural PCM synthesis waveforms.
* **`RazorpayCheckoutActivity.kt`**: Embedded `WebView`, `@JavascriptInterface` completion hooks, and non-HTTP UPI/wallet deep-link `Intent.ACTION_VIEW` interceptor.

---

## Full REST API &amp; Server-Side Rendering (SSR) Specification

All endpoints below are implemented identically across **`studysprint/cloudflare/src/index.ts`** and **`studysprint/server/app.mjs`**:

| Method | Path | Header / Scope | Purpose &amp; Behavior |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/health` | Public | Returns `{ ok, service, database, groqConfigured, razorpayTestConfigured }` |
| `POST` | `/api/auth/signup` | Public / Optional `X-Workspace-Id` | Creates user with salted hash + Class/Board; clones or links workspace |
| `POST` | `/api/auth/login` | Public | Constant-time password check returning `{ workspaceId, profile }` |
| `GET` | `/auth`, `/login`, `/signup` | Public | Server-rendered dark-forest SSR auth forms synced with `localStorage` |
| `GET` | `/download`, `/apk` | Public | SSR APK download portal pointing to `/downloads/studysprint.apk` |
| `GET` / `PUT` | `/api/workspace` | `X-Workspace-Id` | Reads or persists validated `WorkspaceData` JSON |
| `POST` | `/api/sessions` | `X-Workspace-Id` | Server-side calendar/bounds validation (`400` on invalid) + prepends session |
| `GET` / `POST` | `/api/focus-status` | `X-Workspace-Id` | Stores &amp; serves Focus Lock status, blocked domains/packages, and Shorts flag |
| `POST` | `/api/coach/ask` | `X-Workspace-Id` | Calls Groq `llama-3.3-70b-versatile` or local deterministic fallback |
| `POST` | `/api/quiz/generate` | `X-Workspace-Id` | Generates 3–6 Class/Board-calibrated MCQs (`Groq JSON` or local fallback) |
| `GET` | `/api/groups/:code` | Public / Member | Retrieves group leaderboard &amp; check-in chat stream |
| `POST` | `/api/groups`, `/:code/join`, `/:code/message` | `X-Workspace-Id` | Creates group code, joins/updates member stats, or posts group message |
| `POST` | `/api/pledge/create-order` | `X-Workspace-Id` | Creates Razorpay Test Mode order (`INR 10–5000`) or sandbox fallback |
| `POST` | `/api/pledge/verify` | `X-Workspace-Id` | Verifies payment via constant-time HMAC-SHA256 (`orderId|paymentId`) |
| `POST` / `GET` | `/api/share`, `/share/:shareId` | `X-Workspace-Id` (create) | Generates &amp; server-renders anonymous read-only student progress cards |

---

## Security, Cryptographic Auth &amp; WCAG 2.1 AA Accessibility

* **Zero Committed Secrets**: `GROQ_API_KEY`, `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, and `MONGODB_URI` stay strictly in gitignored `.env` files or Cloudflare runtime secrets.
* **Cryptographic Password Hashing &amp; Payment Verification**:
  * **Cloudflare Workers**: Web Crypto `PBKDF2-SHA256` (`100,000` iterations, random 16-byte salt) + constant-time byte comparison + Web Crypto `HMAC-SHA256` verification.
  * **Express 5 Origin**: `crypto.scryptSync` (`64-byte` derived key) + `crypto.timingSafeEqual` + constant-time `crypto.createHmac('sha256', ...)`.
* **WCAG 2.1 AA Verified**:
  * Color contrast ratios exceed AA/AAA targets: `#83D65C` lime on `#171817` (`&gt; 9.6:1`), `#FCFFFA` ink on `#171817` (`&gt; 14:1`), `#0D0D0D` ink on `#83D65C` CTA buttons (`10.8:1`), `#A1A69F` secondary ink on `#171817` (`&gt;= 6.7:1`).
  * Verified programmatically via Flutter's `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, and `textContrastGuideline` at **`375x812` mobile viewport** and **`2.0x` font scaling**.

---

## ATS Technical Skills, Keywords &amp; Competency Matrix

| Engineering Competency | Production Technologies, APIs &amp; Design Patterns Applied |
| :--- | :--- |
| **Cross-Platform Client Architecture** | Flutter `3.29+`, Dart `^3.7.2`, Material Design 3, Custom 2D `CustomPainter` Charts &amp; Radial Gauges, `ChangeNotifier` / `ListenableBuilder`, Responsive `NavigationRail` / `NavigationBar`, Progressive Web App (PWA), Conditional JS-Interop (`package:web`) |
| **Android Systems Programming** | Kotlin, Android SDK, `AccessibilityService` (`TYPE_ACCESSIBILITY_OVERLAY`), `AccessibilityNodeInfo` Tree Traversal, `ForegroundService`, `UsageStatsManager` (`UsageEvents`), `AudioTrack` Real-Time PCM Audio Synthesis, Android `WebView` + `@JavascriptInterface`, `BitmapFactory` Image Compression, Flutter `MethodChannel` |
| **Browser Extension Engineering** | Chrome Extension **Manifest V3 (MV3)**, Service Workers, `chrome.tabs`, `chrome.storage.local`, `chrome.alarms`, HTML5 Constraint Validation, ARIA Live Regions, Content Security Policy (CSP) |
| **Cloud, Edge &amp; Backend Engineering** | Cloudflare Workers, Cloudflare Workers KV (`STUDY_KV`), `cf` CLI, `@cloudflare/vite-plugin`, TypeScript, Node.js, Express 5, RESTful API Design, Server-Side Rendering (SSR) |
| **Databases &amp; Persistence** | **MongoDB** (`MongoClient`, 5 Collections, Upserts), Atomic File-System JSON Queue (`.tmp` + `fs.rename`), Edge KV Store, `SharedPreferences` / Browser `localStorage` |
| **Generative AI, FinTech &amp; Security** | Groq Inference API (`llama-3.3-70b-versatile`), JSON-Schema Prompt Engineering, Razorpay Orders API v1 &amp; Checkout, `PBKDF2-SHA256`, `scryptSync`, `timingSafeEqual`, `HMAC-SHA256` Verification |
| **Automated Testing &amp; Accessibility** | `flutter analyze`, `flutter_test` (Unit, Widget, Responsive Layout &amp; WCAG AA Guidelines), Vitest (`@cloudflare/vitest-plugin` `workerd`), Node.js `node:test`, WCAG 2.1 AA Compliance |

---

## Repository Structure, Environment Setup &amp; Build/Deploy Commands

```text
.
├── .gitignore
├── LICENSE
├── README.md                                              # Complete architectural, MVP, DB, API & ATS specification
├── docs/branding/                                         # Vector architecture diagrams & cohesive dark-forest/lime brand kit
│   ├── system-architecture-diagram.svg                    # 4-layer full-stack visual architecture SVG
│   ├── distraction-blocker-and-analytics-flow.svg         # Deterministic analytics, graphs & dual blocker flow SVG
│   ├── studysprint-hero-banner.jpg                        # 16:9 dark obsidian hero banner
│   ├── studysprint-wordmark.svg                           # Vector brand wordmark
│   ├── focus-shield-emblem.jpg                            # Android APK & Shield emblem
│   ├── ai-coach-emblem.jpg                                # AI Coach & Soundscapes emblem
│   └── chrome-extension-badge.svg                         # Chrome MV3 Shield emblem
└── studysprint/
    ├── analysis_options.yaml                              # Strict Flutter lint rules
    ├── pubspec.yaml                                       # App version 1.0.6+7 & lean dependencies
    ├── pubspec.lock
    ├── README.md
    ├── assets/images/logo.jpg                             # Packaged Web PWA & Android launcher icon
    ├── android/app/src/main/kotlin/com/example/studysprint/
    │   ├── MainActivity.kt                                # MethodChannel bridge (Shield, Audio, Avatar, Share, Checkout)
    │   ├── FocusAccessibilityService.kt                   # Package & Shorts/Reels overlay blocker
    │   ├── FocusShieldService.kt                          # Foreground UsageStatsManager backup shield
    │   ├── FocusAudioEngine.kt                            # 22.05 kHz PCM ambient soundscape generator
    │   └── RazorpayCheckoutActivity.kt                    # Native WebView Razorpay Checkout + UPI router
    ├── cloudflare/                                        # Cloudflare Workers + KV + Vite + Vitest suite
    ├── extension/                                         # Chrome Extension (Manifest V3) blocker
    ├── lib/                                               # Clean Dart codebase (core, models, screens, services, state, widgets)
    ├── server/                                            # Express 5 + MongoDB / Atomic JSON server & test suite
    ├── test/widget_test.dart                              # Unit, widget, responsive & WCAG 2.1 AA test suite
    └── web/                                               # PWA shell, icons & packaged APK (/downloads/studysprint.apk)
```

### Environment Variables (Local Express &amp; Cloudflare Secrets)

| Variable | Target | Purpose |
| :--- | :--- | :--- |
| `PORT` | Express | Server port (defaults to `4000`) |
| `MONGODB_URI` | Express | MongoDB connection URI pointing to `studysprint` database (falls back to `data/store.json` if omitted) |
| `GROQ_API_KEY` | Express &amp; Cloudflare | Enables live Groq `llama-3.3-70b-versatile` coaching &amp; topic MCQ generation (uses deterministic/bank fallback if omitted) |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET` | Express &amp; Cloudflare | Enables live Razorpay Test Mode orders (`v1/orders`) and HMAC-SHA256 verification |

### Local Build, Test &amp; Deployment Commands

```bash
# 1. Flutter Static Analysis, Tests, Web PWA & Signed Android APK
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

## Automated Verification Gates &amp; Live Deployment Evidence

| Verification Gate | Exact Command | Latest Observed Result |
| :--- | :--- | :--- |
| **Flutter Static Analysis** | `cd studysprint && flutter analyze` | **0 issues** (`No issues found!`) |
| **Flutter Unit, Widget &amp; WCAG AA Suite** | `cd studysprint && flutter test --no-pub` | **9/9 passed** (strict dates, `F1–F6` alerts, SRS, quiz/leaderboard, `375x812` mobile overflow check, `2.0x` text scale WCAG tap-target/labeled-target/contrast checks, Auth landing flow) |
| **Express 5 API Integration Tests** | `cd studysprint/server && npm test` | **2/2 passed** (`node --test test/api.test.mjs`) |
| **Cloudflare Worker Typecheck &amp; `workerd` Suite** | `cd studysprint/cloudflare && npm run typecheck && npm test` | **0 TypeScript errors** across 5 files; **1/1 passed** (`vp test`) |
| **Live Production Deployment (`cf deploy`)** | `https://studysprint.developermeetratwani.workers.dev` | Version `48ff46df-7d6c-4169-84b1-a2463d3031a8` serving Flutter Web `v1.0.6+7`, Android APK (`24,125,769` bytes / `23.0 MB`) at `/download`, SSR `/auth`, Groq AI, KV sync, and Razorpay Test Mode — verified **0 console errors** &amp; **0 HTTP 4xx/5xx errors** on desktop (`1280x800`) and mobile (`375x812`) |
