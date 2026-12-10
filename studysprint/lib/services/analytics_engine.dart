import '../core/date_utils.dart';
import '../models/study_models.dart';

enum AlertSeverity { critical, warning, info, success }

class SmartAlert {
  const SmartAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    this.subject,
  });

  final String id;
  final String title;
  final String message;
  final AlertSeverity severity;
  final String? subject;
}

class SubjectStat {
  const SubjectStat({
    required this.subject,
    required this.totalMinutes,
    required this.last7DaysMinutes,
    required this.sessionCount,
    required this.avgConfidence,
    required this.minConfidence,
    required this.latestConfidence,
    required this.lastStudiedDate,
    required this.daysSinceStudied,
  });

  final String subject;
  final int totalMinutes;
  final int last7DaysMinutes;
  final int sessionCount;
  final double avgConfidence;
  final int minConfidence;
  final int latestConfidence;
  final String lastStudiedDate;
  final int daysSinceStudied;
}

class RevisionItem {
  const RevisionItem({
    required this.subject,
    required this.topic,
    required this.lastConfidence,
    required this.lastStudiedDate,
    required this.dueDate,
    required this.daysUntilDue,
  });

  final String subject;
  final String topic;
  final int lastConfidence;
  final String lastStudiedDate;
  final String dueDate;
  final int daysUntilDue; // <= 0 means due today or overdue
}

class DailyStudyPoint {
  const DailyStudyPoint({required this.dateIso, required this.minutes});
  final String dateIso;
  final int minutes;
}

class MasteryBadge {
  const MasteryBadge({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool unlocked;
}

class CoachPlan {
  const CoachPlan({
    required this.headline,
    required this.recommendedSubject,
    required this.recommendedMinutes,
    required this.tips,
  });

  final String headline;
  final String recommendedSubject;
  final int recommendedMinutes;
  final List<String> tips;
}

class DashboardMetrics {
  const DashboardMetrics({
    required this.last7DaysMinutes,
    required this.last7DaysHours,
    required this.goalHours,
    required this.remainingHours,
    required this.progressRatio,
    required this.subjectStats,
    required this.weakestSubject,
    required this.dailyLast7Days,
    required this.streakDays,
    required this.avgFocusIntegrity,
    required this.avgQuizPercent,
    required this.badges,
  });

  final int last7DaysMinutes;
  final double last7DaysHours;
  final double goalHours;
  final double remainingHours;
  final double progressRatio;
  final List<SubjectStat> subjectStats;
  final SubjectStat? weakestSubject;
  final List<DailyStudyPoint> dailyLast7Days;
  final int streakDays;
  final int avgFocusIntegrity;
  final int avgQuizPercent;
  final List<MasteryBadge> badges;
}

class AnalyticsEngine {
  AnalyticsEngine._();

  static List<StudySession> sortNewestFirst(List<StudySession> sessions) {
    final copy = List<StudySession>.from(sessions);
    copy.sort((a, b) {
      final dateCmp = b.date.compareTo(a.date);
      if (dateCmp != 0) return dateCmp;
      return b.createdAt.compareTo(a.createdAt);
    });
    return copy;
  }

  static DashboardMetrics compute(WorkspaceData data, {String? todayIso}) {
    final today = todayIso ?? StudyDateUtils.todayIso();
    final sorted = sortNewestFirst(data.sessions);

    var last7Minutes = 0;
    var integritySum = 0;

    final Map<String, List<StudySession>> bySubject = <String, List<StudySession>>{};
    final Map<String, int> dailyTotals = <String, int>{};

    for (var i = 6; i >= 0; i--) {
      dailyTotals[StudyDateUtils.addDays(today, -i)] = 0;
    }

    for (final s in sorted) {
      integritySum += s.focusIntegrity;
      final inWeek = StudyDateUtils.isWithinLast7Days(s.date, today);
      if (inWeek) {
        last7Minutes += s.minutes;
        dailyTotals[s.date] = (dailyTotals[s.date] ?? 0) + s.minutes;
      }
      final key = s.subject.trim().toLowerCase();
      bySubject.putIfAbsent(key, () => <StudySession>[]).add(s);
    }

    final stats = <SubjectStat>[];
    for (final entries in bySubject.values) {
      // entries are already newest-first because `sorted` is newest-first.
      final display = entries.first.subject.trim();
      var totalMin = 0;
      var weekMin = 0;
      var confSum = 0;
      var minConf = 5;
      var maxDate = entries.first.date;

      for (final item in entries) {
        totalMin += item.minutes;
        if (StudyDateUtils.isWithinLast7Days(item.date, today)) {
          weekMin += item.minutes;
        }
        confSum += item.confidence;
        if (item.confidence < minConf) minConf = item.confidence;
        if (item.date.compareTo(maxDate) > 0) maxDate = item.date;
      }

      stats.add(SubjectStat(
        subject: display,
        totalMinutes: totalMin,
        last7DaysMinutes: weekMin,
        sessionCount: entries.length,
        avgConfidence: confSum / entries.length,
        minConfidence: minConf,
        latestConfidence: entries.first.confidence,
        lastStudiedDate: maxDate,
        daysSinceStudied: StudyDateUtils.daysBetween(maxDate, today),
      ));
    }

    stats.sort((a, b) {
      final weekCmp = b.last7DaysMinutes.compareTo(a.last7DaysMinutes);
      if (weekCmp != 0) return weekCmp;
      return b.totalMinutes.compareTo(a.totalMinutes);
    });

    SubjectStat? weakest;
    if (stats.isNotEmpty) {
      final ranked = List<SubjectStat>.from(stats);
      ranked.sort((a, b) {
        final avgCmp = a.avgConfidence.compareTo(b.avgConfidence);
        if (avgCmp != 0) return avgCmp;
        final latestCmp = a.latestConfidence.compareTo(b.latestConfidence);
        if (latestCmp != 0) return latestCmp;
        final minCmp = a.totalMinutes.compareTo(b.totalMinutes);
        if (minCmp != 0) return minCmp;
        return a.subject.compareTo(b.subject);
      });
      weakest = ranked.first;
    }

    final last7Hours = last7Minutes / 60.0;
    final goal = data.weeklyGoalHours > 0 ? data.weeklyGoalHours : 10.0;
    final remaining = (goal - last7Hours) > 0 ? (goal - last7Hours) : 0.0;
    final ratio = (last7Hours / goal).clamp(0.0, 1.0);

    final dailyPoints = dailyTotals.entries
        .map((e) => DailyStudyPoint(dateIso: e.key, minutes: e.value))
        .toList();

    final streak = _computeStreak(sorted, today);
    final avgIntegrity = sorted.isEmpty ? 100 : (integritySum / sorted.length).round();
    final avgQuizPercent = data.quizAttempts.isEmpty
        ? 0
        : (data.quizAttempts.map((q) => q.percent).reduce((a, b) => a + b) /
                data.quizAttempts.length)
            .round();

    final badges = <MasteryBadge>[
      MasteryBadge(
        id: 'first_sprint',
        title: 'First Sprint',
        subtitle: 'Logged your first study session',
        unlocked: sorted.isNotEmpty,
      ),
      MasteryBadge(
        id: 'streak_3',
        title: '3-Day Consistency',
        subtitle: 'Studied 3 consecutive days',
        unlocked: streak >= 3,
      ),
      MasteryBadge(
        id: 'goal_crusher',
        title: 'Weekly Target Hit',
        subtitle: 'Reached 100% of weekly study hours goal',
        unlocked: last7Hours >= goal,
      ),
      MasteryBadge(
        id: 'deep_focus',
        title: 'Regain Focus Guard',
        subtitle: 'Zero-distraction sprint completed',
        unlocked: sorted.any((s) => s.distractionCount == 0 && s.focusIntegrity == 100),
      ),
      MasteryBadge(
        id: 'comeback_kid',
        title: 'Comeback Kid',
        subtitle: 'All subjects at 3.5+ confidence',
        unlocked: stats.isNotEmpty && stats.every((s) => s.avgConfidence >= 3.5),
      ),
    ];

    return DashboardMetrics(
      last7DaysMinutes: last7Minutes,
      last7DaysHours: last7Hours,
      goalHours: goal,
      remainingHours: remaining,
      progressRatio: ratio,
      subjectStats: stats,
      weakestSubject: weakest,
      dailyLast7Days: dailyPoints,
      streakDays: streak,
      avgFocusIntegrity: avgIntegrity,
      avgQuizPercent: avgQuizPercent,
      badges: badges,
    );
  }

  static int _computeStreak(List<StudySession> sorted, String today) {
    if (sorted.isEmpty) return 0;
    final dates = sorted.map((s) => s.date).toSet();
    var cursor = today;
    if (!dates.contains(cursor)) {
      final yesterday = StudyDateUtils.addDays(today, -1);
      if (!dates.contains(yesterday)) return 0;
      cursor = yesterday;
    }
    var count = 0;
    while (dates.contains(cursor)) {
      count++;
      cursor = StudyDateUtils.addDays(cursor, -1);
    }
    return count;
  }

  static List<SmartAlert> computeAlerts(
    DashboardMetrics metrics,
    WorkspaceData data, {
    String? todayIso,
  }) {
    final today = todayIso ?? StudyDateUtils.todayIso();
    final alerts = <SmartAlert>[];

    // 1. Date-based neglected subject alerts (>= 3 days since last session).
    final neglected = metrics.subjectStats
        .where((s) => s.daysSinceStudied >= 3)
        .toList()
      ..sort((a, b) => b.daysSinceStudied.compareTo(a.daysSinceStudied));

    if (neglected.isNotEmpty) {
      for (final item in neglected.take(2)) {
        alerts.add(SmartAlert(
          id: 'neglect_${item.subject.toLowerCase()}',
          title: 'Revision Reminder',
          message:
              'You haven’t studied ${item.subject} for ${item.daysSinceStudied} days. Time to revise it!',
          severity: item.daysSinceStudied >= 5 ? AlertSeverity.critical : AlertSeverity.warning,
          subject: item.subject,
        ));
      }
    } else if (metrics.subjectStats.isNotEmpty) {
      alerts.add(const SmartAlert(
        id: 'neglect_clear',
        title: 'Balanced Routine',
        message: 'Great job! Every subject has been studied within the last 2 days.',
        severity: AlertSeverity.success,
      ));
    } else {
      alerts.add(const SmartAlert(
        id: 'no_sessions',
        title: 'Get Started',
        message: 'Log your first study session to unlock subject & consistency alerts.',
        severity: AlertSeverity.info,
      ));
    }

    // 2. Weekly target shortfall / completion alert.
    if (metrics.remainingHours > 0.05) {
      final formatted = StudyDateUtils.formatHours(metrics.remainingHours);
      final unit = formatted == '1' ? 'hour' : 'hours';
      alerts.add(SmartAlert(
        id: 'weekly_shortfall',
        title: 'Weekly Target Gap',
        message: 'You’re $formatted $unit short of this week’s target.',
        severity: AlertSeverity.warning,
      ));
    } else {
      alerts.add(SmartAlert(
        id: 'weekly_met',
        title: 'Weekly Goal Reached',
        message:
            'Awesome! You studied ${StudyDateUtils.formatHours(metrics.last7DaysHours)} hours and met your ${StudyDateUtils.formatHours(metrics.goalHours)}-hour goal.',
        severity: AlertSeverity.success,
      ));
    }

    // 3. Weakest subject / Exam proximity alert.
    final upcomingExams = data.exams
        .where((e) {
          final diff = StudyDateUtils.daysBetween(today, e.examDate);
          return diff >= 0 && diff <= 7;
        })
        .toList()
      ..sort((a, b) => a.examDate.compareTo(b.examDate));

    if (upcomingExams.isNotEmpty) {
      final soonest = upcomingExams.first;
      final daysLeft = StudyDateUtils.daysBetween(today, soonest.examDate);
      final when = daysLeft == 0 ? 'today' : 'in $daysLeft ${daysLeft == 1 ? 'day' : 'days'}';
      alerts.add(SmartAlert(
        id: 'exam_${soonest.id}',
        title: 'Upcoming Exam',
        message: '${soonest.title} (${soonest.subject}) is $when — aim for ${soonest.dailyTargetMinutes}m/day.',
        severity: daysLeft <= 3 ? AlertSeverity.critical : AlertSeverity.info,
        subject: soonest.subject,
      ));
    } else if (metrics.weakestSubject != null && metrics.weakestSubject!.avgConfidence < 3.5) {
      final weak = metrics.weakestSubject!;
      alerts.add(SmartAlert(
        id: 'weakest_${weak.subject.toLowerCase()}',
        title: 'Weakest Subject Alert',
        message:
            '${weak.subject} needs focus (avg confidence ${weak.avgConfidence.toStringAsFixed(1)}/5). Schedule a 30m revision sprint.',
        severity: AlertSeverity.info,
        subject: weak.subject,
      ));
    }

    return alerts;
  }

  /// Spaced repetition queue driven by confidence rating.
  static List<RevisionItem> computeRevisionQueue(
    List<StudySession> sessions, {
    String? todayIso,
  }) {
    final today = todayIso ?? StudyDateUtils.todayIso();
    final sorted = sortNewestFirst(sessions);
    final latestPerSubject = <String, StudySession>{};

    for (final s in sorted) {
      final key = s.subject.trim().toLowerCase();
      latestPerSubject.putIfAbsent(key, () => s);
    }

    final items = <RevisionItem>[];
    for (final s in latestPerSubject.values) {
      final interval = switch (s.confidence) {
        <= 2 => 1,
        3 => 3,
        4 => 5,
        _ => 7,
      };
      final dueDate = StudyDateUtils.addDays(s.date, interval);
      final daysUntil = StudyDateUtils.daysBetween(today, dueDate);
      items.add(RevisionItem(
        subject: s.subject,
        topic: s.topic.isEmpty ? 'General Revision' : s.topic,
        lastConfidence: s.confidence,
        lastStudiedDate: s.date,
        dueDate: dueDate,
        daysUntilDue: daysUntil,
      ));
    }

    items.sort((a, b) {
      final dueCmp = a.daysUntilDue.compareTo(b.daysUntilDue);
      if (dueCmp != 0) return dueCmp;
      return a.lastConfidence.compareTo(b.lastConfidence);
    });
    return items;
  }

  /// Zero-API-key deterministic Study Coach.
  static CoachPlan computeLocalCoach(
    DashboardMetrics metrics,
    List<RevisionItem> queue,
    List<ExamTarget> exams, {
    String? todayIso,
  }) {
    final today = todayIso ?? StudyDateUtils.todayIso();
    final neglected = metrics.subjectStats
        .where((s) => s.daysSinceStudied >= 3)
        .toList()
      ..sort((a, b) => b.daysSinceStudied.compareTo(a.daysSinceStudied));

    var recSubject = 'Maths';
    var recMinutes = 35;
    var headline = 'Start a focused 35-minute sprint to build momentum.';

    if (neglected.isNotEmpty) {
      final top = neglected.first;
      recSubject = top.subject;
      recMinutes = top.avgConfidence <= 2.5 ? 45 : 30;
      headline =
          'Do ${recMinutes}m of ${top.subject} next — neglected for ${top.daysSinceStudied} days (confidence ${top.avgConfidence.toStringAsFixed(1)}/5).';
    } else if (queue.isNotEmpty && queue.first.daysUntilDue <= 0) {
      final due = queue.first;
      recSubject = due.subject;
      recMinutes = due.lastConfidence <= 2 ? 40 : 30;
      headline =
          'Spaced repetition due for ${due.subject} (${due.topic}) — lock in ${recMinutes}m before memory decays.';
    } else if (metrics.weakestSubject != null) {
      final weak = metrics.weakestSubject!;
      recSubject = weak.subject;
      recMinutes = 35;
      headline =
          'Boost your weakest subject: ${weak.subject} (avg confidence ${weak.avgConfidence.toStringAsFixed(1)}/5).';
    }

    final tips = <String>[];
    if (metrics.remainingHours > 0) {
      final dailyNeededMins = ((metrics.remainingHours * 60) / 3).ceil().clamp(20, 180);
      tips.add(
          'You need ${StudyDateUtils.formatHours(metrics.remainingHours)} more hours this week — ~${dailyNeededMins}m/day over the next 3 sessions closes the gap.');
    } else {
      tips.add('Weekly goal complete! Shift extra time to low-confidence Weak Concepts.');
    }

    final soonExams = exams
        .where((e) => StudyDateUtils.daysBetween(today, e.examDate) >= 0)
        .toList()
      ..sort((a, b) => a.examDate.compareTo(b.examDate));
    if (soonExams.isNotEmpty) {
      final next = soonExams.first;
      final d = StudyDateUtils.daysBetween(today, next.examDate);
      tips.add('${next.title} is in $d days — reserve ${next.dailyTargetMinutes}m/day for ${next.subject}.');
    }

    if (metrics.avgFocusIntegrity < 90) {
      tips.add(
          'Your average Focus Integrity is ${metrics.avgFocusIntegrity}%. Enable Focus Lock in the Timer tab to block distractions.');
    } else {
      tips.add('Focus Integrity is strong (${metrics.avgFocusIntegrity}%). Keep Regain Shield active during deep work.');
    }

    return CoachPlan(
      headline: headline,
      recommendedSubject: recSubject,
      recommendedMinutes: recMinutes,
      tips: tips,
    );
  }
}
