import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../core/date_utils.dart';
import '../services/focus_guard.dart';
import '../state/study_state.dart';
import '../widgets/brand_logo.dart';
import '../widgets/premium_ui.dart';

/// Dedicated Parent Portal: Progress Overview, Razorpay Test Mode Pass, and Reward Goals.
class ParentTab extends StatefulWidget {
  const ParentTab({super.key, required this.state});

  final StudyState state;

  @override
  State<ParentTab> createState() => _ParentTabState();
}

class _ParentTabState extends State<ParentTab> {
  final TextEditingController _rewardCtrl = TextEditingController();
  bool _payBusy = false;

  @override
  void initState() {
    super.initState();
    _rewardCtrl.text = widget.state.data.parentPortal.rewardGoal;
  }

  @override
  void dispose() {
    _rewardCtrl.dispose();
    super.dispose();
  }

  Future<void> _payParentPass(int amountInr) async {
    setState(() => _payBusy = true);
    final order = await widget.state.startFocusPledgeOrder(
      amountInr: amountInr,
      goalText: 'Parent & AI Tutor Pass for ${widget.state.data.profile.name}',
    );
    if (!mounted) return;

    if (order.mode == 'razorpay_test' &&
        order.keyId != null &&
        order.orderId != null) {
      await FocusGuardPlatform.openRazorpayCheckout(
        keyId: order.keyId!,
        orderId: order.orderId!,
        amountPaise: order.amountPaise,
        description: 'StudySprint Parent & AI Tutor Pass (Test Mode)',
        onSuccess: (paymentId, signature) async {
          await widget.state.activateParentPass(
            amountInr: amountInr,
            orderId: order.orderId!,
            paymentId: paymentId,
            signature: signature,
          );
          if (mounted) {
            setState(() => _payBusy = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Parent Pass activated via Razorpay Test Mode!')),
            );
          }
        },
        onError: (msg) async {
          if (!mounted) return;
          setState(() => _payBusy = false);
          if (msg == 'CANCELLED') {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Payment cancelled.')),
            );
            return;
          }
          await _showSandboxConfirm(amountInr, order.orderId ?? 'order_parent_test');
        },
      );
      return;
    }

    setState(() => _payBusy = false);
    await _showSandboxConfirm(amountInr, order.orderId ?? 'order_parent_test');
  }

  Future<void> _showSandboxConfirm(int amountInr, String orderId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Parent Pass Checkout (Test Mode)'),
        content: Text(
          'Activate StudySprint Parent Overview Pass for ₹$amountInr?\n\n'
          'Order ID: $orderId\n'
          'Sandbox Test Mode — zero real money is charged.\n\n'
          'Unlocks full topic quiz breakdown, reward milestone tracker, and shareable weekly parent report.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Complete Test Payment'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.state.activateParentPass(
        amountInr: amountInr,
        orderId: orderId,
        paymentId: 'pay_parent_${DateTime.now().millisecondsSinceEpoch}',
        signature: 'sandbox_verified',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Parent Pass unlocked! Full progress overview ready.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final p = s.data.profile;
    final m = s.metrics;
    final portal = s.data.parentPortal;
    final quizzes = s.data.quizAttempts;
    final rewardEarned = m.progressRatio >= 1.0 && m.avgQuizPercent >= 75;

    return SingleChildScrollView(
      key: const PageStorageKey<String>('parent_scroll'),
      primary: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Parent Header & Subscription Status
          GlassCard(
            featured: true,
            borderRadius: 22,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                UserAvatar(
                  name: p.name,
                  avatarData: p.avatarData,
                  size: 48,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Parent Progress Portal',
                            style: TextStyle(
                              color: AppTheme.crispWhite,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: portal.passActive ? AppTheme.brandLime : AppTheme.crispWhite,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              portal.passActive ? 'PASS ACTIVE' : 'PREVIEW',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.ctaInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${p.name} · ${p.studentClass} · ${p.boardOrExam}',
                        style: const TextStyle(
                          color: AppTheme.brandLime,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                GoalRadialRing(
                  ratio: m.progressRatio,
                  label: '${(m.progressRatio * 100).round()}%',
                  size: 56,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Payment / Plan Activation Card (Razorpay Test Mode)
          if (!portal.passActive)
            Card(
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
                    const Row(
                      children: [
                        Icon(Icons.verified_user, color: AppTheme.deepOrange),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Unlock Full Parent Insights & Reward Controls',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Unlock topic test scorecards, weekly reward goals, and shareable summaries.',
                      style: TextStyle(fontSize: 12.5, color: AppTheme.mutedInk),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: _payBusy ? null : () => _payParentPass(199),
                          icon: const Icon(Icons.lock_open),
                          label: const Text('Pay ₹199 / Month (Test)'),
                        ),
                        OutlinedButton(
                          onPressed: _payBusy ? null : () => _payParentPass(499),
                          child: const Text('Pay ₹499 / Term (Test)'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppTheme.success),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${portal.planName} active (₹${portal.amountInr} Test Mode · Payment ${portal.paymentId ?? "Verified"})',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),

          // 3. Key Parent Overview Snapshot (Always visible for transparency)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Weekly Student Snapshot',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final scale = MediaQuery.textScalerOf(context).scale(1.0);
                      final singleCol = constraints.maxWidth < 340 || scale >= 1.6;
                      final tileW = singleCol
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          _ParentMetricTile(
                            width: tileW,
                            title: 'Hours (7 Days)',
                            value:
                                '${StudyDateUtils.formatHours(m.last7DaysHours)} / ${StudyDateUtils.formatHours(m.goalHours)}h',
                          ),
                          _ParentMetricTile(
                            width: tileW,
                            title: 'Topic Quiz Avg',
                            value: quizzes.isEmpty
                                ? 'No tests'
                                : '${m.avgQuizPercent}% (${quizzes.length})',
                          ),
                          _ParentMetricTile(
                            width: tileW,
                            title: 'Focus Integrity',
                            value: '${m.avgFocusIntegrity}% (${s.data.minutesReclaimed}m saved)',
                          ),
                          _ParentMetricTile(
                            width: tileW,
                            title: 'Weakest Subject',
                            value: m.weakestSubject?.subject ?? 'None',
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text('Attention Needed:', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  ...s.alerts.take(2).map((a) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• ${a.message}', style: const TextStyle(fontSize: 13)),
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 4. Topic Quiz Mastery & Parent Reward Tracker (Full detail once paid, locked preview otherwise)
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
                          'Topic Test Scorecards & Reward Milestone',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (portal.passActive)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                final report =
                                    'StudySprint Report — ${p.name} (${p.studentClass} ${p.boardOrExam})\n'
                                    '7 Days: ${StudyDateUtils.formatHours(m.last7DaysHours)}/${StudyDateUtils.formatHours(m.goalHours)}h\n'
                                    'Quiz Avg: ${m.avgQuizPercent}% (${quizzes.length} tests)\n'
                                    'Weakest: ${m.weakestSubject?.subject ?? "None"}';
                                FocusGuardPlatform.shareText(
                                  text: report,
                                  title: 'StudySprint Parent Report',
                                  preferWhatsApp: true,
                                );
                              },
                              icon: const Icon(Icons.chat_bubble_outline, size: 16),
                              label: const Text('WhatsApp'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                final report =
                                    'StudySprint Parent Report — ${p.name} (${p.studentClass} ${p.boardOrExam})\n'
                                    'Last 7 Days: ${StudyDateUtils.formatHours(m.last7DaysHours)}/${StudyDateUtils.formatHours(m.goalHours)}h\n'
                                    'Quiz Average: ${m.avgQuizPercent}% across ${quizzes.length} tests\n'
                                    'Weakest Subject: ${m.weakestSubject?.subject ?? "None"}\n'
                                    'Focus Integrity: ${m.avgFocusIntegrity}%';
                                Clipboard.setData(ClipboardData(text: report));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Copied Parent Weekly Report!')),
                                );
                              },
                              icon: const Icon(Icons.copy, size: 16),
                              label: const Text('Copy'),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (!portal.passActive)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.canvasBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.cardBorder),
                      ),
                      child: const Text(
                        'Activate the Parent Pass above (Test Mode) to view individual topic quiz breakdowns and set reward milestones.',
                        style: TextStyle(color: AppTheme.mutedInk),
                      ),
                    )
                  else ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _rewardCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Parent Reward Goal',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => s.updateParentRewardGoal(_rewardCtrl.text),
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Chip(
                      backgroundColor: rewardEarned
                          ? AppTheme.success.withValues(alpha: 0.14)
                          : AppTheme.softPeach,
                      label: Text(
                        rewardEarned
                            ? 'Reward Unlocked! Goal & 75%+ quiz avg achieved.'
                            : 'In Progress: needs 100% weekly hours + 75% quiz average.',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: rewardEarned ? AppTheme.success : AppTheme.deepOrange,
                        ),
                      ),
                    ),
                    const Divider(height: 22),
                    if (quizzes.isEmpty)
                      const Text('No topic quizzes completed yet.',
                          style: TextStyle(color: AppTheme.mutedInk))
                    else
                      ...quizzes.map((q) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: AppTheme.softPeach,
                              child: Text(
                                '${q.percent}%',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.deepOrange,
                                ),
                              ),
                            ),
                            title: Text('${q.subject} · ${q.topic}',
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(
                              '${q.score}/${q.total} correct · ${q.studentClass} ${q.boardOrExam} · ${q.date}',
                            ),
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

class _ParentMetricTile extends StatelessWidget {
  const _ParentMetricTile({
    required this.width,
    required this.title,
    required this.value,
  });

  final double width;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        width: width,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.softPeach,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.warmBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 11.5, color: AppTheme.mutedInk)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
