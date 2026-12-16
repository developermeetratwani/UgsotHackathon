import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/date_utils.dart';
import '../core/validators.dart';
import '../state/study_state.dart';

/// Spaced Repetition Queue, AI Topic Quiz Practice, Exam Countdowns, Syllabus Tree, and Timetable.
class PlanTab extends StatefulWidget {
  const PlanTab({
    super.key,
    required this.state,
    required this.onStartRevision,
    required this.onTakeQuiz,
  });

  final StudyState state;
  final void Function(String subject) onStartRevision;
  final void Function(String subject, String topic) onTakeQuiz;

  @override
  State<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends State<PlanTab> {
  String? _quizSubject;
  final TextEditingController _quizTopicCtrl = TextEditingController();

  StudyState get state => widget.state;

  @override
  void dispose() {
    _quizTopicCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddExamDialog(BuildContext context) async {
    final subjectCtrl = TextEditingController(text: state.knownSubjects.first);
    final titleCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: StudyDateUtils.addDays(state.todayIso, 7));
    final minsCtrl = TextEditingController(text: '45');
    String? error;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Exam Countdown'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(error!, style: const TextStyle(color: AppTheme.danger)),
                  ),
                TextField(
                  controller: subjectCtrl,
                  decoration: const InputDecoration(labelText: 'Subject *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Exam Title *',
                    hintText: 'e.g. Science Unit Test',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: dateCtrl,
                  decoration: const InputDecoration(labelText: 'Exam Date (YYYY-MM-DD) *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: minsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Daily Target Minutes *'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final subErr = StudyValidators.validateSubject(subjectCtrl.text);
                final titleErr =
                    titleCtrl.text.trim().isEmpty ? 'Exam title is required.' : null;
                final dateErr = StudyValidators.validateExamDate(
                  dateCtrl.text,
                  todayIso: state.todayIso,
                );
                final minErr = StudyValidators.validateMinutes(minsCtrl.text);
                final err = subErr ?? titleErr ?? dateErr ?? minErr;
                if (err != null) {
                  setDialogState(() => error = err);
                  return;
                }
                Navigator.of(ctx).pop();
                await state.addExam(
                  subject: subjectCtrl.text,
                  title: titleCtrl.text,
                  examDate: dateCtrl.text,
                  dailyTargetMinutes: int.parse(minsCtrl.text.trim()),
                );
              },
              child: const Text('Add Exam'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddChapterDialog(BuildContext context) async {
    final subjectCtrl = TextEditingController(text: state.knownSubjects.first);
    final chapterCtrl = TextEditingController();
    var conf = 3;
    String? error;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Syllabus Chapter'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(error!, style: const TextStyle(color: AppTheme.danger)),
                ),
              TextField(
                controller: subjectCtrl,
                decoration: const InputDecoration(labelText: 'Subject *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: chapterCtrl,
                decoration: const InputDecoration(
                  labelText: 'Chapter / Topic *',
                  hintText: 'e.g. Organic Chemistry',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                value: conf,
                decoration: const InputDecoration(labelText: 'Confidence'),
                items: [1, 2, 3, 4, 5]
                    .map((v) => DropdownMenuItem(value: v, child: Text('$v / 5')))
                    .toList(),
                onChanged: (v) => setDialogState(() => conf = v ?? 3),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final subErr = StudyValidators.validateSubject(subjectCtrl.text);
                final chapErr =
                    chapterCtrl.text.trim().isEmpty ? 'Chapter name is required.' : null;
                if (subErr != null || chapErr != null) {
                  setDialogState(() => error = subErr ?? chapErr);
                  return;
                }
                Navigator.of(ctx).pop();
                await state.addSyllabusTopic(subjectCtrl.text, chapterCtrl.text, conf);
              },
              child: const Text('Add Chapter'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddTimetableDialog(BuildContext context) async {
    var weekday = 1;
    final subjectCtrl = TextEditingController(text: state.knownSubjects.first);
    final minsCtrl = TextEditingController(text: '45');
    String? error;
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Weekly Study Block'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(error!, style: const TextStyle(color: AppTheme.danger)),
                ),
              DropdownButtonFormField<int>(
                value: weekday,
                decoration: const InputDecoration(labelText: 'Day of Week'),
                items: List<DropdownMenuItem<int>>.generate(
                  7,
                  (i) => DropdownMenuItem(value: i + 1, child: Text(days[i])),
                ),
                onChanged: (v) => setDialogState(() => weekday = v ?? 1),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: subjectCtrl,
                decoration: const InputDecoration(labelText: 'Subject *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: minsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Planned Minutes *'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final err = StudyValidators.validateSubject(subjectCtrl.text) ??
                    StudyValidators.validateMinutes(minsCtrl.text);
                if (err != null) {
                  setDialogState(() => error = err);
                  return;
                }
                Navigator.of(ctx).pop();
                await state.addTimetableBlock(
                  weekday,
                  subjectCtrl.text,
                  int.parse(minsCtrl.text.trim()),
                );
              },
              child: const Text('Add Block'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final queue = state.revisionQueue;
    final exams = state.data.exams;
    final syllabus = state.data.syllabus;
    final completedCount = syllabus.where((s) => s.completed).length;
    final syllabusPct = syllabus.isEmpty ? 0 : ((completedCount / syllabus.length) * 100).round();

    final Map<String, int> plannedBySubject = <String, int>{};
    for (final b in state.data.timetable) {
      final k = b.subject.trim();
      plannedBySubject[k] = (plannedBySubject[k] ?? 0) + b.plannedMinutes;
    }
    final Map<String, int> actualBySubject = <String, int>{};
    for (final st in state.metrics.subjectStats) {
      actualBySubject[st.subject] = st.last7DaysMinutes;
    }
    final allPlanSubjects = <String>{...plannedBySubject.keys, ...actualBySubject.keys}.toList();
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final subjects = state.knownSubjects;
    final activeQuizSubject =
        (_quizSubject != null && subjects.contains(_quizSubject)) ? _quizSubject! : subjects.first;
    final profile = state.data.profile;

    return SingleChildScrollView(
      key: const PageStorageKey<String>('plan_scroll'),
      primary: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 0. AI Topic Practice Quiz (tailored to Class & Board / Entrance Exam)
          SizedBox(
            width: double.infinity,
            child: Card(
              color: AppTheme.softPeach,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: AppTheme.warmBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                      const Text(
                        'AI Topic Practice Quiz',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      Chip(
                        label: Text('${profile.studentClass} · ${profile.boardOrExam}'),
                        backgroundColor: AppTheme.surfaceHigh,
                      ),
                    ],
                  ),
                    ),
                  const SizedBox(height: 6),
                  const Text(
                    'Auto-generates curriculum MCQs when you finish a chapter or anytime you want practice.',
                    style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 175,
                        child: DropdownButtonFormField<String>(
                          value: activeQuizSubject,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Subject'),
                          items: subjects
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s, overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _quizSubject = v);
                          },
                        ),
                      ),
                      SizedBox(
                        width: 210,
                        child: TextField(
                          controller: _quizTopicCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Topic (optional)',
                            hintText: 'e.g. Quadratics, Optics',
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => widget.onTakeQuiz(
                          activeQuizSubject,
                          _quizTopicCtrl.text.trim().isEmpty
                              ? activeQuizSubject
                              : _quizTopicCtrl.text.trim(),
                        ),
                        icon: const Icon(Icons.quiz_outlined, size: 18),
                        label: const Text('Start Practice Test'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ),
          ),
          const SizedBox(height: 14),

          // 1. Spaced Repetition Revision Queue
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Spaced Repetition Revision Queue',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Auto-scheduled from confidence: 1–2 (+1d), 3 (+3d), 4 (+5d), 5 (+7d).',
                    style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                  ),
                  const SizedBox(height: 12),
                  if (queue.isEmpty)
                    const Text('Log a study session to generate revision dates.',
                        style: TextStyle(color: AppTheme.mutedInk))
                  else
                    ...queue.map((item) {
                      final dueLabel = item.daysUntilDue < 0
                          ? 'Overdue ${-item.daysUntilDue}d'
                          : item.daysUntilDue == 0
                              ? 'Due Today'
                              : 'In ${item.daysUntilDue}d';
                      final badgeColor = item.daysUntilDue <= 0
                          ? AppTheme.danger
                          : item.daysUntilDue <= 2
                              ? AppTheme.warning
                              : AppTheme.success;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${item.subject} · ${item.topic}',
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    'Last conf ${item.lastConfidence}/5 · Due ${item.dueDate}',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                dueLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: badgeColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => widget.onStartRevision(item.subject),
                              child: const Text('Revise'),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 2. Exam Countdowns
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
                          'Exam Countdowns',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showAddExamDialog(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Exam'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (exams.isEmpty)
                    const Text('No upcoming exams added.', style: TextStyle(color: AppTheme.mutedInk))
                  else
                    ...exams.map((exam) {
                      final daysLeft = StudyDateUtils.daysBetween(state.todayIso, exam.examDate);
                      final badge = daysLeft < 0
                          ? 'Passed'
                          : daysLeft == 0
                              ? 'Today!'
                              : '$daysLeft days left';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.softPeach,
                          child: Text(
                            daysLeft >= 0 ? '${daysLeft}d' : '!',
                            style: const TextStyle(
                              color: AppTheme.deepOrange,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        title: Text('${exam.title} (${exam.subject})',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          '${exam.examDate} · $badge · Target ${exam.dailyTargetMinutes}m/day',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                          onPressed: () => state.deleteExam(exam.id),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 3. Subject -> Chapter Syllabus Tree
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Syllabus Chapter Tracker',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '$completedCount/${syllabus.length} chapters done ($syllabusPct%)',
                              style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showAddChapterDialog(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Chapter'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...syllabus.map((topic) => Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppTheme.cardBorder)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Semantics(
                                  label: 'Mark ${topic.subject} ${topic.chapter} completed',
                                  child: Checkbox(
                                    value: topic.completed,
                                    onChanged: (_) async {
                                      final becomingDone = !topic.completed;
                                      await state.toggleSyllabus(topic.id);
                                      if (becomingDone) {
                                        widget.onTakeQuiz(topic.subject, topic.chapter);
                                      }
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    '${topic.subject} — ${topic.chapter}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      decoration: topic.completed ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => widget.onTakeQuiz(topic.subject, topic.chapter),
                                    icon: const Icon(Icons.quiz_outlined, size: 16),
                                    label: const Text('Quiz'),
                                  ),
                                  Semantics(
                                    label: 'Confidence rating for ${topic.chapter}',
                                    child: DropdownButton<int>(
                                      value: topic.confidence,
                                      underline: const SizedBox.shrink(),
                                      items: [1, 2, 3, 4, 5]
                                          .map((c) => DropdownMenuItem(value: c, child: Text('$c★')))
                                          .toList(),
                                      onChanged: (v) {
                                        if (v != null) state.updateSyllabusConfidence(topic.id, v);
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove ${topic.chapter}',
                                    icon: const Icon(Icons.close, size: 18),
                                    onPressed: () => state.deleteSyllabusTopic(topic.id),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 4. Weekly Study Timetable (Planned vs Actual)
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
                          'Weekly Timetable (Planned vs Actual)',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showAddTimetableDialog(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Block'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: state.data.timetable.map((b) {
                      return Chip(
                        label: Text(
                          '${dayNames[b.weekday - 1]} · ${b.subject} (${b.plannedMinutes}m)',
                        ),
                        onDeleted: () => state.deleteTimetableBlock(b.id),
                      );
                    }).toList(),
                  ),
                  if (allPlanSubjects.isNotEmpty) ...[
                    const Divider(height: 22),
                    const Text(
                      '7-Day Actual vs Planned Minutes',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    ...allPlanSubjects.map((sub) {
                      final planned = plannedBySubject[sub] ?? 0;
                      final actual = actualBySubject[sub] ?? 0;
                      final ratio = planned == 0 ? 1.0 : (actual / planned).clamp(0.0, 1.0);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    sub,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text('${actual}m / ${planned}m planned',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 8,
                                backgroundColor: AppTheme.softPeach,
                                color: actual >= planned && planned > 0
                                    ? AppTheme.success
                                    : AppTheme.primaryOrange,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
