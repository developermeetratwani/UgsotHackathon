<div align="center">
  <img src="studysprint/assets/images/logo.jpg" alt="StudySprint Logo" width="124" height="124" style="border-radius: 24px;" />
  <h1>StudySprint — Smart Study Planner, AI Coach, Native App Shield &amp; Study Operating System</h1>
  <p>
    <strong>Full-Stack Offline-First Cross-Platform Student Productivity Platform</strong><br />
    Flutter Web &amp; Android (Dart) &bull; Native Android Kotlin (`AccessibilityService` + `AudioTrack` + `WebView`) &bull; Cloudflare Workers + Edge KV &bull; Node.js &amp; Express 5 &bull; MongoDB &bull; Groq LLaMA-3.3-70B &bull; Razorpay Test Mode &bull; Chrome Extension (Manifest V3)
  </p>
  <p>
    <strong>Live Web App:</strong>
    <a href="https://studysprint.developermeetratwani.workers.dev">https://studysprint.developermeetratwani.workers.dev</a>
    &bull; <a href="https://studysprint.developermeetratwani.workers.dev/download">Android APK Download (v1.0.4)</a>
    &bull; <a href="https://studysprint.developermeetratwani.workers.dev/auth">SSR Auth Portal (/auth)</a>
    &bull; <a href="https://studysprint.developermeetratwani.workers.dev/api/health">Edge API Health (/api/health)</a>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Version-1.0.4%2B5-83D65C?style=flat-square&labelColor=081106" alt="Version 1.0.4+5" />
    <img src="https://img.shields.io/badge/Flutter-3.29%2B-02569B?logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-%5E3.7.2-0175C2?logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Android-Kotlin%20Accessibility%20Shield-3DDC84?logo=android&logoColor=black" alt="Android Kotlin" />
    <img src="https://img.shields.io/badge/Cloudflare%20Workers-KV%20%2B%20Assets-F38020?logo=cloudflare&logoColor=white" alt="Cloudflare Workers" />
    <img src="https://img.shields.io/badge/Node.js-Express%205-339933?logo=nodedotjs&logoColor=white" alt="Node.js Express 5" />
    <img src="https://img.shields.io/badge/Database-Workers%20KV%20%7C%20MongoDB%20%7C%20JSON-47A248?logo=mongodb&logoColor=white" alt="Databases" />
    <img src="https://img.shields.io/badge/AI-Groq%20LLaMA%203.3%2070B-83D65C" alt="Groq AI" />
    <img src="https://img.shields.io/badge/Payments-Razorpay%20HMAC%20Test-0C2451" alt="Razorpay" />
    <img src="https://img.shields.io/badge/Extension-Chrome%20Manifest%20V3-4285F4?logo=googlechrome&logoColor=white" alt="Chrome Manifest V3" />
    <img src="https://img.shields.io/badge/Accessibility-WCAG%202.1%20AA-166534" alt="WCAG 2.1 AA" />
  </p>
</div>

---

## Table of Contents

1. [Executive Overview &amp; Problem Statement Solved](#executive-overview--problem-statement-solved)
2. [System Architecture &amp; Engineering Diagrams](#system-architecture--engineering-diagrams)
   - [2.1 Multi-Surface Architecture Diagram](#21-multi-surface-architecture-diagram)
   - [2.2 Android Native Bridge, Blocker &amp; Checkout Architecture](#22-android-native-bridge-blocker--checkout-architecture)
   - [2.3 Core Domain Model Class Diagram](#23-core-domain-model-class-diagram)
   - [2.4 Focus Shield, Soundscapes, AI Quiz &amp; WhatsApp Share Sequence](#24-focus-shield-soundscapes-ai-quiz--whatsapp-share-sequence)
   - [2.5 Date Validation, Smart Alerts &amp; Spaced Repetition Decision Tree](#25-date-validation-smart-alerts--spaced-repetition-decision-tree)
3. [Complete Feature Matrix (`F1–F6` &amp; Full-Stack Extensions)](#complete-feature-matrix-f1f6--full-stack-extensions)
4. [Exhaustive Module &amp; Function-by-Function Reference](#exhaustive-module--function-by-function-reference)
   - [4.1 Entry, Theme, Calendar &amp; Validation Utilities](#41-entry-theme-calendar--validation-utilities)
   - [4.2 Domain Models &amp; Serialization (`study_models.dart`)](#42-domain-models--serialization-study_modelsdart)
   - [4.3 Analytics, Smart Alerts, Spaced Repetition &amp; Coach Engine](#43-analytics-smart-alerts-spaced-repetition--coach-engine)
   - [4.4 Curriculum Quiz Bank, Sample Seeder &amp; Local Storage](#44-curriculum-quiz-bank-sample-seeder--local-storage)
   - [4.5 REST Sync Client (`api_sync_service.dart`) &amp; State Engine (`study_state.dart`)](#45-rest-sync-client-api_sync_servicedart--state-engine-study_statedart)
   - [4.6 Cross-Platform Audio, Avatar Cropper, Share &amp; Payment Bridge](#46-cross-platform-audio-avatar-cropper-share--payment-bridge)
   - [4.7 Android Kotlin Native Services (`MainActivity`, `Accessibility`, `Shield`, `Audio`, `Razorpay`)](#47-android-kotlin-native-services)
   - [4.8 Chrome Extension Blocker (Manifest V3)](#48-chrome-extension-blocker-manifest-v3)
   - [4.9 UI Screens, Adaptive Shell, CustomPainters &amp; Modal Sheets](#49-ui-screens-adaptive-shell-custompainters--modal-sheets)
   - [4.10 Cloudflare Workers Edge Runtime (`studysprint/cloudflare/`)](#410-cloudflare-workers-edge-runtime-studysprintcloudflare)
   - [4.11 Express 5 + MongoDB / Atomic JSON Server (`studysprint/server/`)](#411-express-5--mongodb--atomic-json-server-studysprintserver)
5. [RESTful API &amp; KV Key Schema Reference](#restful-api--kv-key-schema-reference)
6. [Security, Privacy, Accessibility &amp; Reliability](#security-privacy-accessibility--reliability)
7. [Technical Stack &amp; Competency Summary](#technical-stack--competency-summary)
8. [Repository Layout &amp; Setup Guide](#repository-layout--setup-guide)
9. [Automated Verification &amp; Live Deployment Evidence](#automated-verification--live-deployment-evidence)

---

## Executive Overview &amp; Problem Statement Solved

**StudySprint** (`studysprint/`) is an end-to-end, offline-first study operating system engineered to solve both **academic planning decay** and **real-world digital distraction**. Rather than building a static CRUD checklist, StudySprint unifies:

1. **Strict Academic Planner (`F1–F6`)**: Validates every study log against real calendar geometry (`parseStrictDate` rejects impossible dates like `2026-02-30` and future dates), computes rolling 7-day study windows using UTC-normalized date deltas (`daysBetween`), identifies neglected (`>= 3` days) and lowest-confidence subjects, powers an instant Edit + Undo-Delete history log with multi-filter search & CSV export, and schedules spaced-repetition reviews (`+1d`, `+3d`, `+5d`, `+7d`).
2. **Real Cross-Platform Distraction Blocking**:
   - **Android Native App (`v1.0.4+5`, `app-release.apk`)**: Implements both `FocusAccessibilityService` (`TYPE_ACCESSIBILITY_OVERLAY`, zero-latency window-event & YouTube Shorts / Instagram Reels node inspection) and `FocusShieldService` (`ForegroundService` + `UsageStatsManager` fallback), locking distracting apps cleanly with a `#050505` / `#83D65C` shield overlay.
   - **Desktop Chrome Extension (Manifest V3)**: Polls `/api/focus-status` and redirects distracting social domains, Reels, and Shorts to an extension block screen (`blocked.html`).
   - **Browser Focus Guard**: Tracks tab-switch distractions via `visibilitychange` (`focusIntegrity %`), fullscreen lock, and Focus Pledge stakes.
3. **Offline-Capable Focus Soundscapes &amp; Custom Avatars**:
   - **Zero-asset synthesized ambient music** on both Web (`AudioContext` + `AudioBuffer` filtered noise + chord progression) and Android (`FocusAudioEngine` `AudioTrack` PCM streaming) offering `Lofi Chords`, `Soft Rain`, `Forest Wind`, `Deep Focus 40Hz`, and `White Noise` with live volume control.
   - **Profile Photo &amp; Preset Avatars**: Cross-platform photo upload + client-side `144×144` square JPEG compression (Web HTML `<canvas>` / Android `BitmapFactory`) plus 5 high-contrast preset badges displayed across Profile, Overview, and Leaderboard.
4. **Curriculum AI Coach, Topic Quizzes, WhatsApp Study Groups &amp; Parent Portal**:
   - **Groq `llama-3.3-70b-versatile` + Local Rule/Bank Fallbacks**: Calibrates practice MCQs and study coaching to the student's `Class 6–12` and `CBSE` / `ICSE` / `JEE` / `NEET` / `CUET` track.
   - **Direct WhatsApp &amp; System Sharing**: Spawns `https://wa.me/?text=...` / Android `com.whatsapp` intents and Web `navigator.share` / Android `Intent.createChooser` for squad invites, read-only mentor snapshots, and Parent Weekly Reports.
   - **Dual-Mode Razorpay Test Mode Checkout**: Real server-signed orders (`/api/pledge/create-order`) opening Razorpay Checkout both in browser modals and natively inside Android via `RazorpayCheckoutActivity` (`WebView` + `@JavascriptInterface` + UPI intent routing), verified via HMAC-SHA256 (`/api/pledge/verify`).

---

## System Architecture &amp; Engineering Diagrams

### 2.1 Multi-Surface Architecture Diagram

```mermaid
flowchart TD
    subgraph Client["Cross-Platform Client (Flutter 3.29 / Dart 3.7)"]
        Entry["StudySprintApp -> AuthScreen / HomeShell (NavigationRail & Bottom Bar)"]
        Screens["8 Screens: Auth, Overview, Focus, History, Plan, Groups, Coach, Parent"]
        Widgets["CustomPainter Charts, PomodoroRingPainter, StudySprintLogo, UserAvatar"]
        State["StudyState (ChangeNotifier Engine + Reactive Persistence)"]
        Engine["AnalyticsEngine + StudyValidators + StudyDateUtils + CurriculumQuizBank"]
        Prefs["StorageService (SharedPreferences / LocalStorage)"]
        Bridge["FocusGuardPlatform (Conditional: focus_guard_web vs focus_guard_native)"]
    end

    subgraph AndroidNative["Android Kotlin Runtime (studysprint/android)"]
        MainAct["MainActivity (MethodChannel studysprint/app_blocker)"]
        AccSvc["FocusAccessibilityService (Instant Package + Shorts/Reels Blocker)"]
        FgSvc["FocusShieldService (Foreground UsageStatsManager Fallback)"]
        AudioEng["FocusAudioEngine (AudioTrack Ambient PCM Generator)"]
        PayAct["RazorpayCheckoutActivity (In-App WebView + UPI Handler)"]
    end

    subgraph Edge["Cloudflare Workers Deployment (cf CLI + Vite Plugin)"]
        Assets["Workers Static Assets (build/web + /downloads/studysprint.apk)"]
        Worker["Edge API & SSR Worker (cloudflare/src/index.ts)"]
        KV["Cloudflare Workers KV (STUDY_KV Namespace)"]
    end

    subgraph OriginServer["Self-Hosted Backend (Node.js + Express 5)"]
        Express["Express REST + SSR Server (server/app.mjs)"]
        Adapter["WorkspaceStore (MongoDB Driver / Atomic JSON Queue)"]
    end

    subgraph Extension["Chrome Extension (Manifest V3)"]
        BG["Service Worker (background.js)"]
        Popup["CSP-Safe Popup & Blocker UI (popup.html, blocked.html)"]
    end

    subgraph External["External APIs"]
        Groq["Groq Inference API (llama-3.3-70b-versatile)"]
        Razorpay["Razorpay Test Orders & Checkout API"]
    end

    Entry --> Screens
    Screens --> Widgets
    Screens --> State
    State --> Engine
    State --> Prefs
    State --> Bridge
    Bridge --> MainAct
    MainAct --> AccSvc
    MainAct --> FgSvc
    MainAct --> AudioEng
    MainAct --> PayAct
    State -. "Same-Origin / Live Edge REST + X-Workspace-Id" .-> Worker
    State -. "Optional Self-Hosted REST" .-> Express
    Worker --> Assets
    Worker --> KV
    Express --> Adapter
    BG -. "Polls /api/focus-status" .-> Worker
    BG -. "Polls /api/focus-status" .-> Express
    BG --> Popup
    Worker -. "LLM Quiz & Coach" .-> Groq
    Worker -. "Order Create & HMAC Verify" .-> Razorpay
    Express -. "LLM Quiz & Coach" .-> Groq
    Express -. "Order Create & HMAC Verify" .-> Razorpay
```

### 2.2 Android Native Bridge, Blocker &amp; Checkout Architecture

```mermaid
flowchart LR
    Dart["Flutter Dart (focus_guard_native.dart)"] -- "MethodChannel('studysprint/app_blocker')" --> MC["MainActivity.kt"]

    MC -- "setFocusShield" --> Prefs["SharedPreferences Rules"]
    MC -- "openAccessibilitySettings" --> Acc["FocusAccessibilityService.kt"]
    MC -- "hasUsageAccess / openOverlaySettings" --> Fg["FocusShieldService.kt"]
    MC -- "startSoundscape / setVolume / stop" --> Audio["FocusAudioEngine.kt (AudioTrack PCM)"]
    MC -- "openRazorpayCheckout" --> Rzp["RazorpayCheckoutActivity.kt (WebView)"]
    MC -- "pickAvatarImage" --> Img["ACTION_GET_CONTENT -> 144x144 JPEG Base64"]
    MC -- "shareText(preferWhatsApp)" --> WA["WhatsApp Intent / System Chooser"]

    Acc -- "TYPE_WINDOW_STATE_CHANGED & Shorts/Reels Node Scan" --> Lock["#050505 / #83D65C Full-Screen Shield Overlay"]
    Fg -- "1200ms UsageStatsManager Poll Fallback" --> Lock
    Rzp -- "StudySprintPay @JavascriptInterface" --> MC
```

### 2.3 Core Domain Model Class Diagram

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
        +bool alwaysShieldApps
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
        +String avatarData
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
        +String studentClass
        +String boardOrExam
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
        +String paidAt
        +String rewardGoal
    }

    WorkspaceData *-- StudySession
    WorkspaceData *-- StudentProfile
    WorkspaceData *-- ParentPortalConfig
    StudyGroup *-- GroupMember
```

### 2.4 Focus Shield, Soundscapes, AI Quiz &amp; WhatsApp Share Sequence

```mermaid
sequenceDiagram
    actor Student
    participant UI as "FocusTab / GroupsTab / AuthScreen"
    participant State as "StudyState"
    participant Bridge as "FocusGuardPlatform (Web JS / Kotlin)"
    participant API as "Cloudflare Worker / Express"
    participant RZ as "Razorpay Checkout & HMAC"

    Student->>UI: "Uploads Profile Photo & Chooses Track (Lofi Chords / Soft Rain)"
    UI->>Bridge: "pickAvatarImage() -> 144x144 JPEG Base64"
    Student->>State: "startTimer() + soundscape != 'No Music'"
    State->>Bridge: "startAmbientSoundscape + attachVisibilityListener + syncNativeAppBlocker(true)"
    State->>API: "POST /api/focus-status (active=true, blockedDomains, blockShorts)"
    Student->>State: "logCompletedSprint(confidence, tag)"
    State->>API: "PUT /api/workspace (+25 or +10 Focus Coins)"
    Student->>API: "POST /api/quiz/generate (Class & Board calibrated MCQs)"
    Student->>UI: "Taps WhatsApp Share in Groups / Coach / Parent"
    UI->>Bridge: "shareText(preferWhatsApp=true) -> wa.me / com.whatsapp Intent"
    Student->>RZ: "POST /api/pledge/create-order -> Checkout Modal/WebView -> POST /api/pledge/verify"
    RZ-->>State: "HMAC verified -> activates FocusPledge / ParentPortalConfig"
```

### 2.5 Date Validation, Smart Alerts &amp; Spaced Repetition Decision Tree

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

## Complete Feature Matrix (`F1–F6` &amp; Full-Stack Extensions)

| Module | Delivered Capabilities | Key Files |
| :--- | :--- | :--- |
| **F1 — Validated Session Logging** | Strict calendar date checks (`YYYY-MM-DD`, rejects `2026-02-30` & future dates), subject (`2–50` chars), topic, minutes (`1–1440`), confidence (`1–5`), concept tag (`None`, `Needs Practice`, `Formula Weak`, `Solved Mock`). | [`validators.dart`](studysprint/lib/core/validators.dart), [`session_editor_sheet.dart`](studysprint/lib/widgets/session_editor_sheet.dart) |
| **F2 — Persistent History** | Reverse-chronological sorting (`date DESC`, `createdAt DESC`), offline persistence (`shared_preferences`), cloud sync (`PUT /api/workspace`). | [`history_tab.dart`](studysprint/lib/screens/history_tab.dart), [`storage_service.dart`](studysprint/lib/services/storage_service.dart) |
| **F3 — Instant Edit &amp; Undo Delete** | Edits and deletions immediately recompute charts, KPIs, alerts, streaks, and group rank; Undo snackbar restores deleted items. | [`study_state.dart`](studysprint/lib/state/study_state.dart) |
| **F4 — Multi-Filter Search &amp; CSV** | Text query across subject/topic/tag, Subject dropdown, `"Weak Concepts"` filter, `All` / `7D` / `30D` / custom range filters, and downloadable CSV report. | [`history_tab.dart`](studysprint/lib/screens/history_tab.dart), [`focus_guard_web.dart`](studysprint/lib/services/focus_guard_web.dart) |
| **F5 — Weekly Goal &amp; Charts** | Editable weekly hours goal (`0 < h <= 168`), KPI summary row, custom-painted Subject Hours bars, Daily Study bars, and Confidence Progression line+area chart. | [`overview_tab.dart`](studysprint/lib/screens/overview_tab.dart), [`charts.dart`](studysprint/lib/widgets/charts.dart) |
| **F6 — Smart Date Alerts** | Per-subject neglect alerts at `>= 3d` (`critical` at `>= 5d`), Weekly Target Gap alerts, Upcoming Exam alerts (`0–7d`), and Weakest Subject alerts. | [`analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart) |
| **Auth, Class/Exam &amp; Avatar Picker** | Direct Login/Sign-Up landing with Guest Demo bypass, Student/Parent role, Class (`6–12` / `Dropper`), Board/Exam (`CBSE`, `ICSE`, `JEE`, `NEET`, `CUET`), `144×144` photo upload + 5 preset avatars, PBKDF2/scrypt hashing. | [`auth_screen.dart`](studysprint/lib/screens/auth_screen.dart), [`brand_logo.dart`](studysprint/lib/widgets/brand_logo.dart), [`profile_setup_sheet.dart`](studysprint/lib/widgets/profile_setup_sheet.dart) |
| **Focus Shield, Music &amp; YouTube Study Mode** | Pomodoro timer (`15/25/45/50m`), Strict Mode toggle, **6 Focus Soundscapes** (`No Music`, `Lofi Chords`, `Soft Rain`, `Forest Wind`, `Deep Focus 40Hz`, `White Noise`) + Volume slider, YouTube Study Mode toggles, Chrome Extension blocker, and Android `FocusAccessibilityService` + `FocusShieldService`. | [`focus_tab.dart`](studysprint/lib/screens/focus_tab.dart), [`FocusAudioEngine.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/FocusAudioEngine.kt), [`FocusAccessibilityService.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/FocusAccessibilityService.kt) |
| **AI Coach &amp; Topic Quizzes** | Personalized study tips & Class/Exam-calibrated MCQs powered by Groq `llama-3.3-70b-versatile` with instant local fallback + Focus Coins & 5 Mastery Badges. | [`coach_tab.dart`](studysprint/lib/screens/coach_tab.dart), [`topic_quiz_dialog.dart`](studysprint/lib/widgets/topic_quiz_dialog.dart), [`curriculum_quiz_bank.dart`](studysprint/lib/services/curriculum_quiz_bank.dart) |
| **Study Groups, Parent Portal &amp; Razorpay** | Invite-code Study Rooms, 3-person Study Room Podium + ranked Leaderboard, live chat, **direct WhatsApp &amp; System Share**, Parent Weekly Portal, and live **Razorpay Test Mode** Checkout on both Web and native Android `WebView`. | [`groups_tab.dart`](studysprint/lib/screens/groups_tab.dart), [`parent_tab.dart`](studysprint/lib/screens/parent_tab.dart), [`RazorpayCheckoutActivity.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/RazorpayCheckoutActivity.kt) |

---

## Exhaustive Module &amp; Function-by-Function Reference

### 4.1 Entry, Theme, Calendar &amp; Validation Utilities

* **[`lib/main.dart`](studysprint/lib/main.dart)**
  * `main()`: Calls `WidgetsFlutterBinding.ensureInitialized()`, creates and initializes `StudyState()`, and mounts `StudySprintApp`.
  * `StudySprintApp`: Launches directly onto `AuthScreen` when `!state.data.profile.isLoggedIn && !_enteredAsGuest`, transitioning smoothly into `HomeShell` upon Sign In, Sign Up, or Guest Demo tap.
* **[`lib/core/app_theme.dart`](studysprint/lib/core/app_theme.dart) — `AppTheme`**
  * Nocturnal high-contrast dark forest & lime tokens (`Brightness.dark`): `canvasBlack` (`#050505`), `cardDark` (`#111111`), `surfaceDark` (`#171817`), `surfaceHigh` (`#20211F`), `forestDark` (`#113601`), `mossyTint` (`#162312`), `brandLime` (`#83D65C`), `brandLimeBright` (`#A3E882`), `crispWhite` (`#FCFFFA`), `ctaInk` (`#0D0D0D`), `mutedGray` (`#A1A69F` — `>= 6.7:1` on `#171817`), `starGold` (`#FCBB00`), `danger` (`#FF7B7B`).
  * `buildTheme()`: Enforces rounded pill buttons (`minimumSize: Size(48, 48)`), dark card hairlines (`lineBorder`), high-contrast switches/chips, and `AppTheme` consistency across dialogs and bottom sheets.
* **[`lib/core/date_utils.dart`](studysprint/lib/core/date_utils.dart) — `StudyDateUtils`**
  * `todayIso([DateTime? now])`, `formatLocalDate(DateTime dt)`, `parseStrictDate(String raw)` (validates regex + round-trip calendar overflow equality so `2026-02-30` / `2026-04-31` return `null`), `daysBetween(fromIso, toIso)` (UTC-normalized to prevent DST drift), `addDays(iso, deltaDays)`, `isWithinLast7Days(entryDate, todayIso)` (`0 <= delta <= 6`), `formatFriendly`, `formatHours`, `formatMinutesCompact`.
* **[`lib/core/validators.dart`](studysprint/lib/core/validators.dart) — `StudyValidators`**
  * `validateStudyDate`, `validateExamDate`, `validateSubject` (`2..50` chars), `validateMinutes` (`1..1440`), `validateConfidence` (`1..5`), `validateWeeklyGoalHours` (`0 < h <= 168`).

### 4.2 Domain Models &amp; Serialization ([`study_models.dart`](studysprint/lib/models/study_models.dart))

* **`StudySession`**: `id`, `date`, `subject`, `topic`, `minutes`, `confidence` (`1..5`), `tag`, `focusIntegrity` (`0..100`), `distractionCount`, `createdAt`.
* **`StudentProfile`**: `name`, `studentClass`, `boardOrExam`, `profileCustomized`, `email`, `role` (`Student` | `Parent`), `isLoggedIn`, and optional `avatarData` (supports both `preset:<name>` and compressed JPEG `data:image/jpeg;base64,...`).
* **`QuizQuestion` &amp; `TopicQuizAttempt`**, **`ParentPortalConfig`**, **`GroupMember` (`points = weeklyMinutes + quizAvgPercent*2 + streakDays*15`)**, **`GroupMessage`**, **`StudyGroup` (`rankedMembers`, `totalGroupMinutes`)**, **`SyllabusTopic`**, **`ExamTarget`**, **`TimetableBlock`**, **`BlockedAppRule`**, **`FocusPledge`**, and root **`WorkspaceData`**.

### 4.3 Analytics, Smart Alerts, Spaced Repetition &amp; Coach Engine

* **[`lib/services/analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart) — `AnalyticsEngine`**
  * `sortNewestFirst`, `compute(data, {todayIso})` (rolling 7-day totals, daily chart series, case-insensitive subject stats, weakest subject ranking, 5 `MasteryBadge` checks), `_computeStreak`, `computeAlerts` (`Revision Reminder`, `Weekly Target Gap`, `Upcoming Exam`, `Weakest Subject`), `computeRevisionQueue` (confidence `1–2 -> +1d`, `3 -> +3d`, `4 -> +5d`, `5 -> +7d`), and `computeLocalCoach`.

### 4.4 Curriculum Quiz Bank, Sample Seeder &amp; Local Storage

* **[`curriculum_quiz_bank.dart`](studysprint/lib/services/curriculum_quiz_bank.dart)**: `CurriculumQuizBank.generate(...)` creates Class & Board/Exam-tailored MCQs with detailed explanations when offline or without an API call.
* **[`sample_data.dart`](studysprint/lib/services/sample_data.dart)**: `SampleData.createRiyaSample({todayIso})` dynamically anchors sample sessions (`3.0h` studied vs `10h` goal, `Science` neglected 3 days), syllabus chapters, exams, timetable, and blocked app rules relative to today's date.
* **[`storage_service.dart`](studysprint/lib/services/storage_service.dart)**: `StorageService` persists workspace JSON (`studysprint_workspace_v1`), random workspace ID (`ss_<hex>`), and optional custom API base URL in `SharedPreferences`.

### 4.5 REST Sync Client ([`api_sync_service.dart`](studysprint/lib/services/api_sync_service.dart)) &amp; State Engine ([`study_state.dart`](studysprint/lib/state/study_state.dart))

* **`ApiSyncService.resolveBaseUrl(configuredUrl)`**: Uses explicit override if provided; on Web uses same-origin (`Uri.base.origin`) or `http://localhost:4000` on dev ports; on native Android/Desktop defaults directly to `https://studysprint.developermeetratwani.workers.dev` so the APK talks seamlessly to Cloudflare KV, Groq AI, and Razorpay Test Mode.
* **`StudyState`**: `init()`, `_commit()`, `addSession`, `updateSession`, `deleteSession`, `restoreSession`, `updateWeeklyGoal`, `setSoundscape`, `previewSoundscape`, `setSoundscapeVolume`, `setBlockYtHomepage`, `setOnlyStudyChannels`, `configureTimer`, `startTimer`, `pauseTimer`, `resetTimer`, `logCompletedSprint`, `updateProfile`, `setAvatarData`, `signUpAccount`, `loginAccount`, `logoutToGuest`, `askStudyCoach`, `generateTopicQuiz`, `recordQuizAttempt`, `activateParentPass`, `startFocusPledgeOrder`, `activateFocusPledge`, `generateShareLink`, `loadOrJoinGroup`, `createStudyGroup`, `syncMeToGroup`, `sendGroupMessage`, `buildCsvExport`.

### 4.6 Cross-Platform Audio, Avatar Cropper, Share &amp; Payment Bridge

Controlled via conditional export [`focus_guard.dart`](studysprint/lib/services/focus_guard.dart):
* **Web ([`focus_guard_web.dart`](studysprint/lib/services/focus_guard_web.dart))**:
  * `startAmbientSoundscape` & `setAmbientVolume` / `stopAmbientSoundscape`: Synthesizes low-passed pink/brown noise buffers (`Soft Rain`, `Forest Wind` with slow LFO breeze, `White Noise`), 40Hz binaural beat (`Deep Focus 40Hz`), and progressive `Lofi Chords` (`Fmaj7 -> G6 -> Em7 -> Am7`).
  * `pickAvatarImage`: Triggers `<input type="file" accept="image/*">`, center-crops & scales to `144×144` via HTML `<canvas>`, returning compressed `image/jpeg` base64.
  * `shareText({text, title, preferWhatsApp})`: Opens `https://wa.me/?text=...` for WhatsApp, calls `navigator.share` on supported devices, and falls back to clipboard.
  * `openRazorpayCheckout`: Dynamically ensures `checkout.js` is loaded, opens `window.Razorpay(options).open()`, and binds `handler`, `modal.ondismiss`, and `payment.failed` listeners cleanly.
  * `attachVisibilityListener`, `enterFullscreen` / `exitFullscreen`, `downloadTextFile`, `promptPwaInstall`, `downloadAndroidApk`.
* **Native ([`focus_guard_native.dart`](studysprint/lib/services/focus_guard_native.dart))**: Dispatches all methods (`openRazorpayCheckout`, `startAmbientSoundscape`, `stopAmbientSoundscape`, `setAmbientVolume`, `pickAvatarImage`, `shareText`, `syncNativeAppBlocker`, `has/openAndroidAccessibilityPermission`, `has/openAndroidOverlayPermission`, `has/openAndroidUsageAccess`, `openAndroidAppSettings`) across `MethodChannel('studysprint/app_blocker')`.

### 4.7 Android Kotlin Native Services

Located inside [`studysprint/android/app/src/main/kotlin/com/example/studysprint/`](studysprint/android/app/src/main/kotlin/com/example/studysprint/):
* **[`MainActivity.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/MainActivity.kt)**: `MethodChannel` dispatcher (`onActivityResult` for both `RazorpayCheckoutActivity` & image picker `encodeAvatarUri`, WhatsApp/system chooser intents, and permission checks).
* **[`FocusAccessibilityService.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/FocusAccessibilityService.kt)**: `AccessibilityService` listening to window/content changes to intercept blocked apps (Instagram, Snapchat, Games, etc.) as well as YouTube Shorts / Instagram Reels nodes and displaying a dark `#050505` + `#83D65C` `TYPE_ACCESSIBILITY_OVERLAY` lock screen.
* **[`FocusShieldService.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/FocusShieldService.kt)**: Backup `ForegroundService` polling `UsageStatsManager` (`1200ms`) with system alert overlay support.
* **[`FocusAudioEngine.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/FocusAudioEngine.kt)**: Background PCM 16-bit `AudioTrack` (`22050 Hz`) ambient synthesizer supporting live track switching & volume scaling.
* **[`RazorpayCheckoutActivity.kt`](studysprint/android/app/src/main/kotlin/com/example/studysprint/RazorpayCheckoutActivity.kt)**: Native `WebView` Checkout host loading `https://checkout.razorpay.com/v1/checkout.js` with `@JavascriptInterface StudySprintPay` callbacks (`onSuccess`, `onDismiss`, `onError`) and deep-link handling for `upi://`, `tez://`, `phonepe://`, and `paytmmp://` intents.

### 4.8 Chrome Extension Blocker (Manifest V3)

Located in [`studysprint/extension/`](studysprint/extension): [`manifest.json`](studysprint/extension/manifest.json), [`background.js`](studysprint/extension/background.js), CSP-compliant [`blocked.html`](studysprint/extension/blocked.html) + [`blocked.js`](studysprint/extension/blocked.js), [`popup.html`](studysprint/extension/popup.html) + [`popup.js`](studysprint/extension/popup.js), and bundled brand icons (`icon16.png`, `icon48.png`, `icon128.png`).

### 4.9 UI Screens, Adaptive Shell, CustomPainters &amp; Modal Sheets

* **[`brand_logo.dart`](studysprint/lib/widgets/brand_logo.dart)**: `StudySprintLogo`, `UserAvatar`, `AvatarPickerRow`, `FocusBackdrop`, and `kAvatarPresets`.
* **[`home_shell.dart`](studysprint/lib/screens/home_shell.dart)**: Adaptive `NavigationRail` (desktop `>= 880px`) and 5-tab `NavigationBar` + clean top-bar action icons (with `+` log action on mobile to prevent FAB overlap).
* **[`auth_screen.dart`](studysprint/lib/screens/auth_screen.dart)**, **[`overview_tab.dart`](studysprint/lib/screens/overview_tab.dart)**, **[`focus_tab.dart`](studysprint/lib/screens/focus_tab.dart)**, **[`history_tab.dart`](studysprint/lib/screens/history_tab.dart)**, **[`plan_tab.dart`](studysprint/lib/screens/plan_tab.dart)**, **[`groups_tab.dart`](studysprint/lib/screens/groups_tab.dart)**, **[`coach_tab.dart`](studysprint/lib/screens/coach_tab.dart)**, **[`parent_tab.dart`](studysprint/lib/screens/parent_tab.dart)**.
* **[`charts.dart`](studysprint/lib/widgets/charts.dart)**, **[`profile_setup_sheet.dart`](studysprint/lib/widgets/profile_setup_sheet.dart)**, **[`session_editor_sheet.dart`](studysprint/lib/widgets/session_editor_sheet.dart)**, **[`topic_quiz_dialog.dart`](studysprint/lib/widgets/topic_quiz_dialog.dart)**.

### 4.10 Cloudflare Workers Edge Runtime ([`studysprint/cloudflare/`](studysprint/cloudflare))

* Configured in [`cloudflare.config.ts`](studysprint/cloudflare/cloudflare.config.ts) (`cf` CLI) and [`vite.config.ts`](studysprint/cloudflare/vite.config.ts) serving `build/web` static assets (including `/downloads/studysprint.apk`), Workers KV (`STUDY_KV`), and [`src/index.ts`](studysprint/cloudflare/src/index.ts) REST + SSR endpoints (`/auth`, `/login`, `/signup`, `/download`, `/share/:id`).

### 4.11 Express 5 + MongoDB / Atomic JSON Server ([`studysprint/server/`](studysprint/server))

* [`index.mjs`](studysprint/server/index.mjs), [`storage.mjs`](studysprint/server/storage.mjs) (`WorkspaceStore` supporting MongoDB collections or crash-safe `.tmp` + `fs.rename` JSON queue), and [`app.mjs`](studysprint/server/app.mjs) (`scryptSync` + `timingSafeEqual`, HMAC-SHA256 Razorpay verification, SSR `/auth`, `/download`, `/share/:id`).

---

## RESTful API &amp; KV Key Schema Reference

| Method | Endpoint | Scope | Purpose |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/health` | Public | Health + capability flags (`ok`, `database`, `groqConfigured`, `razorpayTestConfigured`) |
| `POST` | `/api/auth/signup` | Public / `X-Workspace-Id` | Creates user with salted PBKDF2 (`Worker`) / scrypt (`Express`) hash + Class/Board |
| `POST` | `/api/auth/login` | Public | Verifies password with constant-time equality and returns linked `workspaceId` |
| `GET` | `/auth`, `/login`, `/signup`, `/download` | Public | Dark-themed accessible SSR portals & APK download landing page |
| `GET` / `PUT` | `/api/workspace` | `X-Workspace-Id` | Reads or validates & stores full `WorkspaceData` JSON |
| `POST` | `/api/sessions` | `X-Workspace-Id` | Strict calendar & bounds check (`400` on invalid) + prepends session |
| `GET` / `POST` | `/api/focus-status` | `X-Workspace-Id` | Syncs active Focus Shield domains & Shorts toggle for extension/clients |
| `POST` | `/api/coach/ask` | `X-Workspace-Id` | Groq LLaMA-3.3-70B coach prompt with deterministic fallback |
| `POST` | `/api/quiz/generate` | `X-Workspace-Id` | Generates 3–6 Class/Board-calibrated MCQs in JSON mode |
| `GET` / `POST` | `/api/groups`, `/api/groups/:code`, `/:code/join`, `/:code/message` | `X-Workspace-Id` | Group creation, leaderboard sync, and squad chat messages |
| `POST` | `/api/pledge/create-order` &amp; `/api/pledge/verify` | `X-Workspace-Id` | Creates Razorpay Test orders (`₹10–₹5,000`) & verifies HMAC-SHA256 signatures |
| `POST` / `GET` | `/api/share`, `/share/:shareId` | `X-Workspace-Id` (create) | Generates anonymous read-only progress snapshot pages |

**Workers KV Key Schema (`STUDY_KV`)**: `ws:<workspaceId>`, `user:<lowercaseEmail>`, `focus:<workspaceId>`, `share:<shareId>`, `group:<CODE>`.

---

## Security, Privacy, Accessibility &amp; Reliability

* **Zero Committed Secrets**: API keys (`GROQ_API_KEY`, `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `MONGODB_URI`) stay in gitignored `.env` files or Cloudflare runtime secrets, never committed to source control.
* **Cryptographic Auth &amp; Payment Integrity**: PBKDF2-SHA256 (`100k` rounds) on Edge Workers, `scryptSync` on Express, and constant-time HMAC-SHA256 verification on Razorpay payment signatures.
* **WCAG 2.1 AA Verified**: `#050505` / `#171817` surfaces with `#83D65C` lime (`>9.6:1`) & `#FCFFFA` crisp ink (`>14:1`), `#0D0D0D` button ink on `#83D65C` pills (`10.8:1`), `>= 48dp` verified touch targets, semantic labels, Show/Hide password toggle, and zero overflow at `2.0x` text scale on `375×812`.

---

## Technical Stack &amp; Competency Summary

| Layer | Technologies &amp; Patterns |
| :--- | :--- |
| **Client UI** | Flutter (`3.29+`), Dart (`^3.7.2`), Material 3, `CustomPainter`, `ChangeNotifier`, responsive `NavigationRail` / `NavigationBar`, PWA (`manifest.json`), WCAG 2.1 AA |
| **Android Native** | Kotlin, `MethodChannel`, `AccessibilityService` (`TYPE_ACCESSIBILITY_OVERLAY`), `ForegroundService`, `UsageStatsManager`, `AudioTrack` PCM streaming, Android `WebView` + `@JavascriptInterface`, `BitmapFactory` JPEG compression |
| **Edge &amp; Backend** | Cloudflare Workers, `cf` CLI, Workers KV, `@cloudflare/vite-plugin`, Node.js, Express 5, MongoDB / Atomic JSON Queue |
| **AI &amp; Payments** | Groq `llama-3.3-70b-versatile`, Razorpay Orders API & Checkout (`checkout.js`), HMAC-SHA256 verification, PBKDF2 / scrypt auth |

---

## Repository Layout &amp; Setup Guide

```text
.
├── .gitignore
├── LICENSE
├── README.md
└── studysprint/
    ├── android/app/src/main/kotlin/com/example/studysprint/
    │   ├── MainActivity.kt                  # MethodChannel bridge (Shield, Razorpay, Audio, Avatar, WhatsApp Share)
    │   ├── FocusAccessibilityService.kt     # Instant app + Shorts/Reels overlay blocker
    │   ├── FocusShieldService.kt            # Foreground UsageStatsManager backup shield
    │   ├── FocusAudioEngine.kt              # Native Android AudioTrack ambient soundscape synthesizer
    │   └── RazorpayCheckoutActivity.kt      # In-app Razorpay Checkout WebView + UPI intent router
    ├── cloudflare/                          # Cloudflare Workers + KV + Static Assets + Vitest tests
    ├── extension/                           # Chrome Extension (Manifest V3)
    ├── lib/                                 # Flutter Web & Android client (core, models, screens, services, state, widgets)
    ├── server/                              # Express 5 + MongoDB / Atomic JSON server + node:test suite
    ├── test/widget_test.dart                # Automated unit, widget, responsive & WCAG accessibility tests
    └── web/                                 # PWA shell, icons & packaged Android APK (/downloads/studysprint.apk)
```

### Quick Start Commands
1. **Flutter Analysis, Tests &amp; Builds**:
   ```bash
   cd studysprint
   flutter pub get
   flutter analyze
   flutter test
   flutter build apk --release
   flutter build web --release
   ```
2. **Deploy Edge Worker + Web + APK (`cf` CLI)**:
   ```bash
   cd studysprint/cloudflare
   npm install
   npm run typecheck && npm test
   npm run deploy
   ```
3. **Run Local Express Server**:
   ```bash
   cd studysprint/server
   npm install && npm test
   npm start
   ```

---

## Automated Verification &amp; Live Deployment Evidence

| Verification Suite | Scope &amp; Command | Result |
| :--- | :--- | :--- |
| **Flutter Static Analysis** | `cd studysprint && flutter analyze` | **0 issues** |
| **Flutter Unit, Widget &amp; WCAG AA Suite** | `cd studysprint && flutter test --no-pub` | **9/9 passed** (dates, F1–F6 alerts, SRS, quiz, leaderboard, `375×812` mobile tabs, `2.0x` text scale WCAG tap-target/labeled-target/contrast) |
| **Android Release APK Build** | `cd studysprint && flutter build apk --release` | Built `app-release.apk` (`22.9 MB`, `v1.0.4+5`) |
| **Cloudflare Worker Typecheck &amp; `workerd` Tests** | `cd studysprint/cloudflare && npm run typecheck && npm test` | **0 TS errors**, **1/1 passed** |
| **Express REST Integration Tests** | `cd studysprint/server && npm test` | **2/2 passed** |
| **Live Production Deployment** | `https://studysprint.developermeetratwani.workers.dev` (`Version 4e837193`) | Serving Flutter Web `v1.0.4+5`, APK download (`/download`), SSR auth (`/auth`), Groq AI, KV sync & Razorpay Test orders (`HTTP 201`) |
