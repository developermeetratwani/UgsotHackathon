import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/date_utils.dart';
import '../core/validators.dart';
import '../services/analytics_engine.dart';
import '../services/focus_guard.dart';
import '../state/study_state.dart';
import '../widgets/charts.dart';
import '../widgets/rega_mascot.dart';

class OverviewTab extends StatelessWidget {
  const OverviewTab({
    super.key,
    required this.state,
    required this.onOpenAddSession,
    required this.onStartFocusForSubject,
    required this.onOpenProfile,
    required this.onTakeQuiz,
    this.onOpenAuth,
    this.onOpenAuthMode,
  });

  final StudyState state;
  final VoidCallback onOpenAddSession;
  final void Function(String subject) onStartFocusForSubject;
  final VoidCallback onOpenProfile;
  final void Function(String subject, String topic) onTakeQuiz;
  final VoidCallback? onOpenAuth;
  final void Function(bool signUp)? onOpenAuthMode;

  Future<void> _showEditGoalDialog(BuildContext context) async {
    final ctrl = TextEditingController(
      text: StudyDateUtils.formatHours(state.data.weeklyGoalHours),
    );
    String? error;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Set Weekly Study Goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Target Hours / Week',
                  hintText: 'e.g. 10',
                  errorText: error,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['6', '10', '14', '20'].map((h) {
                  return ActionChip(
                    label: Text('${h}h'),
                    onPressed: () => setDialogState(() {
                      ctrl.text = h;
                      error = null;
                    }),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final err = StudyValidators.validateWeeklyGoalHours(ctrl.text);
                if (err != null) {
                  setDialogState(() => error = err);
                  return;
                }
                final parsed = double.parse(ctrl.text.trim());
                Navigator.of(ctx).pop();
                await state.updateWeeklyGoal(parsed);
              },
              child: const Text('Save Goal'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = state.metrics;
    final alerts = state.alerts;
    final weak = m.weakestSubject;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 880;
        final isMedium = constraints.maxWidth >= 560;
        final kpiColumns = isWide ? 4 : 2;
        final innerWidth = (constraints.maxWidth - 32).clamp(240.0, 2000.0);
        final cardWidth = (innerWidth - (kpiColumns - 1) * 12) / kpiColumns;

        return SingleChildScrollView(
          key: const PageStorageKey<String>('overview_scroll'),
          primary: false,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!state.data.profile.isLoggedIn && (onOpenAuth != null || onOpenAuthMode != null)) ...[
                Card(
                  margin: EdgeInsets.zero,
                  color: AppTheme.softPeach,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppTheme.warmBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: (constraints.maxWidth - 64).clamp(200.0, 520.0),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.person_pin_outlined, color: AppTheme.deepOrange),
                              SizedBox(width: 8),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Guest Demo Mode · Zero Login Wall',
                                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                                    ),
                                    Text(
                                      'Sign In or Sign Up to save your Class, Board/Exam & cloud progress.',
                                      style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: () =>
                                  onOpenAuthMode != null ? onOpenAuthMode!(false) : onOpenAuth?.call(),
                              child: const Text('Sign In'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  onOpenAuthMode != null ? onOpenAuthMode!(true) : onOpenAuth?.call(),
                              child: const Text('Sign Up'),
                            ),
                            if (FocusGuardPlatform.isWebPlatform)
                              OutlinedButton.icon(
                                onPressed: FocusGuardPlatform.downloadAndroidApk,
                                icon: const Icon(Icons.android, size: 17, color: AppTheme.success),
                                label: const Text('Download APK'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              // Action Hero Header (Regain Aurora Dark Green + Lime)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF174506), AppTheme.forestDark, Color(0xFF0A1208)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.limeBorder),
                ),
                child: Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const RegaMascot(pose: RegaPose.hero, size: 54),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Weekly Study Pulse',
                                style: TextStyle(
                                  color: AppTheme.crispWhite,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${state.data.profile.name} · ${state.data.profile.studentClass} · ${state.data.profile.boardOrExam}',
                                style: const TextStyle(
                                  color: AppTheme.regainLime,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Last 7 days: ${StudyDateUtils.formatHours(m.last7DaysHours)}h of ${StudyDateUtils.formatHours(m.goalHours)}h · Quiz Avg ${m.avgQuizPercent}% · ${state.data.blocksTriggeredToday} blocks today',
                                style: const TextStyle(
                                  color: AppTheme.crispWhite,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: onOpenAddSession,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.crispWhite,
                            foregroundColor: AppTheme.ctaInk,
                          ),
                          icon: const Icon(Icons.add),
                          label: const Text('Log Session'),
                        ),
                        OutlinedButton.icon(
                          onPressed: onOpenProfile,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.crispWhite,
                            side: const BorderSide(color: AppTheme.limeBorder),
                          ),
                          icon: const Icon(Icons.school_outlined, size: 18),
                          label: const Text('Class / Exam'),
                        ),
                        if (onOpenAuth != null)
                          OutlinedButton.icon(
                            onPressed: onOpenAuth,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.crispWhite,
                              side: const BorderSide(color: AppTheme.limeBorder),
                            ),
                            icon: Icon(
                              state.data.profile.isLoggedIn
                                  ? Icons.verified_user_outlined
                                  : Icons.login,
                              size: 18,
                            ),
                            label: Text(
                              state.data.profile.isLoggedIn
                                  ? '${state.data.profile.role} Account'
                                  : 'Login / Sign Up',
                            ),
                          ),
                        if (weak != null)
                          OutlinedButton.icon(
                            onPressed: () => onTakeQuiz(weak.subject, weak.subject),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.regainLime,
                              side: const BorderSide(color: AppTheme.limeBorder),
                            ),
                            icon: const Icon(Icons.quiz_outlined, size: 18),
                            label: Text('Quiz ${weak.subject}'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // F6 Smart Alerts
              Semantics(
                header: true,
                child: const Text(
                  'Smart Alerts',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 8),
              ...alerts.map((alert) => _AlertTile(
                    alert: alert,
                    onAction: alert.subject != null
                        ? () => onStartFocusForSubject(alert.subject!)
                        : null,
                  )),
              const SizedBox(height: 10),

              // F5 Key Totals (KPI Grid)
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _KpiCard(
                    width: cardWidth,
                    label: 'Last 7 Days',
                    value: '${StudyDateUtils.formatHours(m.last7DaysHours)} hrs',
                    subtext: StudyDateUtils.formatMinutesCompact(m.last7DaysMinutes),
                    icon: Icons.schedule,
                    accent: AppTheme.primaryOrange,
                  ),
                  _KpiCard(
                    width: cardWidth,
                    label: 'Weekly Goal',
                    value: '${StudyDateUtils.formatHours(m.goalHours)} hrs',
                    subtext: m.remainingHours > 0
                        ? '${StudyDateUtils.formatHours(m.remainingHours)}h left'
                        : 'Target met!',
                    icon: Icons.flag_outlined,
                    accent: AppTheme.deepOrange,
                    onTap: () => _showEditGoalDialog(context),
                  ),
                  _KpiCard(
                    width: cardWidth,
                    label: 'Weakest Subject',
                    value: weak?.subject ?? 'None yet',
                    subtext: weak != null
                        ? 'Avg ${weak.avgConfidence.toStringAsFixed(1)}/5 (min ${weak.minConfidence})'
                        : 'Log a session',
                    icon: Icons.trending_down,
                    accent: weak != null && weak.avgConfidence < 3.0
                        ? AppTheme.danger
                        : AppTheme.warning,
                  ),
                  _KpiCard(
                    width: cardWidth,
                    label: 'Study Streak',
                    value: '${m.streakDays} ${m.streakDays == 1 ? 'day' : 'days'}',
                    subtext: 'Focus Integrity ${m.avgFocusIntegrity}%',
                    icon: Icons.local_fire_department,
                    accent: AppTheme.success,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // F5 Weekly Goal Progress Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Weekly Study Goal Progress',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _showEditGoalDialog(context),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Edit Goal'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Semantics(
                        label: 'Weekly study goal progress',
                        value: '${(m.progressRatio * 100).round()}%',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: m.progressRatio,
                            minHeight: 14,
                            backgroundColor: AppTheme.softPeach,
                            color: m.progressRatio >= 1.0
                                ? AppTheme.success
                                : AppTheme.primaryOrange,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Text(
                            '${StudyDateUtils.formatHours(m.last7DaysHours)} / ${StudyDateUtils.formatHours(m.goalHours)} hours',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${(m.progressRatio * 100).round()}% completed',
                            style: const TextStyle(
                              color: AppTheme.deepOrange,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Charts Section
              if (isMedium)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: SubjectHoursChart(stats: m.subjectStats)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        children: [
                          DailyStudyChart(points: m.dailyLast7Days, todayIso: state.todayIso),
                          const SizedBox(height: 14),
                          ConfidenceTrendChart(
                            sessions: state.data.sessions,
                            subjects: state.knownSubjects,
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                SubjectHoursChart(stats: m.subjectStats),
                const SizedBox(height: 14),
                DailyStudyChart(points: m.dailyLast7Days, todayIso: state.todayIso),
                const SizedBox(height: 14),
                ConfidenceTrendChart(
                  sessions: state.data.sessions,
                  subjects: state.knownSubjects,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.width,
    required this.label,
    required this.value,
    required this.subtext,
    required this.icon,
    required this.accent,
    this.onTap,
  });

  final double width;
  final String label;
  final String value;
  final String subtext;
  final IconData icon;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 18, color: accent),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedInk,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (onTap != null)
                      const Icon(Icons.edit, size: 14, color: AppTheme.mutedInk),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  value,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtext,
                  style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert, this.onAction});

  final SmartAlert alert;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg, icon) = switch (alert.severity) {
      AlertSeverity.critical => (
          const Color(0xFF281214),
          AppTheme.danger.withValues(alpha: 0.45),
          AppTheme.danger,
          Icons.warning_amber_rounded,
        ),
      AlertSeverity.warning => (
          AppTheme.mossyTint,
          AppTheme.limeBorder,
          AppTheme.regainLime,
          Icons.notifications_active_outlined,
        ),
      AlertSeverity.success => (
          const Color(0xFF13260D),
          AppTheme.regainLime.withValues(alpha: 0.45),
          AppTheme.regainLimeBright,
          Icons.check_circle_outline,
        ),
      AlertSeverity.info => (
          const Color(0xFF231D08),
          AppTheme.warning.withValues(alpha: 0.45),
          AppTheme.warning,
          Icons.lightbulb_outline,
        ),
    };

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: fg, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg),
                ),
                const SizedBox(height: 2),
                Text(
                  alert.message,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          if (onAction != null)
            TextButton(
              onPressed: onAction,
              child: const Text('Revise'),
            ),
        ],
      ),
    );
  }
}
