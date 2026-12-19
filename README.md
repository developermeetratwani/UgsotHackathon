<div align="center">
  <img src="docs/branding/studysprint-hero-banner.jpg" alt="StudySprint Hero Banner" width="100%" style="border-radius: 18px;" />
  <br /><br />
  <img src="docs/branding/studysprint-wordmark.svg" alt="StudySprint Wordmark — AI Study OS, Android APK Blocker & Chrome MV3 Shield" width="560" />
  <br /><br />
  <p>
    <strong>Cross-Platform Offline-First Academic Execution OS, AI Curriculum Coach, Native Android App-Blocker APK &amp; Chrome MV3 Extension</strong>
  </p>
  <p>
    <a href="https://studysprint.developermeetratwani.workers.dev"><strong>Live Web App</strong></a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/download"><strong>Download Android APK (v1.0.6+7, 23.0 MB)</strong></a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/auth"><strong>SSR Auth Portal (/auth)</strong></a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/api/health"><strong>Edge Health (/api/health)</strong></a>
  </p>
  <p>
    <img src="https://img.shields.io/badge/Release-v1.0.6%2B7-83D65C?style=flat-square&labelColor=081106" alt="Release v1.0.6+7" />
    <img src="https://img.shields.io/badge/Codebase-69%20Files%20%7C%2016%2C695%20LOC-83D65C?style=flat-square&labelColor=081106" alt="69 Files, 16,695 LOC" />
    <img src="https://img.shields.io/badge/Flutter-3.29%2B%20%7C%20Dart%203.7.2-02569B?logo=flutter&logoColor=white" alt="Flutter & Dart" />
    <img src="https://img.shields.io/badge/Android%20APK-Kotlin%20Accessibility%20(23.0%20MB)-3DDC84?logo=android&logoColor=black" alt="Android Kotlin APK" />
    <img src="https://img.shields.io/badge/Chrome%20Extension-Manifest%20V3-4285F4?logo=googlechrome&logoColor=white" alt="Chrome Manifest V3" />
    <img src="https://img.shields.io/badge/Edge-Cloudflare%20Workers%20%2B%20KV-F38020?logo=cloudflare&logoColor=white" alt="Cloudflare Workers + KV" />
    <img src="https://img.shields.io/badge/Server-Node.js%20Express%205-339933?logo=nodedotjs&logoColor=white" alt="Node.js Express 5" />
    <img src="https://img.shields.io/badge/Database-MongoDB%20%7C%20Workers%20KV%20%7C%20Atomic%20JSON-47A248?logo=mongodb&logoColor=white" alt="MongoDB" />
    <img src="https://img.shields.io/badge/AI-Groq%20LLaMA--3.3--70B-83D65C" alt="Groq AI" />
    <img src="https://img.shields.io/badge/Payments-Razorpay%20HMAC--SHA256-0C2451" alt="Razorpay Test Mode" />
    <img src="https://img.shields.io/badge/A11y-WCAG%202.1%20AA-166534" alt="WCAG 2.1 AA" />
  </p>
</div>

---

## Executive Project Fact Sheet (Machine-Readable Summary)

| Attribute | Verified Value |
| :--- | :--- |
| **Project Name** | **StudySprint** (`studysprint`, `com.example.studysprint`) |
| **Version / Build** | `1.0.6+7` (Release APK `24,125,769` bytes / `23.0 MB` + Flutter Web PWA) |
| **Live Production URL** | `https://studysprint.developermeetratwani.workers.dev` (Version ID `48ff46df-7d6c-4169-84b1-a2463d3031a8`) |
| **Android APK Download** | `https://studysprint.developermeetratwani.workers.dev/download` (`/downloads/studysprint.apk`) |
| **Codebase Scale** | **69 tracked source &amp; config files** (excl. lockfiles), **16,695 lines of code** across Dart, Kotlin, TypeScript, JavaScript/MJS, HTML, XML, Gradle, and YAML |
| **Client Runtimes** | Flutter `3.29+` / Dart `^3.7.2` (Web PWA + Android), Chrome Extension **Manifest V3** (`version: 1.0.6`) |
| **Native Android Runtime** | Kotlin (`MainActivity`, `FocusAccessibilityService`, `FocusShieldService`, `FocusAudioEngine`, `RazorpayCheckoutActivity`), `14` `MethodChannel` methods |
| **Backend Runtimes** | **Cloudflare Workers** (`cf CLI`, `STUDY_KV`, static `ASSETS`) + **Node.js / Express 5** (`server/app.mjs`) sharing identical REST/SSR contracts |
| **Databases / Storage (4 Tiers)** | **MongoDB** (`studysprint` DB: 5 collections), **Atomic JSON Queue** (`data/store.json`), **Cloudflare Workers KV** (`STUDY_KV`: 5 key prefixes), **`SharedPreferences` / `localStorage`** (4 keys) |
| **AI Integration** | **Groq API** (`llama-3.3-70b-versatile`) for coaching &amp; JSON-mode MCQ generation + deterministic offline fallbacks (`AnalyticsEngine.computeLocalCoach`, `CurriculumQuizBank`) |
| **Payments Integration** | **Razorpay Orders API v1** (`INR 10–5000` test orders) + Web `checkout.js` + Android `WebView` (`RazorpayCheckoutActivity` + UPI intent routing) + constant-time `HMAC-SHA256` verification |
| **UI &amp; Visualization Scale** | **8 screens** (`AuthScreen`, `OverviewTab`, `FocusTab`, `HistoryTab`, `PlanTab`, `GroupsTab`, `CoachTab`, `ParentTab`), **14 immutable models**, **7 custom data visualizations/meters**, **5 DSP ambient soundscapes** |
| **Security &amp; Accessibility** | `PBKDF2-SHA256` (`100k` rounds), `scryptSync` (`64-byte`) + `timingSafeEqual`, zero tracked secrets, **WCAG 2.1 AA** verified at `375x812` &amp; `2.0x` text scale |
| **Automated Verification** | `flutter analyze`: **0 issues** &bull; `flutter test`: **9/9 passed** &bull; Express `node:test`: **2/2 passed** &bull; Cloudflare `typecheck` + `vp test`: **0 errors, 1/1 passed** |

---

## Table of Contents

1. [Problem Statement, Solution &amp; Competitive Comparison](#1-problem-statement-solution--competitive-comparison)
2. [Brand Identity &amp; Live Production Screenshots](#2-brand-identity--live-production-screenshots)
3. [ATS-Friendly System Architecture Diagrams (ASCII, Mermaid &amp; Vector SVG)](#3-ats-friendly-system-architecture-diagrams)
4. [Complete Codebase Metrics &amp; Full 69-File Engineering Manifest](#4-complete-codebase-metrics--full-69-file-engineering-manifest)
5. [Complete Specification of All 28 MVPs (`MVP-01`–`MVP-28`)](#5-complete-specification-of-all-28-mvps-mvp-01mvp-28)
6. [14 Immutable Domain Models &amp; Multi-Tier Database Schemas](#6-14-immutable-domain-models--multi-tier-database-schemas)
7. [Complete REST API, SSR Routes, Timeouts &amp; Sample JSON Payloads](#7-complete-rest-api-ssr-routes-timeouts--sample-json-payloads)
8. [Native Android Manifest, Accessibility XML &amp; Chrome MV3 Extension](#8-native-android-manifest-accessibility-xml--chrome-mv3-extension)
9. [Security, Cryptography &amp; WCAG 2.1 AA Verification](#9-security-cryptography--wcag-21-aa-verification)
10. [Failure Modes, ADRs, Test Traceability Matrix &amp; Roadmap](#10-failure-modes-adrs-test-traceability-matrix--roadmap)
11. [ATS Technical Skills Taxonomy &amp; Local Build/Deploy Guide](#11-ats-technical-skills-taxonomy--local-builddeploy-guide)

---

## 1. Problem Statement, Solution &amp; Competitive Comparison

Students lose academic consistency for three interconnected reasons: **(1)** unvalidated, untracked study logs hide where weekly hours actually go; **(2)** neglected or low-confidence subjects slip silently until right before exams; and **(3)** mobile apps (`Instagram`, `YouTube Shorts`, `Snapchat`, mobile games) and browser tabs derail deep-work sprints within minutes.

**StudySprint** solves all three inside one offline-first, multi-surface engineering system spanning **Web PWA**, **Native Android APK (`v1.0.6+7`)**, **Chrome Extension (Manifest V3)**, **Cloudflare Workers + KV**, and **Express 5 + MongoDB**.

| Feature / Engineering Dimension | Generic Study Timer | Static To-Do App | Standalone App Blocker | **StudySprint** |
| :--- | :---: | :---: | :---: | :---: |
| Strict calendar validation (`2026-02-30` / future rejected) | No | No | No | **Yes (Client + HTTP 400)** |
| Rolling 7-day charts + confidence trend line graph | No | No | No | **Yes (7 Custom Widgets)** |
| 3-day subject neglect &amp; weakest-subject auto-alerts | No | No | No | **Yes (Auto-clearing)** |
| Spaced repetition (`+1d/+3d/+5d/+7d`) &amp; exam pacing | No | Partial | No | **Yes** |
| Native Android APK `AccessibilityService` blocker | No | No | Paid | **Yes (`studysprint.apk`)** |
| Granular YouTube Shorts / IG Reels ViewID blocker | No | No | Rare | **Yes (Lectures stay open)** |
| Desktop Chrome Extension (Manifest V3) web blocker | No | No | Paid | **Yes (`extension/`)** |
| Zero-asset offline DSP soundscapes (Web + Android PCM) | Rare | No | No | **Yes (5 Live Tracks)** |
| AI Coach + Class/Board MCQs (Groq + offline fallback) | No | No | No | **Yes (`llama-3.3-70b`)** |
| Study Groups Top-3 podium, chat &amp; WhatsApp sharing | No | No | No | **Yes** |
| Parent Portal, Reward Gate &amp; HMAC Razorpay Checkout | No | No | No | **Yes (Web + WebView)** |
| Dual Persistence (**MongoDB** + **Workers KV** + Atomic JSON) | No | No | No | **Yes (4 Tiers)** |
| Verified WCAG 2.1 AA at `375px` &amp; `2.0x` text scale | Unverified | Unverified | Unverified | **Yes (Automated Tests)** |

---

## 2. Brand Identity &amp; Live Production Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center" width="25%">
        <img src="studysprint/assets/images/logo.jpg" width="84" height="84" alt="StudySprint Primary App Icon" style="border-radius: 18px;" /><br />
        <strong>Primary App Icon</strong><br />
        <sub>Web PWA &amp; Android Launcher</sub>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/focus-shield-emblem.jpg" width="84" height="84" alt="Focus Shield Emblem" style="border-radius: 18px;" /><br />
        <strong>Focus Shield</strong><br />
        <sub>Android Accessibility &amp; APK</sub>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/ai-coach-emblem.jpg" width="84" height="84" alt="AI Coach Emblem" style="border-radius: 18px;" /><br />
        <strong>AI Coach &amp; DSP</strong><br />
        <sub>Groq Tutor &amp; PCM Audio</sub>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/chrome-extension-badge.svg" width="84" height="84" alt="Chrome MV3 Extension Emblem" /><br />
        <strong>Chrome MV3</strong><br />
        <sub>Desktop Web-Presence Shield</sub>
      </td>
    </tr>
  </table>
  <br />
  <table>
    <tr>
      <td align="center" width="28%">
        <img src="docs/screenshots/mobile-overview.png" height="350" alt="StudySprint Mobile Overview 375x812" /><br />
        <strong>Mobile Overview (375&times;812)</strong><br />
        <sub>Hero GlassCard, GoalRadialRing, 4 KPIs, Bottom Bar</sub>
      </td>
      <td align="center" width="44%">
        <img src="docs/screenshots/desktop-groups-podium.png" width="100%" alt="StudySprint Desktop Study Groups Podium" /><br />
        <strong>Desktop Groups &amp; Podium (1280&times;800)</strong><br />
        <sub>NavigationRail, Top-3 Crown Podium, WhatsApp Share</sub>
      </td>
      <td align="center" width="28%">
        <img src="docs/screenshots/apk-download-portal.png" height="350" alt="StudySprint Android APK Download Portal" /><br />
        <strong>APK Download Portal (/download)</strong><br />
        <sub>Direct <code>studysprint.apk</code> delivery + Setup Guide</sub>
      </td>
    </tr>
  </table>
</div>

---

## 3. ATS-Friendly System Architecture Diagrams

> Both **plain-text ASCII &amp; Mermaid diagrams** (fully readable by text-only AI/ATS evaluators) and **embedded vector SVG diagrams** (for visual inspection) are provided below with 100% architectural parity.

### 3.1 Four-Layer Architecture (Plain-Text ASCII — 100% AI/ATS Parseable)

```text
+======================================================================================+
| LAYER 1: PRESENTATION, STATE & DETERMINISTIC DOMAIN (Flutter 3.29+ / Dart 3.7.2)     |
|--------------------------------------------------------------------------------------|
|  [AuthScreen] -> [HomeShell: NavigationRail (>=880px) | 5-Tab Bottom NavigationBar]  |
|  Tabs: OverviewTab | FocusTab | HistoryTab | PlanTab | GroupsTab | CoachTab | Parent |
|  Visuals (7): GoalRadialRing | DailyStudyChart | SubjectHoursChart | UsageMeterBar   |
|               ConfidenceTrendChart | ConfidenceDotBar | PomodoroRingPainter          |
|  State/Engine: StudyState (ChangeNotifier) -> AnalyticsEngine + StudyDateUtils (UTC) |
|                + StudyValidators + CurriculumQuizBank + SampleData + StorageService  |
|  Local Store:  SharedPreferences / localStorage (4 keys, offline-first source)       |
|  Platform API: focus_guard.dart conditional export (JS interop vs MethodChannel)     |
+========================+==============================+==============================+
                         |                              |
         MethodChannel("studysprint/app_blocker")       | HTTP REST (X-Workspace-Id)
                         |                              | (timeouts: 3s..12s)
                         v                              v
+----------------------------------------+  +------------------------------------------+
| LAYER 2A: ANDROID APK (Kotlin v1.0.6)  |  | LAYER 2B: CHROME EXTENSION (Manifest V3) |
|----------------------------------------|  |------------------------------------------|
| * MainActivity.kt (14 channel methods, |  | * background.js (Service Worker)         |
|   BitmapFactory 144x144 JPEG cropper,  |  |   permissions: tabs, storage, alarms     |
|   WhatsApp & Intent.createChooser)     |  | * chrome.tabs.onUpdated -> polls         |
| * FocusAccessibilityService.kt         |  |   GET /api/focus-status                  |
|   TYPE_ACCESSIBILITY_OVERLAY + YT      |  | * isDistractingUrl(): blocks instagram,  |
|   Shorts / IG Reels ViewID scanner     |  |   snapchat, reddit, x, twitter, Shorts   |
| * FocusShieldService.kt                |  | * Redirects -> blocked.html?subject=...  |
|   Foreground UsageEvents + APP_SYNONYMS|  | * popup.html / popup.js (ARIA + URL chk) |
| * FocusAudioEngine.kt (22.05kHz PCM)   |  +--------------------+---------------------+
| * RazorpayCheckoutActivity.kt (WebView |                       |
|   + @JavascriptInterface + UPI intent) |                       | GET /api/focus-status
+----------------------------------------+                       v
+======================================================================================+
| LAYER 3: DUAL PARITY BACKENDS (Identical REST & SSR Surface)                         |
|------------------------------------------+-------------------------------------------|
| 3A. Cloudflare Workers (cf CLI + Vite)   | 3B. Node.js + Express 5 (server/app.mjs)  |
| * Entry: cloudflare/src/index.ts (1150L) | * Storage Adapter: WorkspaceStore (185L)  |
| * Static Assets: build/web + /downloads/ | * Auth: scryptSync (64B) + timingSafeEqual|
| * Auth: PBKDF2-SHA256 (100k rounds)      | * SSR: /auth, /login, /signup, /download  |
| * Bindings: env.STUDY_KV, env.ASSETS     |   /apk, /share/:shareId                   |
+---------------------+--------------------+---------------------+---------------------+
                      |                                          |
                      v                                          v
+------------------------------------------+  +----------------------------------------+
| LAYER 4A: CLOUDFLARE WORKERS KV          |  | LAYER 4B: MONGODB ('studysprint' DB)   |
| Namespace: STUDY_KV                      |  | Collections (5): workspaces | users    |
| Keys: ws:<id> | user:<email> | focus:<id>|  |   | shares | focus_status | groups     |
|       share:<shareId> | group:<CODE>     |  | Fallback: data/store.json atomic queue |
|                                          |  |           (.tmp write -> fs.rename)    |
+------------------------------------------+  +----------------------------------------+
                      \                                          /
                       v                                        v
+======================================================================================+
| EXTERNAL INTEGRATIONS: Groq LLaMA-3.3-70B | Razorpay v1 Orders + HMAC | WhatsApp URI |
+======================================================================================+
```

### 3.2 Vector SVG Architecture &amp; Pipeline Diagrams

<div align="center">
  <img src="docs/branding/system-architecture-diagram.svg" alt="StudySprint 4-Layer Multi-Surface System Architecture Diagram" width="100%" />
  <br /><br />
  <img src="docs/branding/distraction-blocker-and-analytics-flow.svg" alt="StudySprint Analytics Pipeline, Custom Graphs and Dual Blocker Flow" width="100%" />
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
    Ext->>API: GET /api/focus-status (on chrome.tabs.onUpdated)
    Ext-->>Student: Redirects instagram.com & youtube.com/shorts -> blocked.html
    Student->>UI: Checks off Syllabus Chapter -> auto-opens TopicQuizDialog
    UI->>AI: POST /api/quiz/generate (Class & Board JSON mode)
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

### 3.5 Focus Shield State Machine &amp; Alert/SRS Decision Flow (Mermaid)

```mermaid
stateDiagram-v2
    [*] --> Idle: App Launch (AuthScreen -> HomeShell)
    Idle --> ShieldArmedAlways: Always-On App Blocker = ON
    Idle --> SprintActive: Start Sprint (Pomodoro + Focus Lock)
    SprintActive --> DistractionLogged: visibilitychange / AppLifecycle paused
    DistractionLogged --> SprintActive: Integrity = clamp(100 - switches*8, 20..100)
    SprintActive --> OverlayBlocked: Android target package OR Shorts/Reels ViewID
    ShieldArmedAlways --> OverlayBlocked: Android target package OR Shorts/Reels ViewID
    OverlayBlocked --> SprintActive: Return to StudySprint
    OverlayBlocked --> HomeExited: Exit App to Home (GLOBAL_ACTION_HOME)
    SprintActive --> SprintLogged: Log Sprint (Confidence 1..5 -> History + SRS)
    SprintLogged --> Idle
```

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

## 4. Complete Codebase Metrics &amp; Full 69-File Engineering Manifest

### Verified Lines of Code by Runtime (Excluding Lockfiles)

| Subsystem / Runtime | Files | Lines of Code | Primary Responsibilities |
| :--- | :---: | :---: | :--- |
| **Flutter / Dart Client (`studysprint/lib/`)** | `29` | `11,517` | UI screens, custom charts, reactive state, validators, offline quiz bank, Web/Native bridge |
| **Node.js / Express 5 Server (`studysprint/server/`)** | `4` | `1,392` | REST API, SSR pages, MongoDB + Atomic JSON adapter, `scryptSync` auth, Razorpay HMAC |
| **Android Kotlin Native (`*.kt`)** | `5` | `1,278` | Accessibility blocker, UsageStats backup, PCM DSP audio, Razorpay WebView, MethodChannel |
| **Cloudflare Workers Edge Runtime (`src/index.ts`)** | `1` | `1,150` | Edge REST/SSR parity, `STUDY_KV`, Web Crypto `PBKDF2-SHA256`, Groq &amp; Razorpay calls |
| **Chrome Extension (`studysprint/extension/`)** | `6` | `373` | MV3 service worker, URL/Shorts blocker, CSP-safe popup &amp; dark redirect UI |
| **Flutter Automated Tests (`test/widget_test.dart`)** | `1` | `244` | Unit, widget, responsive (`375x812`), WCAG AA (`2.0x` scale) tests |
| **Android Gradle &amp; Manifest Config** | `12` | `238` | Permissions, `AccessibilityService` XML, launch themes, Gradle build scripts |
| **Express Integration Tests (`server/test/api.test.mjs`)** | `1` | `174` | Validator + full HTTP integration lifecycle tests (`node:test`) |
| **Project Config &amp; Manifests** | `7` | `149` | `pubspec.yaml`, `analysis_options.yaml`, `cloudflare.config.ts`, `tsconfig.json`, `vite/vitest` |
| **Flutter Web / PWA Shell (`studysprint/web/`)** | `2` | `118` | `index.html` (`checkout.js` + `beforeinstallprompt`), `manifest.json` |
| **Cloudflare Vitest Suite (`cloudflare/test/index.test.ts`)** | `1` | `62` | `workerd` edge integration test suite |
| **TOTAL (excl. lockfiles)** | **`69`** | **`16,695`** | **Complete verified multi-runtime engineering codebase** |

### Complete Key Source File Index

* **Flutter Entry, Core &amp; Models**: `lib/main.dart` (`105L`), `lib/core/app_theme.dart` (`242L`), `lib/core/date_utils.dart` (`92L`), `lib/core/validators.dart` (`70L`), `lib/models/study_models.dart` (`790L`).
* **State &amp; Services**: `lib/state/study_state.dart` (`1092L`), `lib/services/api_sync_service.dart` (`541L`), `lib/services/analytics_engine.dart` (`511L`), `lib/services/focus_guard_web.dart` (`412L`), `lib/services/sample_data.dart` (`201L`), `lib/services/curriculum_quiz_bank.dart` (`193L`), `lib/services/focus_guard_native.dart` (`187L`), `lib/services/storage_service.dart` (`74L`), `lib/services/focus_guard.dart` (`2L`).
* **Screens (8 Views)**: `lib/screens/focus_tab.dart` (`948L`), `lib/screens/plan_tab.dart` (`709L`), `lib/screens/groups_tab.dart` (`607L`), `lib/screens/overview_tab.dart` (`586L`), `lib/screens/auth_screen.dart` (`577L`), `lib/screens/parent_tab.dart` (`512L`), `lib/screens/home_shell.dart` (`503L`), `lib/screens/coach_tab.dart` (`423L`), `lib/screens/history_tab.dart` (`397L`).
* **Custom Widgets &amp; Charts**: `lib/widgets/charts.dart` (`509L`), `lib/widgets/topic_quiz_dialog.dart` (`306L`), `lib/widgets/session_editor_sheet.dart` (`305L`), `lib/widgets/brand_logo.dart` (`257L`), `lib/widgets/premium_ui.dart` (`213L`), `lib/widgets/profile_setup_sheet.dart` (`153L`).
* **Android Kotlin Native**: `FocusShieldService.kt` (`386L`), `MainActivity.kt` (`316L`), `FocusAccessibilityService.kt` (`223L`), `RazorpayCheckoutActivity.kt` (`220L`), `FocusAudioEngine.kt` (`133L`).
* **Backends, Extension &amp; Tests**: `server/app.mjs` (`1158L`), `cloudflare/src/index.ts` (`1150L`), `server/storage.mjs` (`185L`), `server/index.mjs` (`34L`), `extension/popup.html` (`125L`), `extension/blocked.html` (`117L`), `extension/background.js` (`48L`), `extension/popup.js` (`39L`), `extension/manifest.json` (`23L`), `extension/blocked.js` (`21L`), `test/widget_test.dart` (`244L`), `server/test/api.test.mjs` (`174L`), `cloudflare/test/index.test.ts` (`62L`).

---

## 5. Complete Specification of All 28 MVPs (`MVP-01`–`MVP-28`)

Every feature—from strict validation algorithms down to individual DSP oscillator frequencies and micro-UX interactions—is documented once below.

### Track A — Core Planner, Validation &amp; Analytics (`MVP-01`–`MVP-06`)

* **`MVP-01` — Study Session Logger &amp; Strict Calendar Gatekeeper (`F1`)**: `SessionEditorSheet` (`Date`, `showDatePicker`, `Subject` chips + custom, `Topic`, `Minutes`, `Confidence 1–5` labeled `Very Low / Low / Medium / Good / High`, `Concept Tag`: `None | Needs Practice | Formula Weak | Solved Mock`). Client (`StudyValidators`) and both servers (`validateSessionInput`) enforce identical validation: rejects blank/`&lt;2`/`&gt;50`-char subjects, `0`/negative/non-integer/`&gt;1440` minutes, impossible dates (`2026-02-30`, non-leap `2026-02-29`, `2026-04-31`; allows leap `2024-02-29`), and future dates (`HTTP 400`).
* **`MVP-02` — Editable Weekly Study Goal (`F2`)**: Clickable `Weekly Goal` KPI card &amp; `Edit Goal` modal with `6h / 10h / 14h / 20h` presets and `(0, 168]` decimal validation (rejects `NaN`, `Infinity`, `&lt;= 0`, `&gt; 168`), immediately refreshing `GoalRadialRing`, remaining hours, shortfall alerts, and Coach pacing.
* **`MVP-03` — DST-Immune Rolling 7-Day Window Engine (`F3`)**: Defines "This Week" strictly as `[today - 6d, today]` using `DateTime.utc(y, m, d)` deltas (`0 <= daysBetween(entryDate, todayIso) <= 6`), immune to DST transitions. Edge/Express backends offset `localTodayIso()` to `UTC+14:00` so IST/APAC "today" logs never false-reject.
* **`MVP-04` — Deterministic Weakest Subject Detector (`F4`)**: Ranks subjects by ascending `avgConfidence` &rarr; `latestConfidence` &rarr; `totalMinutes` &rarr; alphabetical tie-break. Highlights weakest subject in crimson when `&lt; 3.0`, emits `Weakest Subject Alert`, and renders a 1-tap `Quiz <Subject>` CTA in the Overview Hero card.
* **`MVP-05` — Multi-Channel Smart Alerts with Auto-Resolution (`F5`)**: `AnalyticsEngine.computeAlerts` emits **(a) Neglect Alerts** (`daysSinceStudied >= 3` warning, `&gt;= 5` critical; top 2 shown; flips to `Balanced Routine` when cleared), **(b) Weekly Target Gap** (`remainingHours > 0.05` vs `Weekly Goal Reached`), and **(c) Exam Proximity** (`0..7` days; critical at `&lt;= 3` days). Logging a qualifying session clears neglect instantaneously; each alert includes a 1-tap `Revise` button starting `FocusTab` for that subject.
* **`MVP-06` — Multi-Filter History, `Weak Concepts` Filter, Edit, Undo Delete &amp; CSV Export (`F6`)**: Newest-first sorting (`date` desc, `createdAt` desc) with relative labels (`Today`, `Yesterday`, `D Mon YYYY`), 5 combined filters (search across `subject + topic + tag`, `Subject`, `Concept / Tag` including smart **`Weak Concepts`** matching `confidence <= 2 || Needs Practice || Formula Weak`, `From/To Date`, and `All / Last 7 Days / Last 30 Days` + `Clear Filters`), per-row `Quiz` / `Edit` / `Delete` + **`Undo` Snackbar** (`restoreSession()`), and RFC-safe CSV export (`studysprint_sessions.csv` Blob download or clipboard copy).

### Track B — Custom 2D Charts, Graphs &amp; Gauges (`MVP-07`–`MVP-10`)

* **`MVP-07` — Animated Radial Gauge (`GoalRadialRing`)**: `TweenAnimationBuilder<double>` (`480ms`, `Curves.easeOutCubic`) driving `_RadialGaugePainter` inside `RepaintBoundary` across Overview Hero, `PlanTab` syllabus card, and `ParentTab`.
* **`MVP-08` — Last 7 Days Daily Column Bar Graph (`DailyStudyChart`)**: 7 vertical bars (`M T W T F S S` ending on `Today`), normalized against `max(60, peakMinutes)` with `280ms` `AnimatedContainer` heights, `FittedBox` labels, and `MediaQuery.textScalerOf` dynamic height expansion for `2.0x` text scale.
* **`MVP-09` — Toggleable Subject Hours Bar Graph (`SubjectHoursChart`)**: Proportional horizontal rounded bars with **`SegmentedButton` (`7 Days` vs `All Time`)** switcher sorted descending by minutes.
* **`MVP-10` — Chronological Confidence Progression Line Chart (`ConfidenceTrendChart`)**: Custom `_LineChartPainter` plotting `1–5` Y-axis with reference gridlines (`1`, `3`, `5`), lime `LinearGradient` area fill, stroked dot vertices, Subject filter dropdown (`All` + per-subject), and spoken `Semantics` summary. *(Companion inline meters: `ConfidenceDotBar` 5-dot mastery indicator &amp; `UsageMeterBar` daily budget bar in `premium_ui.dart`.)*

### Track C — Focus Timer, DSP Soundscapes &amp; Dual Blocker Suite (`MVP-11`–`MVP-18`)

* **`MVP-11` — Pomodoro Sprint Dial &amp; 1-Tap Logger**: `224x224` `PomodoroRingPainter` (`SweepGradient` arc + `MaskFilter.blur` active aura) around `tabularFigures` `MM:SS` readout, `15m / 25m / 45m / 50m` presets, Subject dropdown, Start/Pause/Reset, confidence selector (`1–5`), and **`Log Sprint`**.
* **`MVP-12` — Focus Lock Switch-Integrity Monitor &amp; Test Alert**: Tracks leaves via `document.visibilitychange` (Web) and `WidgetsBindingObserver` (Native). Increments distraction counter, plays chime, updates `sprintFocusIntegrity = (100 - sprintDistractions * 8).clamp(20, 100)`, and includes a live **`Test Switch Alert`** simulator button.
* **`MVP-13` — Native Android APK OS-Level App Blocker (`FocusAccessibilityService.kt`)**: Serves `studysprint.apk` (`v1.0.6+7`, `23.0 MB`) at `/download`. Draws instant **`TYPE_ACCESSIBILITY_OVERLAY`** shield over blocked packages with `Return to StudySprint` and `Exit App to Home` (`GLOBAL_ACTION_HOME`) actions.
* **`MVP-14` — Granular YouTube Shorts &amp; Instagram Reels ViewID Blocker + Study Mode**: Queries `rootInActiveWindow` via `findAccessibilityNodeInfosByViewId` for **`com.google.android.youtube:id/reel_recycler`**, **`reel_watch_fragment_root`**, **`shorts_player_view`**, **`com.instagram.android:id/clips_viewer_view_pager`**, and **`clips_tab`**—preserving long-form lectures. UI adds 3 **YouTube Study Mode** toggles (`Block Reels & YouTube Shorts`, `Block Homepage Feed`, `Only Study Channels`).
* **`MVP-15` — Always-On Shield, Daily Usage Meters, Restricted Fix &amp; Block Preview**: `FocusShieldService.kt` (`specialUse` `ForegroundService`, `NOTIFICATION_ID = 4102`) polls `UsageStatsManager.queryEvents(...)`, expands 14 keywords via **`APP_SYNONYMS`** (`instagram`, `youtube`, `shorts`, `snapchat`, `whatsapp`, `facebook`, `twitter`, `x.com`, `reddit`, `pubg`, `bgmi`, `freefire`, `games`, `telegram`, `discord`, `netflix`) into `studysprint_shield_prefs`. Includes **Always-On App Blocker** toggle, 5 pre-seeded apps (`Instagram 14/20m`, `YouTube Shorts 18/25m`, `Snapchat 9/15m`, `WhatsApp 22/45m`, `Mobile Games / Reels 0/15m`), custom app/domain adder, `minutesReclaimed` chip (`55m saved`), `Dialog.fullscreen` block preview, and **Android 13/14+ Restricted Settings Fix** wizard (`Open App Info`).
* **`MVP-16` — Chrome Extension Web-Presence Blocker (Manifest V3)**: `studysprint/extension/background.js` listens to `chrome.tabs.onUpdated`, polls `GET /api/focus-status` (`X-Workspace-Id`) against `localhost:4000` or `studysprint.developermeetratwani.workers.dev`, checks `extractDomains()` (defaults: `instagram.com`, `snapchat.com`, `reddit.com`, `x.com`, `twitter.com`) plus `youtube.com/shorts` and `instagram.com/reels`, and redirects to CSP-safe accessible `blocked.html?subject=...`.
* **`MVP-17` — Mid-Sprint Mind Dump Scratchpad**: Parks intrusive urges mid-sprint inside `FocusTab` (`addMindDumpNote` / `removeMindDumpNote`) with check-off completion.
* **`MVP-18` — Zero-Asset Offline Procedural Ambient Soundscape DSP Engine**: Real-time synthesis on **Web** (`AudioContext` + `AudioBuffer`) and **Android** (`FocusAudioEngine.kt`: `22,050 Hz`, 16-bit mono PCM, `bufSamples = 2048`, `Random(42)`):
  * **`Soft Rain`**: 2-stage low-pass noise (`0.86/0.14` &rarr; `0.72/0.28`, gain `1.45`)
  * **`Forest Wind`**: Slow low-pass noise (`0.94/0.06`) &times; `0.14 Hz` sine breeze LFO
  * **`White Noise`**: Warm-filtered noise (`0.65/0.35`, gain `0.95`)
  * **`Deep Focus 40Hz`**: `180 Hz` (`0.4`) + `220 Hz` (`0.4`) = **`40 Hz` gamma beat** + `90 Hz` sub (`0.2`)
  * **`Lofi Chords`**: 4-bar (`4.0s`/chord) **Fmaj7** (`174.61/220/261.63/329.63 Hz`) &rarr; **G6** (`196/246.94/293.66/329.63 Hz`) &rarr; **Em7** (`164.81/196/246.94/293.66 Hz`) &rarr; **Am7** (`220/261.63/329.63/392 Hz`) with `0.25 Hz` breathing pulse + live Volume Slider (`0.1–1.0`) &amp; `Stop`.

### Track D — Syllabus, Spaced Repetition, Exams, Timetable &amp; Badges (`MVP-19`–`MVP-23`)

* **`MVP-19` — Subject &rarr; Chapter Syllabus Tree + Auto-Quiz on Completion**: `PlanTab` displays `GoalRadialRing` completion %, chapter checkboxes, `1★–5★` confidence dropdown, `Quiz`, and add/delete. **Checking off a chapter as completed automatically launches `TopicQuizDialog`** on that chapter for active recall.
* **`MVP-20` — Confidence-Driven Spaced Repetition Queue**: `AnalyticsEngine.computeRevisionQueue` sets intervals per subject's latest confidence (`1–2`: `+1d`, `3`: `+3d`, `4`: `+5d`, `5`: `+7d`), sorted most overdue first (`Overdue Xd`, `Due Today`, `In Xd`) with 1-tap `Revise`.
* **`MVP-21` — Exam Countdowns &amp; Daily Minute Pacer**: Validated future/today `ExamTarget` builder (`validateExamDate`), circular day badge (`Xd` / `Today!`), injecting `Xm/day` reminders into Overview alerts &amp; AI Coach tips.
* **`MVP-22` — Weekly `Mon–Sun` Timetable (Planned vs. Actual)**: Weekday block chips (`Mon–Sun · Subject (Xm)`) aggregated against logged 7-day actual minutes via color-shifting `LinearProgressIndicator` bars.
* **`MVP-23` — Study Streak Engine, Focus Coins &amp; 5 Mastery Badges**: `_computeStreak` counts contiguous days backwards from today/yesterday. Tracks `focusCoins` (`120` seeded) and unlocks 5 badges in `CoachTab`: **`First Sprint`**, **`3-Day Consistency`** (`>=3d`), **`Weekly Target Hit`** (`>=goal`), **`Deep Focus Guard`** (zero-distraction `100%` sprint), **`Comeback Kid`** (all subjects `>=3.5` avg confidence).

### Track E — AI Coach, Quizzes, Social Squads, Auth, Parent Portal &amp; Checkout (`MVP-24`–`MVP-28`)

* **`MVP-24` — Hybrid Groq `llama-3.3-70b-versatile` + Zero-Key Heuristic AI Coach**: Combines offline `AnalyticsEngine.computeLocalCoach` (`Start Xm <Subject>` CTA) with live `POST /api/coach/ask` (`12s` timeout) grounded in 7-day metrics, rendering answers inside an accessible `liveRegion: true` card.
* **`MVP-25` — Class &amp; Board-Calibrated Topic Quiz Generator**: `TopicQuizDialog` calls `POST /api/quiz/generate` (Groq JSON mode for `Class 6–12` / `Dropper` &times; `CBSE / ICSE / State Board / JEE / NEET / CUET / Olympiad`). Falls back offline to `CurriculumQuizBank` (`Maths`, `Science`, `Computer Science`, and generic structured recall MCQs with competitive vs. board branching), grading inline with explanations and recording `TopicQuizAttempt` scores.
* **`MVP-26` — Study Groups, Top-3 Live Room Podium, Ranked Leaderboard &amp; WhatsApp Share**: Create groups (`>=3` chars), join by code or `?group=CODE` URL, view live `X studying now` counter, **`_StudyRoomPodium`** (`#2` left, `#1` trophy crown center, `#3` right), ranked leaderboard formula **`points = weeklyMinutes + (quizAvgPercent * 2) + (streakDays * 15)`**, 3 quick check-in chips (`Starting 25m Pomodoro!`, `Just passed a Topic Quiz!`, `Who is revising Science?`), speech-bubble chat, manual `Update Rank`, and **WhatsApp (`wa.me` / `com.whatsapp`)** + OS Share Sheet invites.
* **`MVP-27` — Salted Crypto Auth, Demo Mode &amp; `144x144` Cropped Account Avatars**: `AuthScreen` &amp; SSR `/auth`, `/login`, `/signup` feature Show/Hide toggle, **4-tier Password Strength Meter** (`Weak` `0.25`, `Fair` `0.55`, `Good` `0.80`, `Strong` `1.0`), Role (`Student`/`Parent` — Parents auto-route to `ParentTab`), Class/Board onboarding, 1-click **Student/Parent Demo** launcher, and `UserAvatar` supporting 5 `kAvatarPresets` or photo upload compressed client-side to **`144x144` square JPEG Data URIs** (HTML `<canvas>` / Kotlin `BitmapFactory`).
* **`MVP-28` — Parent Progress Portal, Reward Gate, Read-Only Share Links &amp; Dual-Mode Razorpay Checkout**: `ParentTab` shows `PASS ACTIVE` vs `PREVIEW` pill, `GoalRadialRing`, 4-tile **Weekly Student Snapshot**, Attention Needed alerts, editable Reward Goal, scored quiz cards, Copy/WhatsApp reports, and **Reward Milestone Gate** (`progressRatio >= 1.0 && avgQuizPercent >= 75`). Activates **`₹199/Month`**, **`₹499/Term`**, or Focus Pledges (`₹50/₹100/₹250`, granting `+50` / `+100 Focus Coins`) via Razorpay v1 orders + HMAC-SHA256 verification (`checkout.js` on Web; `RazorpayCheckoutActivity` `WebView` + UPI router on Android APK). Includes SSR **`/share/:shareId`** read-only snapshots and `CoachTab` PWA `Install App` + `Reset Sample Data` + `Clear All Data`.

---

## 6. 14 Immutable Domain Models &amp; Multi-Tier Database Schemas

**Dart Models (`studysprint/lib/models/study_models.dart`, `790` lines)**: `StudySession` (bounds-clamped `confidence 1..5`, `focusIntegrity 0..100`, `distractionCount 0..999`), `StudentProfile`, `QuizQuestion`, `TopicQuizAttempt`, `ParentPortalConfig`, `GroupMember` (`points` getter), `GroupMessage`, `StudyGroup` (`rankedMembers`, `totalGroupMinutes`), `SyllabusTopic`, `ExamTarget` (`dailyTargetMinutes 10..600`), `TimetableBlock` (`weekday 1..7`, `plannedMinutes 10..600`), `BlockedAppRule` (`dailyLimitMinutes 0..300`, `usedMinutesToday 0..600`), `FocusPledge` (`amountInr 10..5000`), and `WorkspaceData`.

| Tier | Engine &amp; File | Collections / Keys | Write &amp; Resilience Strategy |
| :--- | :--- | :--- | :--- |
| **Primary Origin DB** | **MongoDB (`studysprint` DB)** ([`storage.mjs`](studysprint/server/storage.mjs)) | `workspaces`, `users`, `shares`, `focus_status`, `groups` | `MongoClient(MONGODB_URI, { serverSelectionTimeoutMS: 4000 })`; `findOne` reads, `updateOne(..., { upsert: true })` / `insertOne` writes. |
| **Zero-Config Fallback** | **Atomic JSON (`data/store.json`)** ([`storage.mjs`](studysprint/server/storage.mjs)) | Mirrored `memory` maps | Serialized `_writeQueue` writes `store.json.tmp` then commits via atomic `fs.rename`. |
| **Global Edge Store** | **Cloudflare Workers KV (`STUDY_KV`)** ([`src/index.ts`](studysprint/cloudflare/src/index.ts)) | `ws:<workspaceId>`, `user:<email>`, `focus:<workspaceId>`, `share:<shareId>`, `group:<CODE>` | Globally replicated edge KV namespace bound as `env.STUDY_KV`. |
| **Offline Client Store** | **`SharedPreferences` / `localStorage`** ([`storage_service.dart`](studysprint/lib/services/storage_service.dart)) | `studysprint_workspace_v1`, `studysprint_initialized_v1`, `studysprint_ws_id_v1`, `studysprint_api_url_v1` | Immediate local write + `Random.secure()` `ss_<12-hex>` anonymous workspace IDs. |

---

## 7. Complete REST API, SSR Routes, Timeouts &amp; Sample JSON Payloads

All routes execute identically on **Cloudflare Workers** (`cloudflare/src/index.ts`) and **Express 5** (`server/app.mjs`). Client timeouts from [`api_sync_service.dart`](studysprint/lib/services/api_sync_service.dart) are listed explicitly:

| Method | Path | Timeout | Scope | Purpose |
| :--- | :--- | :---: | :--- | :--- |
| `GET` | `/api/health` | `3s` | Public | Health, DB engine (`MongoDB` / `Local JSON Store` / `Cloudflare Workers KV`), AI/Razorpay flags |
| `POST` | `/api/auth/signup` | `6s` | Public / `X-Workspace-Id` | Creates user with salted hash + Class/Board |
| `POST` | `/api/auth/login` | `6s` | Public | Constant-time credential verification returning `{ workspaceId, profile }` |
| `GET` | `/auth`, `/login`, `/signup`, `/download`, `/apk` | — | Public | Dark-mode SSR authentication portals &amp; APK download landing page |
| `GET` / `PUT` | `/api/workspace` | `4s` | `X-Workspace-Id` | Reads or persists validated `WorkspaceData` JSON |
| `POST` | `/api/sessions` | — | `X-Workspace-Id` | Validates date/bounds (`400` on invalid) + prepends session (`201`) |
| `GET` / `POST` | `/api/focus-status` | `3s` | `X-Workspace-Id` | Syncs active Focus Lock, blocked domains/packages &amp; Shorts flag |
| `POST` | `/api/coach/ask` | `12s` | `X-Workspace-Id` | Groq `llama-3.3-70b-versatile` study coach (`local` fallback) |
| `POST` | `/api/quiz/generate` | `12s` | `X-Workspace-Id` | Generates 3–6 Class/Board MCQs in JSON mode (`CurriculumQuizBank` fallback) |
| `GET` | `/api/groups/:code` | `4s` | Public / Member | Fetches group leaderboard &amp; chat stream |
| `POST` | `/api/groups`, `/:code/join`, `/:code/message` | `5s`/`4s`/`4s` | `X-Workspace-Id` | Creates group, joins/syncs member stats, posts chat message |
| `POST` | `/api/pledge/create-order` | `8s` | `X-Workspace-Id` | Creates Razorpay Test order (`INR 10–5000`) or `sandbox` fallback |
| `POST` | `/api/pledge/verify` | `5s` | `X-Workspace-Id` | Constant-time `HMAC-SHA256` signature verification (`orderId|paymentId`) |
| `POST` / `GET` | `/api/share`, `/share/:shareId` | `4s` | `X-Workspace-Id` (create) | Creates &amp; renders anonymous read-only progress snapshot HTML |

```json
// GET /api/health (HTTP 200)
{ "ok": true, "service": "StudySprint API", "database": "Cloudflare Workers KV", "groqConfigured": true, "razorpayTestConfigured": true }

// POST /api/sessions — Impossible calendar date (HTTP 400)
{ "date": "2026-02-30", "subject": "Science", "minutes": 30, "confidence": 3 }
// Response: { "error": "Invalid or impossible calendar date." }

// POST /api/pledge/create-order (HTTP 200 without Razorpay keys)
{ "amountInr": 100 }
// Response: { "mode": "sandbox", "amountPaise": 10000, ... }
```

---

## 8. Native Android Manifest, Accessibility XML &amp; Chrome MV3 Extension

* **Android Gradle ([`build.gradle.kts`](studysprint/android/app/build.gradle.kts))**: `applicationId = "com.example.studysprint"`, `compileSdk = flutter.compileSdkVersion`, `minSdk = flutter.minSdkVersion`, `targetSdk = flutter.targetSdkVersion`, Java/Kotlin JVM Target `11`.
* **Permissions ([`AndroidManifest.xml`](studysprint/android/app/src/main/AndroidManifest.xml))**: `INTERNET`, `PACKAGE_USAGE_STATS`, `SYSTEM_ALERT_WINDOW`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, `POST_NOTIFICATIONS`, `BIND_ACCESSIBILITY_SERVICE` (`foregroundServiceType="specialUse"` subtype property declared).
* **Accessibility Config ([`accessibility_service_config.xml`](studysprint/android/app/src/main/res/xml/accessibility_service_config.xml))**: `typeWindowStateChanged|typeWindowContentChanged`, `flagReportViewIds|flagRetrieveInteractiveWindows`, `canRetrieveWindowContent="true"`, `notificationTimeout="120"`.
* **`MethodChannel("studysprint/app_blocker")` (`14` Methods in `MainActivity.kt`)**: `hasUsageAccess`, `openUsageAccessSettings`, `hasOverlayPermission`, `openOverlaySettings`, `hasAccessibilityPermission`, `openAccessibilitySettings`, `openAppSettings`, `setFocusShield`, `openRazorpayCheckout`, `startSoundscape`, `stopSoundscape`, `setSoundscapeVolume`, `pickAvatarImage`, `shareText`.
* **PWA Config ([`web/manifest.json`](studysprint/web/manifest.json))**: `display: "standalone"`, `background_color: "#050505"`, `theme_color: "#83D65C"`, standard &amp; maskable `192x192` + `512x512` icons.
* **Chrome MV3 Extension Install**: `chrome://extensions` &rarr; **Developer mode ON** &rarr; **Load unpacked** &rarr; `studysprint/extension/` &rarr; click **StudySprint Shield** popup &rarr; enter API URL + optional Workspace ID.

---

## 9. Security, Cryptography &amp; WCAG 2.1 AA Verification

* **Zero Tracked Secrets**: `GROQ_API_KEY`, `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, and `MONGODB_URI` stay in gitignored `.env` files or Cloudflare runtime secrets (`.wrangler/`, `.cloudflare/`, `node_modules/`, `build/`, and `web/downloads/` stay excluded).
* **Cryptography**: Web Crypto `PBKDF2-SHA256` (`100,000` iterations, 16-byte salt) on Workers; `crypto.scryptSync` (`64-byte` key) + `crypto.timingSafeEqual` on Express 5; constant-time `HMAC-SHA256` across Razorpay callbacks (`expected = HMAC_SHA256(RAZORPAY_KEY_SECRET, "${orderId}|${paymentId}")`).
* **WCAG 2.1 AA Contrast Ratios**: `#83D65C` lime on `#171817` (`&gt; 9.6:1`), `#FCFFFA` text on `#171817` (`&gt; 14:1`), `#0D0D0D` ink on `#83D65C` CTAs (`10.8:1`), `#A1A69F` muted labels on `#171817` (`&gt;= 6.7:1`). Verified via `androidTapTargetGuideline`, `labeledTapTargetGuideline`, and `textContrastGuideline` at **`375x812`** and **`2.0x` text scale**.

---

## 10. Failure Modes, ADRs, Test Traceability Matrix &amp; Roadmap

### 10.1 Failure-Mode &amp; Synchronization Edge-Case Matrix

| Failure / Edge Case | Detection | Graceful Fallback Verified in Code |
| :--- | :--- | :--- |
| `MONGODB_URI` missing / unreachable | `serverSelectionTimeoutMS: 4000` | Falls back to `data/store.json` atomic `.tmp` &rarr; `fs.rename` queue (`WorkspaceStore`). |
| `GROQ_API_KEY` omitted / timeout | Env guard &amp; `12s` HTTP timeout | Coach returns `source: 'local'` heuristic; Quiz uses `CurriculumQuizBank.generate`. |
| Razorpay keys omitted / checkout error | Env guard &amp; `onError` handler | Returns `{ mode: 'sandbox' }` with confirmation dialog (`sandbox_verified`). |
| Backend offline / static Web launch | `checkHealth` (`3s` timeout) | App stays 100% functional on `SharedPreferences` / `localStorage`. |
| Android `wm.addView` overlay error | `try/catch` in `FocusAccessibilityService` | Executes `performGlobalAction(GLOBAL_ACTION_HOME)` + `launchStudySprint()`. |
| WhatsApp missing / no Web Share API | Native `ActivityNotFound` / JS check | Falls back `com.whatsapp` &rarr; `Intent.createChooser` &rarr; `Clipboard.setData` (`wa.me`). |
| IST/APAC vs. UTC edge clock skew | `localTodayIso()` on Edge &amp; Express | Shifts server upper date bound to `UTC+14:00` so valid "today" logs never false-reject. |
| Android 13/14+ Restricted Settings | `!_androidAccessibility` check | Renders **Open App Info (Restricted Fix)** button guiding user to unlock Accessibility. |

### 10.2 Key Architecture Decision Records (ADRs)

* **ADR-01 (`ChangeNotifier` over heavy state libs)**: Zero code-gen overhead, tiny bundle, clean separation of pure domain math (`AnalyticsEngine`, `StudyDateUtils`, `StudyValidators`).
* **ADR-02 (`CustomPainter` over chart packages)**: Exact `#050505` / `#83D65C` visuals, `RepaintBoundary` isolation, overflow-free at `375px` &amp; `2.0x` text scale.
* **ADR-03 (`TYPE_ACCESSIBILITY_OVERLAY` over polling-only overlays)**: Instant app lock + `AccessibilityNodeInfo` ViewID inspection for Shorts/Reels while keeping `FocusShieldService` (`UsageStatsManager`) as backup.
* **ADR-04 (Procedural DSP Audio over bundled MP3s)**: Zero static media bloat with offline switching across 5 ambient study soundscapes.
* **ADR-05 (Dual Edge `STUDY_KV` + Origin `MongoDB` parity)**: Identical REST contract running globally at the edge (`cf CLI`) or self-hosted on MongoDB / JSON.

### 10.3 Automated Requirement-to-Test Traceability (`12` Verified Tests)

| Test Case Name | Suite File | Verified Scope |
| :--- | :--- | :--- |
| `rejects impossible calendar dates and future dates` | `test/widget_test.dart` | `MVP-01` (`2026-02-30`, `2026-02-29`, leap `2024-02-29`, `2026-04-31`, future) |
| `rejects blank subjects, negative/zero minutes, and invalid goals` | `test/widget_test.dart` | `MVP-01`, `MVP-02` (`StudyValidators`) |
| `last 7 days window includes today and 6 preceding days only` | `test/widget_test.dart` | `MVP-03` (`[today - 6d, today]`) |
| `Riya sample shows 3h studied, 7h short, Science 3-day neglect, and clears on new Science log` | `test/widget_test.dart` | `MVP-03`, `MVP-04`, `MVP-05` |
| `spaced repetition schedules earlier review for lower confidence` | `test/widget_test.dart` | `MVP-20` (`+1d` vs `+7d`) |
| `updates Class/Board, generates curriculum quiz, scores attempt, and updates Parent & Leaderboard` | `test/widget_test.dart` | `MVP-25`, `MVP-26`, `MVP-27`, `MVP-28` |
| `renders all tabs without overflow on 375px mobile including Groups, Coach, Parent` | `test/widget_test.dart` | All 7 tabs + Auth landing at `375x812` |
| `meets WCAG tap target, labeled target, contrast guidelines and 2.0x text scaling` | `test/widget_test.dart` | WCAG 2.1 AA (`androidTapTarget`, `labeledTapTarget`, `textContrast`) |
| `opens Login / Sign Up page on launch and updates Class & Board locally` | `test/widget_test.dart` | `MVP-27` onboarding flow |
| `date & session validator rejects impossible and future dates` | `server/test/api.test.mjs` | Express validation parity |
| `Express REST API persists sessions, validates input, and creates share links` | `server/test/api.test.mjs` | `/api/health`, `/api/sessions`, `/api/workspace`, `/api/coach/ask`, `/api/share`, `/api/pledge/create-order` |
| `serves /api/health, auth signup/login, session validation, and /auth HTML` | `cloudflare/test/index.test.ts` | `workerd` edge parity, `PBKDF2`, SSR `/auth`, `/login`, `/signup`, `/download` |

### 10.4 Known Constraints &amp; Production Roadmap

* **Constraints**: Workspace sync uses **last-write-wins full snapshots (`PUT /api/workspace`)**; sideloaded APKs require one-time **Restricted Settings** unlock on Android 13+; desktop web-domain blocking uses the unpacked Chrome MV3 extension.
* **Roadmap**: **(1)** Record-level delta/CRDT sync with optimistic ETag conflict handling; **(2)** FCM / Web Push spaced-repetition reminders &amp; parent weekly digests; **(3)** GitHub Actions CI (`flutter analyze`, `flutter test`, `vp test`, `node:test`, Playwright); **(4)** Release keystore signing &amp; Chrome Web Store publication.

---

## 11. ATS Technical Skills Taxonomy &amp; Local Build/Deploy Guide

**Keywords &amp; Competencies**: `Flutter 3.29`, `Dart 3.7`, `Material 3`, `CustomPainter`, `ChangeNotifier`, `PWA`, `package:web`, `Kotlin`, `Android SDK`, `AccessibilityService`, `TYPE_ACCESSIBILITY_OVERLAY`, `AccessibilityNodeInfo`, `ForegroundService`, `UsageStatsManager`, `AudioTrack PCM DSP`, `Android WebView`, `@JavascriptInterface`, `BitmapFactory`, `MethodChannel`, `Chrome Extension Manifest V3`, `Service Workers`, `CSP`, `Cloudflare Workers`, `Workers KV`, `cf CLI`, `Vite`, `TypeScript`, `Node.js`, `Express 5`, `MongoDB`, `Atomic JSON I/O`, `REST API`, `SSR`, `Groq API`, `LLaMA-3.3-70B`, `Razorpay Orders API`, `HMAC-SHA256`, `PBKDF2-SHA256`, `scryptSync`, `timingSafeEqual`, `WCAG 2.1 AA`, `flutter_test`, `Vitest`, `workerd`, `node:test`.

### Environment Variables (Never Committed)
`PORT` (Express default `4000`) &bull; `MONGODB_URI` (Express MongoDB URI; falls back to `data/store.json`) &bull; `GROQ_API_KEY` (Express &amp; Cloudflare; local fallbacks if omitted) &bull; `RAZORPAY_KEY_ID` &amp; `RAZORPAY_KEY_SECRET` (Express &amp; Cloudflare Test Mode).

```bash
# 1. Flutter Analysis, Tests, Web PWA & Android Release APK
cd studysprint && flutter pub get && flutter analyze && flutter test
flutter build web --release && flutter build apk --release

# 2. Express 5 + MongoDB / Atomic JSON Server
cd studysprint/server && npm install && npm test && npm start

# 3. Cloudflare Workers Typecheck, workerd Tests & cf Deploy
cd studysprint/cloudflare && npm install && npm run typecheck && npm test && npm run deploy
```

| Verification Gate | Exact Command | Latest Observed Result |
| :--- | :--- | :--- |
| **Flutter Static Analysis** | `cd studysprint && flutter analyze` | **0 issues** (`No issues found!`) |
| **Flutter Unit, Widget &amp; WCAG AA** | `cd studysprint && flutter test --no-pub` | **9/9 passed** |
| **Express 5 API Integration** | `cd studysprint/server && npm test` | **2/2 passed** (`node --test test/api.test.mjs`) |
| **Cloudflare Typecheck &amp; `workerd`** | `cd studysprint/cloudflare && npm run typecheck && npm test` | **0 TS errors** across 5 files; **1/1 passed** (`vp test`) |
| **Live Production (`cf deploy`)** | `https://studysprint.developermeetratwani.workers.dev` | Version `48ff46df-7d6c-4169-84b1-a2463d3031a8` (`v1.0.6+7` Web + `23.0 MB` APK); **0 console errors**, **0 HTTP 4xx/5xx** |
