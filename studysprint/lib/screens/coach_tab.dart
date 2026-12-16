import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../services/focus_guard.dart';
import '../state/study_state.dart';

/// AI Study Coach (Groq + Local Rule Engine), Badges, Read-Only Share Link, and Backend Controls.
class CoachTab extends StatefulWidget {
  const CoachTab({
    super.key,
    required this.state,
    required this.onStartRecommendedSprint,
  });

  final StudyState state;
  final void Function(String subject, int minutes) onStartRecommendedSprint;

  @override
  State<CoachTab> createState() => _CoachTabState();
}

class _CoachTabState extends State<CoachTab> {
  final TextEditingController _questionCtrl = TextEditingController(
    text: 'What should I study today to hit my weekly goal and fix weak subjects?',
  );
  final TextEditingController _aliasCtrl = TextEditingController(text: 'Riya (Sample)');
  final TextEditingController _apiCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _apiCtrl.text = widget.state.effectiveApiUrl;
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    _aliasCtrl.dispose();
    _apiCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmAction({
    required String title,
    required String body,
    required VoidCallback onConfirm,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Confirm')),
        ],
      ),
    );
    if (ok == true) onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final coach = s.localCoach;
    final badges = s.metrics.badges;

    return SingleChildScrollView(
      key: const PageStorageKey<String>('coach_scroll'),
      primary: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Instant Local Rule-Based Study Coach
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
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                      const Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Icon(Icons.auto_awesome, color: AppTheme.deepOrange),
                          Text(
                            'Highest-ROI Next Step',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      FilledButton(
                        onPressed: () => widget.onStartRecommendedSprint(
                          coach.recommendedSubject,
                          coach.recommendedMinutes,
                        ),
                        child: Text('Start ${coach.recommendedMinutes}m ${coach.recommendedSubject}'),
                      ),
                    ],
                  ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    coach.headline,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ...coach.tips.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $t', style: const TextStyle(fontSize: 13)),
                      )),
                ],
              ),
            ),
            ),
          ),
          const SizedBox(height: 14),

          // 2. Interactive AI Coach (Groq backend when configured + local fallback)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Ask StudySprint AI Coach',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      Chip(
                        label: Text(
                          s.aiCoachSource == 'groq' ? 'Groq Llama Live' : 'Local Coach Engine',
                        ),
                        backgroundColor: AppTheme.softPeach,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _questionCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Ask about your schedule, weak subjects, or revision plan',
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: s.askingCoach
                        ? null
                        : () => s.askStudyCoach(_questionCtrl.text.trim()),
                    icon: s.askingCoach
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.ctaInk),
                          )
                        : const Icon(Icons.psychology_outlined),
                    label: Text(s.askingCoach ? 'Thinking...' : 'Generate Personalized Plan'),
                  ),
                  if (s.aiCoachReply != null) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      container: true,
                      liveRegion: true,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.canvasBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.cardBorder),
                        ),
                        child: Text(s.aiCoachReply!, style: const TextStyle(height: 1.45)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 3. Mastery Badges
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Study Streak & Mastery Badges (${s.data.focusCoins} Focus Coins)',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final scale = MediaQuery.textScalerOf(context).scale(1.0);
                      final singleCol = constraints.maxWidth < 340 || scale >= 1.6;
                      final badgeW = singleCol
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 10) / 2;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: badges.map((b) {
                          return MergeSemantics(
                            child: Container(
                              width: badgeW,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: b.unlocked ? AppTheme.softPeach : AppTheme.canvasBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: b.unlocked ? AppTheme.primaryOrange : AppTheme.cardBorder,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    b.unlocked ? Icons.emoji_events : Icons.lock_outline,
                                    color: b.unlocked ? AppTheme.deepOrange : AppTheme.mutedInk,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(b.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700, fontSize: 13)),
                                  const SizedBox(height: 2),
                                  Text(
                                    b.subtitle,
                                    style: const TextStyle(
                                        fontSize: 11, color: AppTheme.mutedInk),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 4. Read-Only Buddy / Mentor Share Link
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Read-Only Mentor / Buddy Share Link',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Creates an anonymous read-only snapshot on the backend (sample alias only).',
                    style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _aliasCtrl,
                          decoration: const InputDecoration(labelText: 'Display Alias (Fictional)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: s.generatingShare
                            ? null
                            : () async {
                                final url = await s.generateShareLink(_aliasCtrl.text);
                                if (url == null && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Start backend server to generate share URLs.'),
                                    ),
                                  );
                                }
                              },
                        child: const Text('Create Link'),
                      ),
                    ],
                  ),
                  if (s.shareUrl != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            s.shareUrl!,
                            style: const TextStyle(
                              color: AppTheme.deepOrange,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copy share URL',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: s.shareUrl!));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Copied read-only share link!')),
                            );
                          },
                          icon: const Icon(Icons.copy),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 5. Backend Connection, Workspace & Demo Data Controls
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Backend Sync & Demo Controls',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Status: ${s.backendOnline ? "Connected" : "Offline Browser Mode"} · Engine: ${s.storageEngine}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          'Workspace ID: ${s.workspaceId}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.deepOrange,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: s.workspaceId));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Copied Workspace ID: ${s.workspaceId}')),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 16),
                        label: const Text('Copy ID'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _apiCtrl,
                          decoration: const InputDecoration(labelText: 'Backend API Base URL'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => s.setCustomApiUrl(_apiCtrl.text),
                        child: const Text('Reconnect'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final prompted = await FocusGuardPlatform.promptPwaInstall();
                          if (!prompted && context.mounted) {
                            await showDialog<void>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Install StudySprint on Phone'),
                                content: const Text(
                                  'Browsers only enable direct "Install App" on HTTPS or http://localhost.\n\n'
                                  '• On Android (LAN IP): Tap Chrome ⋮ menu → "Add to Home screen" (or connect USB + run "adb reverse tcp:4000 tcp:4000" and open http://localhost:4000 for full PWA install).\n'
                                  '• On iPhone Safari: Tap Share (↑) → "Add to Home Screen".\n'
                                  '• Native Android Blocker APK: Run "flutter build apk --release".',
                                ),
                                actions: [
                                  FilledButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child: const Text('Got it'),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.install_mobile),
                        label: const Text('Install App'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _confirmAction(
                          title: 'Reset to Sample Data?',
                          body: 'Restores Riya’s fictional sample sessions, syllabus, and exams.',
                          onConfirm: s.resetToSampleData,
                        ),
                        icon: const Icon(Icons.restore),
                        label: const Text('Reset Sample Data'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: AppTheme.danger),
                        onPressed: () => _confirmAction(
                          title: 'Clear All Study Data?',
                          body: 'Removes all saved sessions, syllabus items, and exams from this browser.',
                          onConfirm: s.clearAllData,
                        ),
                        icon: const Icon(Icons.delete_sweep),
                        label: const Text('Clear All Data'),
                      ),
                    ],
                  ),
                  if (s.apiLogs.isNotEmpty) ...[
                    const Divider(height: 22),
                    const Text(
                      'Recent Backend API Calls',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    ...s.apiLogs.take(6).map((log) => Text(
                          '[${log.timestamp}] ${log.method} ${log.path} → ${log.statusCode} (${log.note})',
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
                        )),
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
