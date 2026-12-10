# StudySprint — Smart Study Planner & Focus Shield (IAIB 2026)

This repository contains **StudySprint** ([`./studysprint`](./studysprint)), a full-stack **Flutter Web & Android** study planner paired with a **Node.js + Express + MongoDB/JSON** backend and a **Manifest V3 Chrome Extension** (`studysprint/extension/`).

## Highlights

* **F1–F6 Core Planner**: Validated study session logging, newest-first persisted history, instant edit/undo delete, search/filter + CSV export, weekly hours goal dashboard, and date-based neglect/shortfall smart alerts.
* **Student / Parent Auth (`Class` & `Board / Entrance Exam`)**: Optional Sign In / Sign Up (`/auth` & in-app screen) plus 1-click **Guest / Demo** access without a mandatory login wall.
* **Regain-Style Focus Shield**: Pomodoro timer with tab-switch guard, blocked site/Shorts rules, Android `UsageStatsManager` MethodChannel bridge, and Manifest V3 browser blocker extension.
* **AI Topic Quiz & Study Coach**: Syllabus-matched practice quizzes and rule-based study coach with optional **Groq** upgrade when `GROQ_API_KEY` is configured.
* **Study Groups, Leaderboard & Parent Portal**: Shareable group codes, live ranking & chat, and Razorpay Test Mode focus pledge / parent pass.

## Quick Start

```bash
cd studysprint
flutter pub get
flutter build web --release

cd server
npm install
npm start
```

Open `http://localhost:4000` (and `/auth` for the standalone web auth form).

For full architecture, PRD, and test commands, see [`studysprint/README.md`](./studysprint/README.md).
