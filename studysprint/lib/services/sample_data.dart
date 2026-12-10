import '../core/date_utils.dart';
import '../models/study_models.dart';

/// Fictional sample data (Riya) generated dynamically relative to today's date
/// so "last 7 days" and "3-day Science neglect" alerts work on any date.
class SampleData {
  SampleData._();

  static WorkspaceData createRiyaSample({String? todayIso}) {
    final today = todayIso ?? StudyDateUtils.todayIso();
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    // Last 7 days total = 45 + 35 + 40 + 60 = 180 mins = 3.0 hours.
    // With 10 hr/week goal -> 7 hours short!
    // Science last studied 3 days ago with confidence 2 -> triggers 3-day neglect + weakest subject!
    final sessions = <StudySession>[
      StudySession(
        id: 'seed_1',
        date: today,
        subject: 'Maths',
        topic: 'Algebra',
        minutes: 45,
        confidence: 3,
        tag: 'Needs Practice',
        focusIntegrity: 96,
        distractionCount: 1,
        createdAt: nowMs - 1000,
      ),
      StudySession(
        id: 'seed_2',
        date: StudyDateUtils.addDays(today, -1),
        subject: 'English',
        topic: 'Essay Structure',
        minutes: 35,
        confidence: 4,
        tag: 'Solved Mock',
        focusIntegrity: 100,
        distractionCount: 0,
        createdAt: nowMs - 2000,
      ),
      StudySession(
        id: 'seed_3',
        date: StudyDateUtils.addDays(today, -3),
        subject: 'Science',
        topic: 'Chemical Equations',
        minutes: 40,
        confidence: 2,
        tag: 'Formula Weak',
        focusIntegrity: 88,
        distractionCount: 2,
        createdAt: nowMs - 3000,
      ),
      StudySession(
        id: 'seed_4',
        date: StudyDateUtils.addDays(today, -5),
        subject: 'Computer Science',
        topic: 'Recursion & Trees',
        minutes: 60,
        confidence: 5,
        tag: 'Solved Mock',
        focusIntegrity: 100,
        distractionCount: 0,
        createdAt: nowMs - 4000,
      ),
      // Older session outside last 7 days to demonstrate history + confidence progression.
      StudySession(
        id: 'seed_5',
        date: StudyDateUtils.addDays(today, -9),
        subject: 'Maths',
        topic: 'Quadratic Roots',
        minutes: 50,
        confidence: 2,
        tag: 'Formula Weak',
        focusIntegrity: 90,
        distractionCount: 1,
        createdAt: nowMs - 5000,
      ),
    ];

    final syllabus = <SyllabusTopic>[
      const SyllabusTopic(id: 'syl_1', subject: 'Maths', chapter: 'Algebra & Polynomials', completed: true, confidence: 4),
      const SyllabusTopic(id: 'syl_2', subject: 'Maths', chapter: 'Trigonometry Identities', completed: false, confidence: 3),
      const SyllabusTopic(id: 'syl_3', subject: 'Science', chapter: 'Chemical Reactions', completed: false, confidence: 2),
      const SyllabusTopic(id: 'syl_4', subject: 'Science', chapter: 'Light & Optics', completed: false, confidence: 2),
      const SyllabusTopic(id: 'syl_5', subject: 'English', chapter: 'Analytical Paragraphs', completed: true, confidence: 4),
      const SyllabusTopic(id: 'syl_6', subject: 'Computer Science', chapter: 'Data Structures Basics', completed: true, confidence: 5),
    ];

    final exams = <ExamTarget>[
      ExamTarget(
        id: 'ex_1',
        subject: 'Science',
        title: 'Science Unit Test',
        examDate: StudyDateUtils.addDays(today, 6),
        dailyTargetMinutes: 45,
      ),
      ExamTarget(
        id: 'ex_2',
        subject: 'Maths',
        title: 'Maths Pre-Board Mock',
        examDate: StudyDateUtils.addDays(today, 14),
        dailyTargetMinutes: 50,
      ),
    ];

    final timetable = <TimetableBlock>[
      const TimetableBlock(id: 'tt_1', weekday: 1, subject: 'Maths', plannedMinutes: 60),
      const TimetableBlock(id: 'tt_2', weekday: 2, subject: 'Science', plannedMinutes: 60),
      const TimetableBlock(id: 'tt_3', weekday: 3, subject: 'English', plannedMinutes: 45),
      const TimetableBlock(id: 'tt_4', weekday: 4, subject: 'Science', plannedMinutes: 60),
      const TimetableBlock(id: 'tt_5', weekday: 5, subject: 'Maths', plannedMinutes: 60),
      const TimetableBlock(id: 'tt_6', weekday: 6, subject: 'Computer Science', plannedMinutes: 60),
    ];

    final blockedApps = <BlockedAppRule>[
      const BlockedAppRule(
        id: 'blk_insta',
        appName: 'Instagram',
        identifier: 'com.instagram.android · instagram.com',
        category: 'Social',
        blockedDuringFocus: true,
        dailyLimitMinutes: 20,
        usedMinutesToday: 14,
      ),
      const BlockedAppRule(
        id: 'blk_yt',
        appName: 'YouTube Shorts',
        identifier: 'com.google.android.youtube · youtube.com/shorts',
        category: 'Video',
        blockedDuringFocus: true,
        dailyLimitMinutes: 25,
        usedMinutesToday: 18,
      ),
      const BlockedAppRule(
        id: 'blk_snap',
        appName: 'Snapchat',
        identifier: 'com.snapchat.android · snapchat.com',
        category: 'Social',
        blockedDuringFocus: true,
        dailyLimitMinutes: 15,
        usedMinutesToday: 9,
      ),
      const BlockedAppRule(
        id: 'blk_whatsapp',
        appName: 'WhatsApp',
        identifier: 'com.whatsapp · web.whatsapp.com',
        category: 'Messaging',
        blockedDuringFocus: false,
        dailyLimitMinutes: 45,
        usedMinutesToday: 22,
      ),
      const BlockedAppRule(
        id: 'blk_games',
        appName: 'Mobile Games / Reels',
        identifier: 'com.pubg.imobile · poki.com',
        category: 'Gaming',
        blockedDuringFocus: true,
        dailyLimitMinutes: 15,
        usedMinutesToday: 0,
      ),
    ];

    return WorkspaceData(
      sessions: sessions,
      weeklyGoalHours: 10.0,
      syllabus: syllabus,
      exams: exams,
      timetable: timetable,
      blockedApps: blockedApps,
      profile: const StudentProfile(
        name: 'Riya (Sample)',
        studentClass: 'Class 10',
        boardOrExam: 'CBSE',
        profileCustomized: false,
      ),
      quizAttempts: <TopicQuizAttempt>[
        TopicQuizAttempt(
          id: 'qz_seed_1',
          date: today,
          subject: 'Maths',
          topic: 'Algebra & Polynomials',
          studentClass: 'Class 10',
          boardOrExam: 'CBSE',
          score: 4,
          total: 4,
          source: 'local',
          createdAt: nowMs - 800,
        ),
      ],
      parentPortal: const ParentPortalConfig(),
      joinedGroupCode: 'SS-10CBSE',
      blockShortsAndReels: true,
      strictFocusLock: true,
      blocksTriggeredToday: 4,
      minutesReclaimed: 55,
      focusCoins: 120,
      mindDump: const <String>['Check physics lab dates after timer'],
      pledge: const FocusPledge(),
    );
  }
}
