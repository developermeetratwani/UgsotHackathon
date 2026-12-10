import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../state/study_state.dart';

/// Study Groups with shareable friend invite link, live study check-ins, and Group Leaderboard.
class GroupsTab extends StatefulWidget {
  const GroupsTab({super.key, required this.state});

  final StudyState state;

  @override
  State<GroupsTab> createState() => _GroupsTabState();
}

class _GroupsTabState extends State<GroupsTab> {
  final TextEditingController _msgCtrl = TextEditingController();
  final TextEditingController _joinCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    _joinCtrl.dispose();
    super.dispose();
  }

  String _inviteUrl(String code) {
    if (kIsWeb) {
      final base = Uri.base.replace(queryParameters: <String, String>{'group': code});
      return base.toString();
    }
    return '${widget.state.effectiveApiUrl}/?group=$code';
  }

  Future<void> _showCreateGroupDialog() async {
    final nameCtrl = TextEditingController();
    final minsCtrl = TextEditingController(text: '1200');
    String? error;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create Study Group'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(error!, style: const TextStyle(color: AppTheme.danger)),
                ),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Group Name *',
                  hintText: 'e.g. JEE Night Owls',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: minsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Combined Weekly Target (mins)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().length < 3) {
                  setDialogState(() => error = 'Enter at least 3 characters.');
                  return;
                }
                final target = int.tryParse(minsCtrl.text.trim()) ?? 900;
                Navigator.of(ctx).pop();
                final code = await widget.state.createStudyGroup(nameCtrl.text, target);
                if (code != null && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Group created! Invite code: $code')),
                  );
                }
              },
              child: const Text('Create Group'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final group = s.activeGroup;
    if (group == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final ranked = group.rankedMembers;
    final groupPct = group.targetWeeklyMinutes == 0
        ? 0.0
        : (group.totalGroupMinutes / group.targetWeeklyMinutes).clamp(0.0, 1.0);
    final invite = _inviteUrl(group.code);

    return SingleChildScrollView(
      key: const PageStorageKey<String>('groups_scroll'),
      primary: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Group Banner & Invite Friends Link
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
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.name,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Code: ${group.code} · ${ranked.length} members · ${group.totalGroupMinutes}m combined this week',
                            style: const TextStyle(fontSize: 12.5, color: AppTheme.mutedInk),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          FilledButton.icon(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: invite));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Copied friend invite link: $invite')),
                              );
                            },
                            icon: const Icon(Icons.share, size: 17),
                            label: const Text('Copy Invite Link'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _showCreateGroupDialog,
                            icon: const Icon(Icons.group_add, size: 17),
                            label: const Text('New Group'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: groupPct,
                      minHeight: 10,
                      backgroundColor: AppTheme.white,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _joinCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Join Friend’s Group Code',
                            hintText: 'e.g. SS-10CBSE',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: s.groupBusy
                            ? null
                            : () async {
                                final ok = await s.joinStudyGroup(_joinCtrl.text);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ok
                                            ? 'Joined group ${_joinCtrl.text.trim().toUpperCase()}!'
                                            : 'Group code not found on server.',
                                      ),
                                    ),
                                  );
                                }
                              },
                        child: const Text('Join'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ),
          ),
          const SizedBox(height: 14),

          // 2. Live Leaderboard
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.leaderboard, color: AppTheme.deepOrange),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Group Leaderboard',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: s.syncMeToGroup,
                        icon: const Icon(Icons.sync, size: 17),
                        label: const Text('Sync My Stats'),
                      ),
                    ],
                  ),
                  const Text(
                    'Score = Study Minutes + (Quiz Avg × 2) + (Streak × 15)',
                    style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                  ),
                  const SizedBox(height: 10),
                  ...ranked.asMap().entries.map((entry) {
                    final rank = entry.key + 1;
                    final m = entry.value;
                    final isMe = m.id == s.workspaceId || m.name == s.data.profile.name;
                    final medalColor = rank == 1
                        ? AppTheme.warning
                        : rank == 2
                            ? AppTheme.mutedInk
                            : rank == 3
                                ? AppTheme.heroDarkOrange
                                : AppTheme.mutedInk;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMe ? AppTheme.softPeach : AppTheme.canvasBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isMe ? AppTheme.primaryOrange : AppTheme.cardBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: medalColor.withValues(alpha: 0.14),
                            child: Text(
                              '#$rank',
                              style: TextStyle(
                                color: medalColor,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      isMe ? '${m.name} (You)' : m.name,
                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                    ),
                                    if (m.isFocusingNow)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.success.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          'Studying Now',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.success,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                Text(
                                  '${m.studentClass} · ${m.boardOrExam} · ${m.weeklyMinutes}m · Quiz ${m.quizAvgPercent}% · ${m.streakDays}d streak',
                                  style: const TextStyle(fontSize: 11.5, color: AppTheme.mutedInk),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${m.points} pts',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppTheme.deepOrange,
                            ),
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

          // 3. Study Together Room Check-ins
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Study Together Check-ins',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      'Starting 25m Pomodoro!',
                      'Just passed a Topic Quiz!',
                      'Who is revising Science?',
                    ].map((quick) {
                      return ActionChip(
                        label: Text(quick),
                        onPressed: () => s.sendGroupMessage(quick),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Group Check-in Message',
                            hintText: 'Share a study update with your group...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () {
                          s.sendGroupMessage(_msgCtrl.text);
                          _msgCtrl.clear();
                        },
                        child: const Text('Send'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...group.messages.reversed.take(8).map((msg) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text.rich(
                          TextSpan(
                            style: const TextStyle(fontSize: 12.5, color: AppTheme.ink),
                            children: [
                              TextSpan(
                                text: '[${msg.timestamp}] ${msg.author}: ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.deepOrange,
                                ),
                              ),
                              TextSpan(text: msg.text),
                            ],
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
