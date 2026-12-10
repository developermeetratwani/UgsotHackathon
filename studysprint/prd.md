# StudySprint — Product Requirements Document (PRD)

**Competition:** IAIB 2026  
**Target Platform:** Flutter Web (primary live submission URL) + Android / Desktop (single codebase)  
**Visual Theme:** Vibrant Sprint Orange (`#F97316`) & Crisp Pure White (`#FFFFFF`)  
**External API Keys Required:** **Zero (0)** — 100% self-contained logic and local/optional backend storage.

---

## 1. Problem Statement & Product Vision

Students often study hard without knowing where their hours actually go, which subjects are quietly slipping into neglect, or which weak chapters need urgent revision before exams.

**StudySprint** turns quick daily study logs into clear visual feedback, date-aware smart alerts, spaced-repetition revision queues, and a distraction-aware focus timer—working instantaneously in both mobile and laptop browsers **without login, sign-up, or external paid APIs**.

### Primary Persona (Sample Scenario)
* **Riya (Class 10/12 Student)**: Targets **10 study hours/week**. Logs sessions such as *"Maths · Algebra · 45 minutes · Confidence 3/5"*. Immediately sees if Science has been neglected for 3 days, which subject has her lowest confidence, and what single 30-minute sprint will raise her readiness fastest.

---

## 2. Hackathon Rules & Constraints

1. **No Login / No Sign-Up**: App opens directly into a working dashboard in Private/Incognito browsers.
2. **Browser Persistence First**: All logs, goals, syllabus progress, and exams persist across refreshes (`localStorage` via `shared_preferences`), optionally syncing to an isolated anonymous backend workspace (`X-Workspace-Id`).
3. **Mobile & Laptop Responsive**: Zero horizontal overflow on small phone screens (`360px` width); touch targets ≥ `44×44px`.
4. **Fictional Sample Data Only**: Pre-seeded on first launch with Riya's relative-to-today sample sessions (can be reset or cleared anytime).
5. **Exact "This Week" Rule**: Always defined as the **last 7 calendar days**, including today and the 6 days before it (`[today - 6 days, today]`).
6. **Zero Secrets**: No API keys, tokens, or passwords in the codebase or public repository.

---

## 3. Visual Identity & Color System

| Role | Hex | Usage |
| :--- | :--- | :--- |
| **Primary Orange** | `#F97316` | Primary CTAs, progress fills, active nav, Pomodoro ring |
| **Deep Tangerine** | `#EA580C` | Pressed states, hover highlights, primary gradients |
| **Soft Peach Tint** | `#FFF7ED` | Subtle highlight cards, alert surfaces, chip backgrounds |
| **Warm Border** | `#FED7AA` | Card accents, selected chips, active focus frames |
| **Canvas White** | `#FFFFFF` / `#FAFAFA` | Primary surfaces and clean app background |
| **Slate Ink** | `#0F172A` / `#475569` | High-contrast body copy and secondary labels |
| **Semantic Status** | `#16A34A` / `#D97706` / `#DC2626` | Goal achieved / warning / critical neglect or low-confidence |

---

## 4. Mandatory Features (`F1–F6`)

### F1 — Add a Study Session
* **Fields**:
  * `Date` (`YYYY-MM-DD`, defaults to today)
  * `Subject` (quick-pick chips + custom subject input; e.g., Maths, Science, English, History, Physics)
  * `Topic` (optional short detail; e.g., `Algebra`)
  * `Minutes studied` (positive integer)
  * `Confidence` (`1` to `5` rating selector with labels)
  * `Concept Tag` (optional: `None`, `Needs Practice`, `Formula Weak`, `Solved Mock`)
* **Strict Validation**:
  * Reject blank/whitespace-only Subject.
  * Reject `0`, negative numbers, non-numeric values, or `> 1440` minutes.
  * Reject impossible dates (e.g., `2026-02-30`, `2026-04-31`), malformed dates, or future dates for completed study logs.
  * Confidence strictly bounded to `1..5`.

### F2 — Saved History
* Displays all saved sessions sorted **newest first** (`date DESC`, then `createdAt DESC`).
* Persisted immediately in browser storage; survives page refresh and browser reopen.

### F3 — Edit & Delete
* Any record can be edited in a bottom sheet/dialog using the exact same strict validation rules as **F1**.
* Deleting a record removes it immediately and offers a temporary **Undo** snackbar.
* All KPIs, charts, weekly goal progress, smart alerts, and revision queues recompute instantaneously.

### F4 — Filter & Search
* Text search matching `Subject`, `Topic`, or `Concept Tag`.
* Subject dropdown filter + Concept Tag filter (including quick `"Weak Concepts"` filter).
* Date range filters (`From` / `To`) plus quick presets (`All`, `Last 7 Days`, `Last 30 Days`) and 1-tap `Clear Filters`.

### F5 — Goal & Dashboard
* Editable **Weekly Study Hours Goal** (e.g., `10 hrs/week`, validated `> 0` and `<= 168`).
* **Required Dashboard Widgets**:
  1. **Total hours studied in the last 7 days** (formatted e.g. `3.0 hrs` / `3h 00m`).
  2. **Study time per subject chart** (responsive orange horizontal bar chart).
  3. **Weakest subject** based on lowest recorded confidence (shows average confidence + lowest recorded rating).
  4. **Weekly goal progress bar** (`completed / target hrs`, `%`, remaining hours).

### F6 — Smart Alerts
* Minimum 2 live-updating alerts (with date math):
  1. **Subject Neglect Alert (Date-Based)**: Scans tracked subjects; if any subject has not been studied for `>= 3` days (e.g., *"You haven’t studied Science for 3 days. Time to revise it!"*), displays an urgent orange/red alert. Disappears/updates immediately when a recent session for that subject is logged.
  2. **Weekly Target Shortfall Alert**: Calculates `goalHours - last7DaysHours` (e.g., *"You’re 7 hours short of this week’s target."*) or displays a celebration banner when the weekly goal is met.
  3. **Low-Confidence / Revision Alert**: Highlights weakest subject or urgent due revisions.

---

## 5. Extended MVPs & Bonus Features

1. **Pomodoro & Focus Lock Timer (Anti-Distraction)**:
   * Presets (`25/5`, `50/10`, `15m Sprint`, custom) rendered with an animated orange progress ring.
   * **Browser Focus Lock**: Optional Fullscreen + `WakeLock` + `Page Visibility` (`visibilitychange`) detector that counts tab/app switches while the timer runs, displays a **Focus Integrity %** score, and offers a **"Mind Dump"** box to park distracting urges until the timer ends.
   * 1-tap **"Save Sprint to Study Log"** pre-fills Subject, Topic, and completed minutes.
   * *(Honest Platform Note)*: Browser security prevents any website from force-closing native phone apps like Instagram; native OS app-blocking is scoped as an optional Android `MethodChannel` / Chrome extension companion.
2. **Subject → Chapter Syllabus Tree**:
   * Expandable chapter checklists per subject showing syllabus completion `%` and per-chapter confidence.
3. **Spaced Repetition Revision Queue**:
   * Automatically schedules next review dates from latest confidence (`1–2 → +1 day`, `3 → +3 days`, `4 → +5 days`, `5 → +7 days`) with `Overdue / Due Today / Upcoming` badges.
4. **Exam Countdowns & Daily Target Pace**:
   * Add upcoming exam dates (e.g., *"Science Unit Test in 9 days"*) and auto-calculate recommended daily minutes based on remaining syllabus/confidence.
5. **Weekly Study Timetable (Planned vs Actual)**:
   * Assign weekly target blocks per subject across `Mon–Sun` and compare planned hours vs actual logged sessions.
6. **Confidence Progression Line Chart**:
   * Multi-session trend line visualizing confidence growth per subject (`2 → 3 → 4`) over time.
7. **Study Streak & Mastery Badges**:
   * Tracks consecutive active days + unlockable badges (`First Sprint`, `3-Day Streak`, `10-Hr Week`, `Comeback Kid`, `Deep Focus 100%`).
8. **Local Rule-Based Study Coach**:
   * Deterministic recommendation card picking the single highest-ROI next study block using neglect days, confidence, and exam proximity (0 API keys).
9. **Optional Pure-Dart Backend (`shelf`) & Read-Only Mentor Share Link**:
   * Anonymous workspace sync (`X-Workspace-Id`), server-side validation, CSV/JSON export, and read-only progress snapshot URL (`/share/:shareId`) for study buddies/mentors.

---

## 6. Navigation Architecture (5 Clean Tabs)

1. **Overview** — Smart Alerts, 4 KPIs, Goal Progress, Subject Hours Chart, Confidence Trend Chart, and `+ Quick Log`.
2. **Focus** — Pomodoro Ring, Focus Lock (Distraction Detector), Mind Dump Scratchpad, Sprint Logger.
3. **History** — Search, Subject/Tag/Date Range filters, Newest-First session list, Edit/Delete, CSV/JSON export.
4. **Plan** — Syllabus Tree, Spaced Repetition Queue, Exam Countdowns, Weekly Timetable (Planned vs Actual).
5. **Coach** — Local Study Coach, Study Streak & Badges, Read-Only Share Link, Demo/Reset Controls.

---

## 7. Acceptance Criteria

* All `F1–F6` flows verified in both `375×812` mobile viewport and `1280×800` desktop viewport.
* Unit tests cover leap-year/impossible date rejection, 7-day window boundaries, weakest-subject tie-breaking, alert disappearance on new session, and spaced-repetition intervals.
* Clean `flutter build web --release` output opens in incognito with zero console errors and persists across hard reload.
