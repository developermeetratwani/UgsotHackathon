# StudySprint — Implementation Plan

**Target Deadline:** IAIB 2026 Submission (**19 December 2026, 11:59 PM IST**)  
**Development Rule:** Ship and verify all **6 mandatory features (`F1–F6`)** and unit tests before layering optional MVPs and backend extensions.

---

## Phase 0 — Flutter Init, Brand Assets & Orange/White Theme
* [ ] Initialize Flutter project (`flutter create . --platforms=web,android,windows`) inside `studysprint/`.
* [ ] Add minimal dependencies (`shared_preferences`, plus `http` for optional backend sync).
* [ ] Wire Orange (`#F97316`) & White (`#FFFFFF`) Material 3 `ThemeData` in `lib/core/app_theme.dart`.
* [ ] Place `logo.png` / `logo.svg` in `assets/images/` and configure `web/index.html` title, favicon, and splash color.

## Phase 1 — Core Engine & Mandatory Features (`F1–F6`)
* [ ] Build `date_utils.dart` and `validators.dart` (strict date/number/blank rejection).
* [ ] Build `analytics_engine.dart` and `alert_engine.dart` (last-7-day hours, weakest subject, 3-day neglect alert, weekly shortfall alert).
* [ ] Build `storage_service.dart` with Riya's relative-to-today sample data (seeded only on first visit, with Reset & Clear Data options).
* [ ] Write unit tests in `test/` for date boundaries, impossible dates, alerts clearing on new Science log, and weakest-subject selection.
* [ ] Build adaptive shell (`NavigationBar` on mobile `<720px`, `NavigationRail` on desktop `>=720px`).
* [ ] Build **Overview Tab**: Alert banners, 4 KPI cards, editable weekly goal progress bar, `CustomPainter` Subject Hours Bar Chart, and `+ Add Session` form/sheet.
* [ ] Build **History Tab**: Newest-first list, Search + Subject + Concept Tag + Date Range filters, Edit bottom sheet, Delete + Undo snackbar, CSV/JSON export.

## Phase 2 — Focus Timer & Distraction Lock
* [ ] Build **Focus Tab**: CustomPainter Pomodoro ring (`25/5`, `50/10`, custom minutes).
* [ ] Implement `FocusGuard` (`Fullscreen` + `WakeLock` + `visibilitychange` distraction switch counter on web; lifecycle fallback elsewhere).
* [ ] Add "Mind Dump" distraction scratchpad and 1-tap **"Save Sprint to Study Log"**.

## Phase 3 — Syllabus, Spaced Repetition, Exams & Timetable
* [ ] Build Subject → Chapter checklist with per-chapter completion `%` & confidence.
* [ ] Implement `spaced_repetition.dart` (`+1d / +3d / +5d / +7d` review queue driven by confidence).
* [ ] Build Exam Countdowns with calculated daily study minutes needed per exam.
* [ ] Build Weekly Timetable (Mon–Sun planned blocks vs actual logged hours) + `ConfidenceLineChart` (`CustomPainter`).

## Phase 4 — Local Study Coach & Gamification
* [ ] Implement `study_coach.dart` (deterministic top-ROI next session recommendation, zero API keys).
* [ ] Compute consecutive Study Streak & unlockable Mastery Badges (`First Sprint`, `3-Day Streak`, `10-Hr Week`, `Comeback Kid`, `Deep Focus`).

## Phase 5 — Pure-Dart `shelf` Backend & Buddy Share Link
* [ ] Scaffold `server/` Dart `shelf` REST API with anonymous `X-Workspace-Id` workspace isolation and `data/` JSON persistence.
* [ ] Connect `api_sync_service.dart` with graceful offline fallback to `localStorage` (so static web builds never break).
* [ ] Implement Read-Only Buddy/Mentor Share Link (`/share/:shareId`) and `/api/focus-status`.
* [ ] Add `server/test/api_test.dart` verifying validation (`400`), CRUD, and share snapshots.

## Phase 6 — Testing, Build, Verification & Submission
* [ ] Run `flutter analyze`, `flutter test`, and backend `dart test`.
* [ ] Run `flutter build web --release` and verify locally in a Private/Incognito window on desktop (`1280×800`) and phone (`375×812`) viewports.
* [ ] Capture app screenshots, update `README.md` with setup, deployment steps, and full tool/library disclosure.
* [ ] Deploy live URL (zero login) and verify it stays active until **27 December 2026**.
* [ ] Record 2–3 minute explanation video following the suggested IAIB 2026 structure.
