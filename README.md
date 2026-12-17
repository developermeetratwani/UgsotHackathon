<div align="center">
  <img src="docs/branding/studysprint-hero-banner.jpg" alt="StudySprint Dark Forest & Electric Lime Hero Banner" width="100%" style="border-radius: 20px;" />
  <br /><br />
  <img src="docs/branding/studysprint-wordmark.svg" alt="StudySprint Wordmark — AI Study OS, Android APK Blocker & Chrome MV3 Shield" width="560" />
  <br /><br />
  <p>
    <strong>Full-Stack, Offline-First Academic Execution &amp; Distraction-Blocking Operating System</strong><br />
    Flutter (Web PWA &amp; Android) &bull; Native Android Kotlin (<code>AccessibilityService</code> + <code>UsageStatsManager</code> + <code>AudioTrack</code> + <code>WebView</code>) &bull; Chrome Extension (Manifest V3) &bull; Cloudflare Workers + Edge KV &bull; Node.js / Express 5 + MongoDB &bull; Groq LLaMA-3.3-70B &bull; Razorpay HMAC Checkout
  </p>
  <p>
    <a href="https://studysprint.developermeetratwani.workers.dev">Live Web App</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/download">Download Android APK (v1.0.6+7)</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/auth">SSR Auth Portal (/auth)</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/api/health">Edge API Health (/api/health)</a>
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

## Brand Identity &amp; Multi-Surface Visual Kit

StudySprint ships a unified dark-forest &amp; electric-lime (`#050505` canvas / `#171817` surface / `#83D65C` lime / `#FCFFFA` high-contrast ink) visual language across Web PWA, Android APK, and Desktop Browser Extension:

<div align="center">
  <table>
    <tr>
      <td align="center" width="25%">
        <img src="studysprint/assets/images/logo.jpg" width="96" height="96" alt="StudySprint Primary App Icon" style="border-radius: 20px;" /><br />
        <strong>Primary App Icon</strong><br />
        <sub>Flutter PWA &amp; Android Launcher</sub><br />
        <code>assets/images/logo.jpg</code>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/focus-shield-emblem.jpg" width="96" height="96" alt="StudySprint Focus Shield Emblem" style="border-radius: 20px;" /><br />
        <strong>Focus Shield Emblem</strong><br />
        <sub>Android Accessibility + APK</sub><br />
        <code>docs/branding/focus-shield-emblem.jpg</code>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/ai-coach-emblem.jpg" width="96" height="96" alt="StudySprint AI Coach & Soundscape Emblem" style="border-radius: 20px;" /><br />
        <strong>AI Coach &amp; Audio</strong><br />
        <sub>Groq Tutor + PCM Soundscapes</sub><br />
        <code>docs/branding/ai-coach-emblem.jpg</code>
      </td>
      <td align="center" width="25%">
        <img src="docs/branding/chrome-extension-badge.svg" width="96" height="96" alt="Chrome MV3 Extension Emblem" /><br />
        <strong>Chrome MV3 Shield</strong><br />
        <sub>Desktop Web-Presence Blocker</sub><br />
        <code>docs/branding/chrome-extension-badge.svg</code>
      </td>
    </tr>
  </table>
</div>

---

## Table of Contents

1. [Executive Overview &amp; Architectural Philosophy](#executive-overview--architectural-philosophy)
2. [Native Android APK &amp; Chrome MV3 Extension Distraction-Blocking Suite](#native-android-apk--chrome-mv3-extension-distraction-blocking-suite)
3. [Complete MVP &amp; Extended Features Inventory (`F1–F6` + 15 Full-Stack Extensions)](#complete-mvp--extended-features-inventory)
4. [System Architecture, Sequence, ER &amp; Decision Diagrams](#system-architecture-sequence-er--decision-diagrams)
5. [Deep Module &amp; Function-by-Function Engineering Reference](#deep-module--function-by-function-engineering-reference)
   - [5.1 Theme Tokens, DST-Immune Calendar Math &amp; Strict Validators](#51-theme-tokens-dst-immune-calendar-math--strict-validators)
   - [5.2 Immutable Domain Models (`study_models.dart`)](#52-immutable-domain-models-study_modelsdart)
   - [5.3 Analytics, Alerts, Spaced Repetition &amp; Local Coach (`analytics_engine.dart`)](#53-analytics-alerts-spaced-repetition--local-coach-analytics_enginedart)
   - [5.4 Curriculum Quiz Bank, Dynamic Sample Seeder &amp; Storage](#54-curriculum-quiz-bank-dynamic-sample-seeder--storage)
   - [5.5 State Machine (`StudyState`) &amp; Dual-Backend Sync (`ApiSyncService`)](#55-state-machine-studystate--dual-backend-sync-apisyncservice)
   - [5.6 Cross-Platform Facade: Web Audio, Canvas Avatar Cropper, Share &amp; Payments](#56-cross-platform-facade-web-audio-canvas-avatar-cropper-share--payments)
   - [5.7 Native Android Kotlin Subsystem (`MainActivity`, `Accessibility`, `Shield`, `Audio`, `Razorpay`)](#57-native-android-kotlin-subsystem)
   - [5.8 Chrome Extension (Manifest V3) Web-Presence Blocker](#58-chrome-extension-manifest-v3-web-presence-blocker)
   - [5.9 UI Screens, Responsive Navigation Shell &amp; CustomPainter Visualizations](#59-ui-screens-responsive-navigation-shell--custompainter-visualizations)
   - [5.10 Cloudflare Workers Edge Runtime &amp; Express 5 + MongoDB Backend](#510-cloudflare-workers-edge-runtime--express-5--mongodb-backend)
6. [REST API Contract &amp; Workers KV / MongoDB Schema](#rest-api-contract--workers-kv--mongodb-schema)
7. [Security, Cryptography &amp; WCAG 2.1 AA Accessibility Engineering](#security-cryptography--wcag-21-aa-accessibility-engineering)
8. [ATS Technical Skills &amp; Engineering Competency Matrix](#ats-technical-skills--engineering-competency-matrix)
9. [Clean Repository Structure, Configuration &amp; Setup Guide](#clean-repository-structure--configuration--setup-guide)
10. [Verified Automated Quality Gates &amp; Production Evidence](#verified-automated-quality-gates--production-evidence)

---

## Executive Overview &amp; Architectural Philosophy

**StudySprint** is a production-grade, offline-first academic execution platform and multi-surface distraction blocker designed for secondary, board, and competitive exam students (`Class 6–12`, `CBSE`, `ICSE`, `JEE`, `NEET`, `CUET`, `Olympiad / NTSE`).

Rather than relying on fragile third-party state libraries or static browser CRUD pages, StudySprint applies three senior architectural principles:

1. **Offline-First Deterministic Domain Core**: All study validation, rolling 7-day window metrics (`[today - 6d, today]`), UTC calendar deltas (`StudyDateUtils.daysBetween`), spaced-repetition queues, 3-day subject neglect alerts, weekly shortfall calculations, offline curriculum quizzes (`CurriculumQuizBank`), and procedural ambient focus soundscapes execute identically without requiring network connectivity or paid API keys.
2. **Dual Parity Backends (`Workers KV` &amp; `Express 5 + MongoDB`)**: Every REST endpoint—authentication, workspace snapshot sync, focus shield status, Groq LLaMA-3.3-70B coaching, curriculum quiz generation, study group leaderboards, Razorpay HMAC-SHA256 orders, and SSR share links—runs identically on **Cloudflare Workers + KV** (zero-cold-start edge deployment) and **Node.js Express 5 + MongoDB** (with crash-safe atomic `.tmp` + `rename` JSON fallback).
3. **Real OS-Level &amp; Browser-Level Enforcement**: Ships both an installable **Android Release APK (`v1.0.6+7`)** with native Kotlin `AccessibilityService` + `UsageStatsManager` enforcement and a **Chrome Extension (Manifest V3)** for desktop web domain/Shorts/Reels blocking.

---

## Native Android APK &amp; Chrome MV3 Extension Distraction-Blocking Suite

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>1. Native Android APK (<code>studysprint.apk</code> &bull; <code>v1.0.6+7</code>)</h3>
      <p>Packaged as a <code>23.0 MB</code> (<code>24,125,769 bytes</code>) signed release binary served at <a href="https://studysprint.developermeetratwani.workers.dev/download"><code>/download</code></a> and <code>/downloads/studysprint.apk</code>.</p>
      <ul>
        <li><strong>Instant Package &amp; Short-Video Shield (<code>FocusAccessibilityService.kt</code>)</strong>: Hooks Android window events with <code>TYPE_ACCESSIBILITY_OVERLAY</code> to lock distracting apps (Instagram, Snapchat, Reddit, X/Twitter, games, or custom package IDs) immediately on launch—no <code>SYSTEM_ALERT_WINDOW</code> background-launch delay.</li>
        <li><strong>Granular YouTube Shorts &amp; Instagram Reels Interception</strong>: Traverses <code>AccessibilityNodeInfo</code> view IDs (<code>reel_recycler</code>, <code>reel_watch_fragment_root</code>, <code>shorts_player_view</code>, <code>clips_viewer_view_pager</code>, <code>clips_tab</code>) to block addictive short-form feeds while keeping long-form lectures accessible.</li>
        <li><strong>Foreground UsageEvents Backup (<code>FocusShieldService.kt</code>)</strong>: Polls <code>UsageStatsManager</code>, expands friendly names via <code>APP_SYNONYMS</code>, and persists shared rule sets in <code>SharedPreferences</code> (<code>studysprint_shield_prefs</code>).</li>
        <li><strong>Native PCM Audio &amp; In-App Checkout</strong>: <code>FocusAudioEngine</code> synthesizes offline soundscapes via Android <code>AudioTrack</code>; <code>RazorpayCheckoutActivity</code> hosts Razorpay Checkout inside an Android <code>WebView</code> with <code>@JavascriptInterface</code> callbacks and UPI deep-link routing.</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>2. Chrome Extension (Manifest V3 Web Blocker)</h3>
      <p>Located in <a href="studysprint/extension"><code>studysprint/extension/</code></a>—engineers real browser-level web distraction blocking synchronized with your active StudySprint Focus session.</p>
      <ul>
        <li><strong>Manifest V3 Service Worker (<code>background.js</code>)</strong>: Requests minimal permissions (<code>tabs</code>, <code>storage</code>, <code>alarms</code>) and polls <code>/api/focus-status</code> using your <code>X-Workspace-Id</code> against either <code>http://localhost:4000/*</code> or <code>https://studysprint.developermeetratwani.workers.dev/*</code>.</li>
        <li><strong>Domain &amp; Short-Feed Interception (<code>isDistractingUrl</code>)</strong>: Parses normalized domain rules (defaulting to <code>instagram.com</code>, <code>snapchat.com</code>, <code>reddit.com</code>, <code>x.com</code>, <code>twitter.com</code>) plus <code>youtube.com/shorts</code> and <code>instagram.com/reels</code> whenever <code>status.active</code> is enabled.</li>
        <li><strong>Accessible Redirect Screen (<code>blocked.html</code> + <code>blocked.js</code>)</strong>: Redirects distracting tabs cleanly to an extension-hosted dark-mode shield page displaying your active sprint subject and a return button back to StudySprint.</li>
        <li><strong>CSP-Strict Popup Configurator (<code>popup.html</code> + <code>popup.js</code>)</strong>: Validates URLs inline using Constraint Validation + <code>aria-invalid</code> live announcements without inline scripts.</li>
      </ul>
    </td>
  </tr>
</table>

```bash
# Side-Load Chrome MV3 Extension in 30 Seconds:
# 1. Open chrome://extensions -> toggle "Developer mode" ON
# 2. Click "Load unpacked" -> choose c:\ugsothackathon\studysprint\extension
# 3. Click the StudySprint Shield icon -> paste your Workspace ID & API URL
```

---

## Complete MVP &amp; Extended Features Inventory

Every single MVP feature below is **fully implemented, wired end-to-end across UI, State, Native/Extension Bridges, and Dual Backends**, and backed by automated verification.

### 1. Core Academic Planner &amp; Analytics MVPs (`F1–F6`)
| MVP ID | Feature Name | Problem Solved &amp; Exact Implemented Capability |
| :--- | :--- | :--- |
| **`MVP-F1`** | **Study Session Logging + Strict Calendar &amp; Bounds Validation** | `SessionEditorSheet` (`lib/widgets/session_editor_sheet.dart`) logs `Date` (`YYYY-MM-DD`), `Subject` (quick chips + custom entry), `Topic`, `Minutes` (`1–1440`), `Confidence` (`1–5`), and `Concept Tag` (`None`, `Needs Practice`, `Formula Weak`, `Solved Mock`). Enforces `StudyValidators` client-side and server-side (`HTTP 400`) to reject blank/whitespace subjects, `&lt;= 0` or `&gt; 1440` minutes, impossible dates (`2026-02-30`, non-leap `2026-02-29`, `2026-04-31`), and future dates. |
| **`MVP-F2`** | **Editable Weekly Study Goal &amp; Radial Completion Ring** | Interactive Weekly Goal modal (`0.1–168h` validation + `6h / 10h / 14h / 20h` presets) dynamically updating `GoalRadialRing` completion percentage, target delta, and pace tips. |
| **`MVP-F3`** | **Rolling 7-Day Window Analytics &amp; Custom 2D Charts** | DST-immune UTC calendar day math (`StudyDateUtils.isWithinLast7Days` covering `[today - 6d, today]`) powering `DailyStudyChart` (7-day stacked consistency view) and `SubjectHoursChart` (toggleable `7 Days` vs. `All Time` horizontal breakdown). |
| **`MVP-F4`** | **Automated Weakest Subject Detection** | Deterministic ranking (`AnalyticsEngine.compute`) sorting subjects by lowest average confidence, latest confidence tie-breaker, and total minutes—immediately highlighting priority corrective study on Overview &amp; Coach. |
| **`MVP-F5`** | **3-Day Subject Neglect &amp; Weekly Shortfall Smart Alerts** | Real-time `SmartAlert` engine flagging subjects neglected for `&gt;= 3` days (`warning`, escalating to `critical` at `&gt;= 5` days), weekly goal gap alerts, and upcoming exam proximity alerts—clearing automatically when a new qualifying session is logged. |
| **`MVP-F6`** | **Full History Timeline, Multi-Filter Search, Edit, Undo Delete &amp; CSV Export** | Newest-first timeline (`HistoryTab`) with instant text search, `All / 7D / 30D` range presets, Subject &amp; Concept-Tag chips, modal editing, accidental-delete `Undo` snackbar restoration, and RFC-safe CSV export (`studysprint_sessions.csv`). |

### 2. Multi-Platform Distraction-Blocking MVPs (APK + Chrome MV3 + Browser)
* **`MVP-BLK-1` Native Android APK OS-Level Blocker (`v1.0.6+7`, `/download`)**: `FocusAccessibilityService.kt` uses `TYPE_ACCESSIBILITY_OVERLAY` for zero-delay blocking of Instagram, Snapchat, Reddit, X/Twitter, games, and user-added package IDs—rendering a non-bypassable lock screen with `Return to StudySprint` and `Exit App to Home`.
* **`MVP-BLK-2` Granular YouTube Shorts &amp; Instagram Reels Node Blocker**: Inspects active Android `AccessibilityNodeInfo` view IDs (`reel_recycler`, `reel_watch_fragment_root`, `shorts_player_view`, `clips_viewer_view_pager`, `clips_tab`) to block addictive vertical short feeds while preserving access to educational long-form study videos.
* **`MVP-BLK-3` Always-On Shield, Foreground UsageEvents Backup &amp; Restricted-Settings Wizard**: `FocusShieldService.kt` (`ForegroundService` + `UsageStatsManager`), `APP_SYNONYMS` normalizer, toggleable **Always-On App Blocker** (enforced even when the Pomodoro timer is paused), per-app usage budget bars (`UsageMeterBar`), reclaimed-time tracker (`minutesReclaimed`), and a 3-step Android permission &amp; sideload Restricted Settings helper in `FocusTab`.
* **`MVP-BLK-4` Chrome Extension (Manifest V3 Web-Presence Blocker)**: Located in `studysprint/extension/` (`manifest.json`, `background.js`, `popup.html`, `blocked.html`), polling `/api/focus-status` via `X-Workspace-Id` to intercept distracting domains (`instagram.com`, `snapchat.com`, `reddit.com`, `x.com`, `twitter.com`) plus `youtube.com/shorts` and `instagram.com/reels` across desktop Chrome browsers.
* **`MVP-BLK-5` Web Browser Focus Guard &amp; YouTube Study Mode Toggles**: `Page Visibility` (`visibilitychange`) tab-switch distraction counter calculating **Focus Integrity %** (`100 - 8 * distractions`), fullscreen sprint lock, plus YouTube Homepage Feed Blocker &amp; Only Study Channels toggles.

### 3. Deep-Work, Spaced Repetition &amp; Soundscape MVPs
* **`MVP-STD-1` Pomodoro Timer + 1-Tap Sprint Logger**: Configurable `15m / 25m / 45m / 50m` presets with animated `PomodoroRingPainter`, confidence selector (`1–5`), and instant **Log Sprint** saving completed timer blocks directly to history.
* **`MVP-STD-2` Mind Dump Distraction Scratchpad (`Park Distractions`)**: Mid-sprint thought capture box inside `FocusTab` allowing students to park intrusive distractions without breaking focus.
* **`MVP-STD-3` Offline Procedural Ambient Focus Soundscapes**: Zero-external-audio synthesizer with live volume control (`No Music`, `Lofi Chords`, `Soft Rain`, `Forest Wind`, `Deep Focus 40Hz`, `White Noise`) powered by Web `AudioContext` + `AudioBuffer` on browsers and native Kotlin `AudioTrack` (`FocusAudioEngine`, `22.05 kHz` PCM) on Android APK.
* **`MVP-STD-4` Subject → Chapter Syllabus Tree**: Interactive chapter checklist (`SyllabusTopic`) with completion toggles and per-chapter confidence (`1–5`) across Maths, Science, English, and Computer Science (`PlanTab`).
* **`MVP-STD-5` Dynamic Spaced Repetition Revision Queue**: Auto-computes next review date from confidence (`1–2` = `+1d` urgent, `3` = `+3d`, `4` = `+5d`, `5` = `+7d`) and prioritizes overdue topics (`RevisionItem`).
* **`MVP-STD-6` Exam Countdowns &amp; Daily Target Pace**: Tracks upcoming `ExamTarget` dates, days left, and recommended daily study minutes per subject.
* **`MVP-STD-7` Weekly Timetable (Planned vs. Actual Hours)**: Assigns `Mon–Sun` target study blocks (`TimetableBlock`) and visualizes planned hours against logged sessions.
* **`MVP-STD-8` Confidence Progression Line Chart, Streaks &amp; Mastery Badges**: `ConfidenceTrendChart` (`CustomPainter` trajectory plot `2 -> 3 -> 4 -> 5`), consecutive study streak counter, and 5 unlockable Mastery Badges (`First Sprint`, `3-Day Consistency`, `Weekly Target Hit`, `Deep Focus Guard`, `Comeback Kid`).

### 4. Curriculum AI Coach &amp; Post-Study Assessment MVPs
* **`MVP-AI-1` Rule-Based Offline Study Coach + Groq LLaMA-3.3-70B Coach**: `AnalyticsEngine.computeLocalCoach` instantly computes the highest-ROI next study block without any API key, while `POST /api/coach/ask` upgrades guidance with **Groq `llama-3.3-70b-versatile`** grounded in the student's live 7-day stats.
* **`MVP-AI-2` Post-Study Curriculum Topic Quiz Engine**: `TopicQuizDialog` generates 3–6 Class (`Class 6–12`, `Dropper / College`) &amp; Board/Exam (`CBSE`, `ICSE`, `State Board`, `JEE`, `NEET`, `CUET`, `Olympiad / NTSE`) MCQs via Groq JSON mode (`POST /api/quiz/generate`) with offline `CurriculumQuizBank` fallback, scoring explanations and automatically updating subject/chapter mastery.

### 5. Identity, Study Groups, Parent Portal &amp; FinTech MVPs
* **`MVP-SOC-1` Authentication Portal, Guest Demo &amp; Academic Track Onboarding**: Dark-mode `AuthScreen` and SSR `/auth`, `/login`, `/signup` portals with salted cryptographic password hashing (`PBKDF2-SHA256` / `scryptSync`), Class &amp; Board/Exam onboarding, and 1-click **Student / Parent Demo** entry (`SampleData.createRiyaSample()`).
* **`MVP-SOC-2` Profile Photo Upload &amp; Accessible Preset Avatars**: Client-side `144x144` square JPEG cropper/compressor (Web HTML `<canvas>` &amp; Android `BitmapFactory`) alongside 5 high-contrast `kAvatarPresets` (`UserAvatar` + `AvatarPickerRow`) displayed across Profile, Overview, and Leaderboard.
* **`MVP-SOC-3` Study Groups, Live Chat Check-Ins &amp; Ranked Leaderboard**: Create or join groups by code or `?group=CODE` URL (`GroupsTab`), post live session check-ins, and compete on a ranked study-hours Leaderboard.
* **`MVP-SOC-4` Direct WhatsApp &amp; Native System Share Engine**: One-tap **WhatsApp** (`https://wa.me/?text=...` / Android `com.whatsapp` intent) and **OS Share Sheet** (`navigator.share` / `Intent.createChooser`) for Study Group invites, Read-Only Mentor Snapshots (`/share/:shareId`), and Parent Weekly Reports.
* **`MVP-PAR-1` Parent Progress Portal &amp; Reward Goal Tracker**: Dedicated `ParentTab` giving parents instant visibility into weekly completion %, weakest subject, Focus Integrity %, quiz average %, and custom student reward goals.
* **`MVP-PAY-1` Focus Coins &amp; Dual-Mode Razorpay Test Mode Checkout**: Gamified **Focus Pledge** (`+50 Focus Coins` on pledge + `+100 Coins` completion claim) and **Parent &amp; AI Tutor Pass** powered by server-signed `/api/pledge/create-order` + HMAC-SHA256 verified `/api/pledge/verify` opening Razorpay Checkout on web (`checkout.js`) and natively on Android (`RazorpayCheckoutActivity` `WebView` + UPI intent router).

### 6. Full-Stack Cloud, Edge &amp; PWA Infrastructure MVPs
* **`MVP-INF-1` Dual Parity Backends (Cloudflare Workers KV + Express 5 / MongoDB)**: Identical REST API surface running globally at the edge via `cf CLI` + `STUDY_KV` AND locally/self-hosted via Express 5 + MongoDB with crash-safe `.tmp` + `fs.rename` atomic JSON fallback.
* **`MVP-INF-2` Offline-First PWA + Direct APK Distribution**: Installable Web App (`manifest.json` + `beforeinstallprompt` installer in `CoachTab`) plus SSR APK delivery page at `/download` (`application/vnd.android.package-archive`).

---

## System Architecture, Sequence, ER &amp; Decision Diagrams

### 1. Multi-Surface Platform Architecture

```mermaid
flowchart TD
    subgraph Client["Cross-Platform Flutter Client (Web PWA & Android)"]
        Entry["StudySprintApp -> AuthScreen / HomeShell (NavigationRail & NavigationBar)"]
        Screens["Overview | Focus | History | Plan | Groups | Coach | Parent"]
        State["StudyState (ChangeNotifier) + AnalyticsEngine + StudyValidators"]
        Storage["StorageService (SharedPreferences / localStorage)"]
        Bridge["FocusGuardPlatform (Conditional: focus_guard_web vs focus_guard_native)"]
    end

    subgraph AndroidNative["Android Kotlin Runtime (studysprint.apk v1.0.6+7)"]
        Channel["MainActivity (MethodChannel: studysprint/app_blocker)"]
        AccSvc["FocusAccessibilityService (TYPE_ACCESSIBILITY_OVERLAY + Shorts/Reels Blocker)"]
        FgSvc["FocusShieldService (Foreground UsageStatsManager Fallback)"]
        AudioEng["FocusAudioEngine (AudioTrack 22.05kHz PCM Soundscapes)"]
        PayAct["RazorpayCheckoutActivity (In-App WebView + UPI Handler)"]
    end

    subgraph ChromeMV3["Chrome Extension (Manifest V3)"]
        ExtBG["background.js Service Worker (Tabs + Storage + Alarms)"]
        ExtUI["popup.html / blocked.html (CSP-Safe Dark Shield UI)"]
    end

    subgraph EdgeCloud["Cloudflare Workers Deployment (cf CLI + Vite Plugin)"]
        Assets["Workers Static Assets (Flutter Web + /downloads/studysprint.apk)"]
        Worker["Edge REST & SSR Worker (cloudflare/src/index.ts)"]
        KV["Cloudflare Workers KV (STUDY_KV Namespace)"]
    end

    subgraph NodeOrigin["Self-Hosted Backend (Node.js + Express 5)"]
        Express["Express 5 REST + SSR Server (server/app.mjs)"]
        Adapter["WorkspaceStore (MongoDB Driver / Atomic JSON Queue)"]
    end

    Entry --> Screens --> State
    State --> Storage
    State <--> Bridge
    Bridge <--> Channel
    Channel --> AccSvc & FgSvc & AudioEng & PayAct
    State -. "REST Sync (X-Workspace-Id)" .-> Worker
    State -. "REST Sync (X-Workspace-Id)" .-> Express
    ExtBG -. "Poll /api/focus-status" .-> Worker
    ExtBG -. "Poll /api/focus-status" .-> Express
    ExtBG --> ExtUI
    Worker --> KV
    Worker --> Assets
    Express --> Adapter
```

### 2. Focus Shield, Soundscapes, AI Quiz &amp; WhatsApp Share Sequence

```mermaid
sequenceDiagram
    actor Student
    participant UI as Flutter Focus/Plan/Groups UI
    participant Bridge as FocusGuardPlatform / MethodChannel
    participant Android as Android AccessibilityService & AudioTrack
    participant API as Cloudflare Worker / Express + Groq API
    participant Ext as Chrome MV3 Extension

    Student->>UI: Start 25m Sprint + Focus Lock + Lofi Chords
    UI->>Bridge: startAmbientSoundscape("Lofi Chords") + setFocusShield(packages, blockShorts=true)
    Bridge->>Android: AudioTrack PCM stream + AccessibilityService overlay rules armed
    UI->>API: POST /api/focus-status (X-Workspace-Id)
    Ext->>API: GET /api/focus-status (chrome.tabs.onUpdated)
    Ext-->>Student: Redirect instagram.com & youtube.com/shorts -> blocked.html
    Student->>UI: Complete Sprint -> Launch Topic Quiz
    UI->>API: POST /api/quiz/generate (Groq LLaMA-3.3-70B / CurriculumQuizBank fallback)
    API-->>UI: 3-6 Class/Board MCQs + explanations
    Student->>UI: Share Squad Invite to Friends
    UI->>Bridge: shareText(preferWhatsApp=true)
    Bridge-->>Student: Opens wa.me / com.whatsapp / Intent.createChooser
```

### 3. Core Domain Entity-Relationship Diagram

```mermaid
erDiagram
    WORKSPACE_DATA ||--|| STUDENT_PROFILE : owns
    WORKSPACE_DATA ||--|{ STUDY_SESSION : records
    WORKSPACE_DATA ||--|{ SYLLABUS_TOPIC : tracks
    WORKSPACE_DATA ||--|{ EXAM_TARGET : counts_down
    WORKSPACE_DATA ||--|{ TIMETABLE_BLOCK : schedules
    WORKSPACE_DATA ||--|{ QUIZ_ATTEMPT : scores
    WORKSPACE_DATA ||--|| PARENT_PORTAL_STATE : configures
    STUDY_GROUP ||--|{ GROUP_MEMBER : ranks
    STUDY_GROUP ||--|{ GROUP_MESSAGE : logs

    STUDENT_PROFILE {
        string name
        string studentClass
        string boardOrExam
        string role
        string email
        string avatarData
        bool isLoggedIn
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
    }
    PARENT_PORTAL_STATE {
        bool passActive
        int passAmountInr
        string rewardGoal
        string lastOrderId
        string lastPaymentId
    }
```

### 4. Strict Validation, Alerting &amp; Spaced Repetition Decision Flow

```mermaid
flowchart LR
    Input["Session Form / API POST"] --> Val{"StudyValidators\nValid Date, <=Today,\n1..1440m, Conf 1..5?"}
    Val -- Invalid --> Reject["Inline Error / HTTP 400"]
    Val -- Valid --> Compute["AnalyticsEngine.compute\n[today - 6d, today]"]
    Compute --> Neg{"Any subject\ndaysSince >= 3?"}
    Neg -- Yes --> AlertN["Raise Neglect Alert (Warning/Critical)"]
    Compute --> Short{"last7DaysHours < goalHours?"}
    Short -- Yes --> AlertS["Raise Weekly Shortfall Alert"]
    Compute --> SRS{"Last Session Confidence"}
    SRS -- "1 or 2" --> D1["Next Review: +1 Day"]
    SRS -- "3" --> D3["Next Review: +3 Days"]
    SRS -- "4" --> D5["Next Review: +5 Days"]
    SRS -- "5" --> D7["Next Review: +7 Days"]
```

---

## Deep Module &amp; Function-by-Function Engineering Reference

### 5.1 Theme Tokens, DST-Immune Calendar Math &amp; Strict Validators
* **[`app_theme.dart`](studysprint/lib/core/app_theme.dart)**:
  * `AppTheme`: Encapsulates obsidian/forest Material 3 palette tokens (`canvasBlack = #050505`, `cardDark = #111111`, `surfaceDark = #171817`, `forestDark = #113601`, `mossyTint = #162312`, `brandLime = #83D65C`, `brandLimeBright = #A3E882`, `crispWhite = #FCFFFA`, `ctaInk = #0D0D0D`, `mutedGray = #A1A69F`, `lineBorder = #2B2E29`, `limeBorder = #335B22`, `starGold = #FCBB00`, semantic `success`, `warning`, `danger`) and `buildTheme()` configuring platform transitions (`CupertinoPageTransitionsBuilder` on touch platforms, `FadeUpwardsPageTransitionsBuilder` on desktop), `InkSparkle.splashFactory`, and consistent dark input/button geometry.
* **[`date_utils.dart`](studysprint/lib/core/date_utils.dart)**:
  * `StudyDateUtils.parseStrictDate(raw)`: Validates `YYYY-MM-DD` bounds (`2000..2100`, month `1..12`, day `1..31`) and verifies no calendar rollover occurred (`candidate.year/month/day` parity), returning `null` for impossible dates like `2026-02-30` or `2026-04-31`.
  * `StudyDateUtils.daysBetween(fromIso, toIso)`: Converts parsed dates to `DateTime.utc(...)` before `.difference().inDays` so Daylight Saving Time transitions never shift calendar day deltas.
  * `StudyDateUtils.isWithinLast7Days(entryDate, todayIso)`: Enforces `0 <= daysBetween(entryDate, todayIso) <= 6`.
  * `todayIso()`, `formatLocalDate()`, `addDays()`, `formatFriendly()`, `formatHours()`, `formatMinutesCompact()`.
* **[`validators.dart`](studysprint/lib/core/validators.dart)**:
  * `StudyValidators.validateStudyDate`, `validateExamDate`, `validateSubject` (`2..50` chars, rejects blank/whitespace), `validateMinutes` (whole integers `1..1440`), `validateConfidence` (`1..5`), `validateWeeklyGoalHours` (`0 < x <= 168`, non-NaN/infinite).

### 5.2 Immutable Domain Models ([`study_models.dart`](studysprint/lib/models/study_models.dart))
* Defines immutable JSON-serializable entities with defensive `fromJson` clamping and `copyWith` updates: `StudySession`, `StudentProfile` (with `avatarData`, `role`, `studentClass`, `boardOrExam`), `SyllabusTopic`, `ExamTarget`, `TimetableBlock`, `QuizQuestion`, `QuizAttempt`, `GroupMember`, `GroupMessage`, `StudyGroup`, `ParentPortalState`, and top-level `WorkspaceData`.

### 5.3 Analytics, Alerts, Spaced Repetition &amp; Local Coach ([`analytics_engine.dart`](studysprint/lib/services/analytics_engine.dart))
* `AnalyticsEngine.sortNewestFirst(sessions)`: Primary sort descending by ISO date, tie-broken descending by `createdAt` timestamp.
* `AnalyticsEngine.compute(data, {todayIso})`: Computes rolling 7-day minutes/hours, weekly progress ratio, remaining hours, daily histogram (`dailyLast7Days`), per-subject stats (`SubjectStat`), `weakestSubject`, consecutive study streak (`_computeStreak`), average `focusIntegrity`, `avgQuizPercent`, and 5 `MasteryBadge` unlocks (`first_sprint`, `streak_3`, `goal_crusher`, `deep_focus`, `comeback_kid`).
* `AnalyticsEngine.computeAlerts(...)`: Emits `neglect_<subject>` (`daysSinceStudied >= 3`, escalating to `critical` at `>= 5`), `weekly_shortfall` / `weekly_met`, `exam_<id>`, or `weakest_<subject>`.
* `AnalyticsEngine.computeRevisionQueue(...)`: Assigns `+1d / +3d / +5d / +7d` review schedules based on latest session confidence per subject and sorts most-overdue first.
* `AnalyticsEngine.computeLocalCoach(...)`: Zero-API-key heuristic planner recommending concrete study blocks based on neglect, spaced-repetition due dates, weakest confidence, exam countdowns, and focus integrity.

### 5.4 Curriculum Quiz Bank, Dynamic Sample Seeder &amp; Storage
* **[`curriculum_quiz_bank.dart`](studysprint/lib/services/curriculum_quiz_bank.dart)**: `CurriculumQuizBank.generate(...)` tailors board-level or competitive (`JEE`, `NEET`, `Olympiad`) MCQs offline across Mathematics, Science (Physics/Chemistry/Biology), Computer Science, English, and general subjects whenever Groq API is unavailable or offline.
* **[`sample_data.dart`](studysprint/lib/services/sample_data.dart)**: `SampleData.createRiyaSample({todayIso})` anchors sample sessions dynamically relative to today (`0d`, `-1d`, `-3d` Science @ conf `2`, `-5d`, `-9d` outside the 7-day window) totaling exactly `3.0h` in the last 7 days against a `10h` goal so every alert works immediately on any calendar date.
* **[`storage_service.dart`](studysprint/lib/services/storage_service.dart)**: Manages `SharedPreferences` keys (`studysprint_workspace_v1`, `studysprint_initialized_v1`, `studysprint_ws_id_v1`, `studysprint_api_url_v1`) and generates cryptographically random `ss_<12-hex>` anonymous workspace IDs on first launch.

### 5.5 State Machine ([`StudyState`](studysprint/lib/state/study_state.dart)) &amp; Dual-Backend Sync ([`ApiSyncService`](studysprint/lib/services/api_sync_service.dart))
* `StudyState` orchestrates Pomodoro countdown tickers, soundscape selection (`setSoundscape`, `previewSoundscape`, `setSoundscapeVolume`), YouTube study filters (`setBlockYtHomepage`, `setOnlyStudyChannels`), distraction tracking (`recordDistractionSwitch`), optimistic local persistence (`_persistAndSync()`), CSV generation (`buildCsvExport`), and non-blocking backend sync (`_api.syncWorkspace`, `_api.pushFocusStatus`, `askCoach`, `generateQuiz`, group/pledge/share calls).
* `ApiSyncService.resolveBaseUrl(...)` automatically routes local Vite/Flutter debug sessions (`:5173` / non-4000 localhost) to `http://localhost:4000`, same-origin web production traffic to `Uri.base.origin`, and mobile/native builds to `https://studysprint.developermeetratwani.workers.dev`.

### 5.6 Cross-Platform Facade: Web Audio, Canvas Avatar Cropper, Share &amp; Payments
* Conditional export in [`focus_guard.dart`](studysprint/lib/services/focus_guard.dart) routes web compilation (`dart.library.js_interop`) to [`focus_guard_web.dart`](studysprint/lib/services/focus_guard_web.dart) and native builds to [`focus_guard_native.dart`](studysprint/lib/services/focus_guard_native.dart):
  * **Web Implementation (`focus_guard_web.dart`)**: `document.visibilitychange` listener, `requestFullscreen` / `exitFullscreen`, procedural Web `AudioContext` soundscape synthesis (`AudioBuffer` noise + oscillator chord synthesis), HTML5 `<input type="file">` + `<canvas>` `144x144` square center-crop JPEG encoder, `navigator.share` / `https://wa.me/?text=...` launcher, CSV Blob trigger, and Razorpay `checkout.js` JS interop.
  * **Native Implementation (`focus_guard_native.dart`)**: `MethodChannel('studysprint/app_blocker')` calls for Android permissions, Focus Shield activation, `AudioTrack` soundscapes, Android gallery photo picker, WhatsApp/Chooser share intents, and `RazorpayCheckoutActivity`.

### 5.7 Native Android Kotlin Subsystem
Located in [`studysprint/android/app/src/main/kotlin/com/example/studysprint/`](studysprint/android/app/src/main/kotlin/com/example/studysprint):
* **`MainActivity.kt`**: Exposes 14+ channel handlers (`hasUsageAccess`, `openUsageAccessSettings`, `hasOverlayPermission`, `openOverlaySettings`, `hasAccessibilityPermission`, `openAccessibilitySettings`, `openAppSettings`, `setFocusShield`, `openRazorpayCheckout`, `startSoundscape`, `stopSoundscape`, `setSoundscapeVolume`, `pickAvatarImage`, `shareText`) plus `144x144` square `BitmapFactory` JPEG scaling (`cropAndEncodeBase64`).
* **`FocusAccessibilityService.kt`**: Listens to foreground `AccessibilityEvent`s, verifies active rule list from `FocusShieldService.loadShieldRules`, detects both target package names and YouTube Shorts / Instagram Reels UI view IDs, and renders a non-bypassable `TYPE_ACCESSIBILITY_OVERLAY` shield screen with `Return to StudySprint` and `Exit App to Home` actions.
* **`FocusShieldService.kt`**: Runs a persistent notification foreground service monitoring `UsageStatsManager.queryEvents(...)`, normalizes app names via `APP_SYNONYMS` (Instagram, YouTube, Shorts, Snapchat, WhatsApp, Facebook, X/Twitter, Reddit, BGMI/PUBG, Free Fire, Telegram, Discord, Netflix), and persists rules in `studysprint_shield_prefs`.
* **`FocusAudioEngine.kt`**: Streams daemon-thread `ShortArray` PCM buffers (`22050 Hz` mono 16-bit) through `AudioTrack.MODE_STREAM` for zero-asset offline ambient music.
* **`RazorpayCheckoutActivity.kt`**: Renders Razorpay Test Mode Checkout inside a full-screen dark `WebView`, bridges payment results safely via `@JavascriptInterface`, and intercepts non-HTTP UPI/wallet URIs cleanly via `Intent.ACTION_VIEW`.

### 5.8 Chrome Extension (Manifest V3) Web-Presence Blocker
Located in [`studysprint/extension/`](studysprint/extension):
* [`manifest.json`](studysprint/extension/manifest.json): Manifest V3 specification (`version: 1.0.6`), `tabs`, `storage`, `alarms`, host permissions for local Express &amp; live Cloudflare Workers.
* [`background.js`](studysprint/extension/background.js): Evaluates active tabs on `chrome.tabs.onUpdated`, fetches workspace lock status via `fetchFocusState()`, parses blocked domains (`extractDomains`), intercepts distracting URLs + Shorts/Reels (`isDistractingUrl`), and redirects to `blocked.html`.
* [`popup.html`](studysprint/extension/popup.html) / [`popup.js`](studysprint/extension/popup.js) &amp; [`blocked.html`](studysprint/extension/blocked.html) / [`blocked.js`](studysprint/extension/blocked.js): Dark-forest accessible UI components with `forced-colors: active` high-contrast media support.

### 5.9 UI Screens, Responsive Navigation Shell &amp; CustomPainter Visualizations
* **Screens ([`studysprint/lib/screens/`](studysprint/lib/screens))**: `AuthScreen` (`auth_screen.dart`), `HomeShell` (`home_shell.dart`, responsive `NavigationRail` + 5-item mobile `NavigationBar` + overflow-safe AppBar actions), `OverviewTab`, `FocusTab`, `HistoryTab`, `PlanTab`, `GroupsTab`, `CoachTab`, and `ParentTab`.
* **Widgets ([`studysprint/lib/widgets/`](studysprint/lib/widgets))**: `StudySprintLogo`, `UserAvatar`, `AvatarPickerRow`, `FocusBackdrop` (`brand_logo.dart`), `GlassCard`, `GoalRadialRing`, `ConfidenceDotBar`, `UsageMeterBar` (`premium_ui.dart`), `SubjectHoursChart`, `DailyStudyChart`, `ConfidenceTrendChart`, `PomodoroRingPainter` (`charts.dart`), `ProfileSetupSheet`, `SessionEditorSheet`, and `TopicQuizDialog`.

### 5.10 Cloudflare Workers Edge Runtime &amp; Express 5 + MongoDB Backend
* **Cloudflare Workers ([`studysprint/cloudflare/src/index.ts`](studysprint/cloudflare/src/index.ts))**: Routes `runWorkerFirst` paths (`/api/*`, `/auth`, `/login`, `/signup`, `/download`, `/apk`, `/share/*`) defined in [`cloudflare.config.ts`](studysprint/cloudflare/cloudflare.config.ts), serves Flutter Web + `/downloads/studysprint.apk` from static `ASSETS`, persists state in `STUDY_KV`, hashes passwords with Web Crypto `PBKDF2-SHA256`, calls Groq Chat Completions, signs Razorpay orders, and renders SSR auth/download/share HTML views.
* **Express 5 + MongoDB / Atomic JSON Server ([`studysprint/server/`](studysprint/server))**: `createApp` ([`app.mjs`](studysprint/server/app.mjs)) pairs with `WorkspaceStore` ([`storage.mjs`](studysprint/server/storage.mjs)), supporting live MongoDB collections when `MONGODB_URI` is present or automatic sequential `.tmp` + `fs.rename` JSON storage fallback, `crypto.scryptSync` + `timingSafeEqual` auth, and `node:test` integration verification.

---

## REST API Contract &amp; Workers KV / MongoDB Schema

| Method | Endpoint | Auth / Workspace Scope | Purpose &amp; Validation Rules |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/health` | Public | Returns `{ ok, database, groqConfigured, razorpayTestConfigured }` |
| `POST` | `/api/auth/signup` | Public / `X-Workspace-Id` | Creates user with salted password hash (`PBKDF2` / `scryptSync`) + Class &amp; Board |
| `POST` | `/api/auth/login` | Public | Constant-time credential verification returning linked `workspaceId` &amp; profile |
| `GET` | `/auth`, `/login`, `/signup`, `/download`, `/apk` | Public | Server-rendered dark-mode authentication portals &amp; native Android APK download page |
| `GET` / `PUT` | `/api/workspace` | `X-Workspace-Id` | Reads or persists validated `WorkspaceData` snapshot |
| `POST` | `/api/sessions` | `X-Workspace-Id` | Validates date/bounds (`400` on invalid calendar/overflow) &amp; prepends session |
| `GET` / `POST` | `/api/focus-status` | `X-Workspace-Id` | Syncs active Focus Lock state, blocked domains/packages &amp; Shorts/Reels flag |
| `POST` | `/api/coach/ask` | `X-Workspace-Id` | Queries Groq `llama-3.3-70b-versatile` with deterministic fallback |
| `POST` | `/api/quiz/generate` | `X-Workspace-Id` | Generates 3–6 Class/Board-calibrated MCQs in JSON mode (`CurriculumQuizBank` fallback) |
| `GET` / `POST` | `/api/groups`, `/api/groups/:code`, `/:code/join`, `/:code/message` | `X-Workspace-Id` | Group creation, invite lookup, member ranking, and squad check-in stream |
| `POST` | `/api/pledge/create-order`, `/api/pledge/verify` | `X-Workspace-Id` | Creates Razorpay Test orders (`INR 10–5000`) &amp; verifies HMAC-SHA256 signatures |
| `POST` / `GET` | `/api/share`, `/share/:shareId` | `X-Workspace-Id` (create) | Generates &amp; serves anonymous read-only student progress reports |

* **Cloudflare Workers KV Key Topology (`STUDY_KV`)**: `ws:<workspaceId>` &bull; `user:<lowercaseEmail>` &bull; `focus:<workspaceId>` &bull; `share:<shareId>` &bull; `group:<CODE>`.
* **MongoDB Collections (`studysprint` DB)**: `workspaces`, `users`, `focus_status`, `shares`, `groups`.

---

## Security, Cryptography &amp; WCAG 2.1 AA Accessibility Engineering

* **Zero Secrets Committed**: `GROQ_API_KEY`, `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, and `MONGODB_URI` stay strictly in gitignored `.env` files or Cloudflare runtime secrets; `.wrangler/`, `.cloudflare/`, `node_modules/`, `build/`, and `web/downloads/` stay excluded from Git.
* **Cryptographic Auth &amp; Payment Integrity**: Web Crypto `PBKDF2-SHA256` (`100,000` rounds) on Edge Workers, `crypto.scryptSync` (`64-byte` key) + `crypto.timingSafeEqual` on Express 5, and constant-time HMAC-SHA256 signature verification across all Razorpay callbacks.
* **WCAG 2.1 AA Accessibility**: Verified high-contrast dark surfaces (`#050505` / `#171817`) paired with `#83D65C` lime (`&gt; 9.6:1`), `#FCFFFA` primary text (`&gt; 14:1`), `#0D0D0D` ink on `#83D65C` controls (`10.8:1`), `#A1A69F` muted labels (`&gt;= 6.7:1`), `&gt;= 48dp` touch targets, `Semantics` descriptions, password visibility toggle, and verified zero horizontal overflow at `375x812` mobile and `2.0x` text scale.

---

## ATS Technical Skills &amp; Engineering Competency Matrix

| Engineering Category | Verified Technologies, Frameworks &amp; Patterns |
| :--- | :--- |
| **Cross-Platform UI &amp; State** | Flutter `3.29+`, Dart `^3.7.2`, Material 3, Custom 2D `CustomPainter` Charts &amp; Rings, `ChangeNotifier` / `ListenableBuilder`, Responsive `NavigationRail` + `NavigationBar`, Progressive Web App (PWA), Conditional Platform Compilation |
| **Android Native Systems** | Kotlin, Android SDK, `AccessibilityService` (`TYPE_ACCESSIBILITY_OVERLAY`), `AccessibilityNodeInfo` Tree Inspection, `ForegroundService`, `UsageStatsManager` (`UsageEvents`), `AudioTrack` Real-Time PCM Synthesis, Android `WebView` + `@JavascriptInterface`, `BitmapFactory` Image Compression, Flutter `MethodChannel` |
| **Browser Extensions** | Chrome Extension **Manifest V3 (MV3)**, Background Service Workers, `chrome.tabs` / `chrome.storage` / `chrome.alarms`, Content Security Policy (CSP) Hardening |
| **Serverless Edge &amp; Backend** | Cloudflare Workers, Cloudflare Workers KV, `cf` CLI, `@cloudflare/vite-plugin`, TypeScript, Node.js, Express 5, MongoDB Driver, Atomic File I/O Queue, RESTful API Design, Server-Side Rendering (SSR) |
| **AI, FinTech &amp; AppSec** | Groq Inference API (`llama-3.3-70b-versatile`), JSON-Schema Prompt Engineering, Razorpay Orders API &amp; Checkout (`checkout.js`), HMAC-SHA256 Verification, `PBKDF2-SHA256`, `scryptSync`, `timingSafeEqual`, Strict Input/Calendar Validation |
| **Testing, QA &amp; A11y** | `flutter analyze`, `flutter_test` (Unit, Widget, Responsive `375x812` &amp; WCAG `AccessibilityGuideline` at `2.0x` Scale), Vitest (`@cloudflare/vitest-plugin` `workerd`), Node.js `node:test`, WCAG 2.1 AA |

---

## Clean Repository Structure, Configuration &amp; Setup Guide

```text
.
├── .gitignore
├── LICENSE
├── README.md                                  # Root senior technical architecture & ATS documentation
├── docs/branding/                             # Custom StudySprint banners, SVG wordmarks & shield emblems
│   ├── studysprint-hero-banner.jpg
│   ├── studysprint-wordmark.svg
│   ├── focus-shield-emblem.jpg
│   ├── ai-coach-emblem.jpg
│   └── chrome-extension-badge.svg
└── studysprint/
    ├── analysis_options.yaml
    ├── pubspec.yaml
    ├── pubspec.lock
    ├── README.md
    ├── assets/images/logo.jpg                 # Packaged app icon (Web PWA & Android launcher)
    ├── android/                               # Native Kotlin APK source (Accessibility, Shield, AudioTrack, Razorpay)
    ├── cloudflare/                            # Cloudflare Workers + KV + Vite + Vitest suite
    ├── extension/                             # Chrome Extension (Manifest V3) website & Shorts/Reels blocker
    ├── lib/                                   # Dart application layers (core, models, screens, services, state, widgets)
    ├── server/                                # Express 5 + MongoDB / Atomic JSON server & node:test suite
    ├── test/widget_test.dart                  # Automated unit, responsive layout & WCAG 2.1 AA tests
    └── web/                                   # PWA shell, icons & packaged Android APK (/downloads/studysprint.apk)
```

### Environment Variables (Local Express &amp; Cloudflare Secrets — Never Committed)

| Variable | Target | Purpose |
| :--- | :--- | :--- |
| `PORT` | Express | Server listen port (default `4000`) |
| `MONGODB_URI` | Express | Optional MongoDB connection string (falls back cleanly to `data/store.json` if omitted) |
| `GROQ_API_KEY` | Express &amp; Cloudflare | Enables `llama-3.3-70b-versatile` AI Coach &amp; MCQ generation (uses local fallbacks if omitted) |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET` | Express &amp; Cloudflare | Enables live Razorpay Test Mode order creation &amp; HMAC-SHA256 verification |

### Quick Start Commands

```bash
# 1. Flutter Analysis, Tests, Web PWA & Android Release APK Builds
cd studysprint
flutter pub get
flutter analyze
flutter test
flutter build web --release
flutter build apk --release

# 2. Local Express 5 Server & Integration Tests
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

## Verified Automated Quality Gates &amp; Production Evidence

| Verification Gate | Exact Command | Latest Observed Result |
| :--- | :--- | :--- |
| **Flutter Static Analysis** | `cd studysprint && flutter analyze` | **0 issues** (`No issues found!`) |
| **Flutter Unit, Widget &amp; WCAG AA Suite** | `cd studysprint && flutter test --no-pub` | **9/9 passed** (strict dates, `F1–F6` alerts, SRS, quiz/leaderboard, `375x812` mobile overflow check, `2.0x` text scale WCAG tap-target/labeled-target/contrast checks, Auth landing flow) |
| **Express 5 API Integration Tests** | `cd studysprint/server && npm test` | **2/2 passed** (`node --test test/api.test.mjs`) |
| **Cloudflare Worker Typecheck &amp; `workerd` Suite** | `cd studysprint/cloudflare && npm run typecheck && npm test` | **0 TypeScript errors** across 5 files; **1/1 passed** (`vp test`) |
| **Packaged Release APK &amp; Live Edge URL** | `studysprint.apk` / `https://studysprint.developermeetratwani.workers.dev` | `v1.0.6+7` (`24,125,769` bytes / `23.0 MB`) served at `/download` alongside live Flutter Web PWA, `/auth`, Groq AI, KV sync &amp; Razorpay Test Mode |
