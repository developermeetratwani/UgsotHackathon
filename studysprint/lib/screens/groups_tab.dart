import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/focus_guard.dart';
import '../state/study_state.dart';
import '../widgets/brand_logo.dart';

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
                              final text =
                                  'Join my StudySprint group "${group.name}" (Code: ${group.code}): $invite';
                              FocusGuardPlatform.shareText(
                                text: text,
                                title: 'Join ${group.name} on StudySprint',
                                preferWhatsApp: true,
                              );
                            },
                            icon: const Icon(Icons.chat_bubble_outline, size: 17),
                            label: const Text('WhatsApp'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final text =
                                  'Join my StudySprint group "${group.name}" (Code: ${group.code}): $invite';
                              final shared = await FocusGuardPlatform.shareText(
                                text: text,
                                title: 'Join ${group.name} on StudySprint',
                              );
                              if (!shared && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Copied invite link: $invite')),
                                );
                              }
                            },
                            icon: const Icon(Icons.share, size: 17),
                            label: const Text('Share'),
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
                      backgroundColor: AppTheme.surfaceHigh,
                      color: AppTheme.brandLime,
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

          // 2. Live Study Room Podium & Leaderboard
          Card(
            color: AppTheme.surfaceDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: AppTheme.lineBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.leaderboard, color: AppTheme.brandLime),
                          SizedBox(width: 8),
                          Text(
                            'Group Leaderboard',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.mossyTint,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppTheme.limeBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.brandLime,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${ranked.where((m) => m.isFocusingNow).length} studying now',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.brandLime,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: s.syncMeToGroup,
                        icon: const Icon(Icons.sync, size: 17),
                        label: const Text('Update Rank'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ranked by study time, quiz score & daily streak',
                    style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                  ),
                  if (ranked.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _StudyRoomPodium(topMembers: ranked.take(3).toList()),
                  ],
                  const SizedBox(height: 12),
                  ...ranked.asMap().entries.map((entry) {
                    final rank = entry.key + 1;
                    final m = entry.value;
                    final isMe = m.id == s.workspaceId || m.name == s.data.profile.name;
                    final medalColor = rank == 1
                        ? AppTheme.starGold
                        : rank == 2
                            ? AppTheme.crispWhite
                            : rank == 3
                                ? AppTheme.brandLime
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
                          isMe
                              ? UserAvatar(
                                  name: m.name,
                                  avatarData: s.data.profile.avatarData,
                                  size: 34,
                                )
                              : CircleAvatar(
                                  radius: 17,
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
                  ...group.messages.reversed.take(8).map((msg) {
                    final mine = msg.author == s.data.profile.name;
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 420),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: mine ? AppTheme.mossyTint : AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: mine ? AppTheme.limeBorder : AppTheme.lineBorder,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${msg.author} · ${msg.timestamp}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: mine ? AppTheme.brandLime : AppTheme.mutedInk,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              msg.text,
                              style: const TextStyle(fontSize: 13, color: AppTheme.crispWhite),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudyRoomPodium extends StatelessWidget {
  const _StudyRoomPodium({required this.topMembers});

  final List<dynamic> topMembers;

  @override
  Widget build(BuildContext context) {
    Widget slot(dynamic m, int rank, double lift) {
      final hrs = (m.weeklyMinutes / 60.0).toStringAsFixed(1);
      final initial = m.name.isNotEmpty ? m.name[0].toUpperCase() : 'S';
      final isFirst = rank == 1;
      return Expanded(
        child: Padding(
          padding: EdgeInsets.only(top: lift),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: isFirst ? AppTheme.mossyTint : AppTheme.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isFirst ? AppTheme.brandLime : AppTheme.lineBorder,
              ),
            ),
            child: Column(
              children: [
                if (isFirst)
                  const Icon(Icons.emoji_events_rounded,
                      size: 16, color: AppTheme.starGold),
                CircleAvatar(
                  radius: isFirst ? 20 : 17,
                  backgroundColor: isFirst ? AppTheme.brandLime : AppTheme.surfaceHigh,
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: isFirst ? AppTheme.ctaInk : AppTheme.crispWhite,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  m.name.split(' ').first,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isFirst ? AppTheme.brandLime : AppTheme.surfaceHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '#$rank · ${hrs}h',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: isFirst ? AppTheme.ctaInk : AppTheme.brandLime,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final first = topMembers[0];
    final second = topMembers.length > 1 ? topMembers[1] : null;
    final third = topMembers.length > 2 ? topMembers[2] : null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.canvasBlack,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.lineBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (second != null) slot(second, 2, 16) else const Spacer(),
          const SizedBox(width: 8),
          slot(first, 1, 0),
          const SizedBox(width: 8),
          if (third != null) slot(third, 3, 22) else const Spacer(),
        ],
      ),
    );
  }
}
