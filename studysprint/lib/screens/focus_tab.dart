import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../models/study_models.dart';
import '../services/focus_guard.dart';
import '../state/study_state.dart';
import '../widgets/charts.dart';
import '../widgets/rega_mascot.dart';

/// Regain-inspired Focus Timer, App/Shorts Shield, Mind Dump, and Razorpay Test Pledge.
class FocusTab extends StatefulWidget {
  const FocusTab({super.key, required this.state});

  final StudyState state;

  @override
  State<FocusTab> createState() => _FocusTabState();
}

class _FocusTabState extends State<FocusTab> with WidgetsBindingObserver {
  final TextEditingController _mindDumpCtrl = TextEditingController();
  final TextEditingController _customAppCtrl = TextEditingController();
  final TextEditingController _customIdCtrl = TextEditingController();
  int _sprintConfidence = 4;
  bool _androidUsageAccess = false;
  bool _androidOverlayAccess = false;
  bool _androidAccessibility = false;
  bool _pledgeBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAndroidPermissions();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAndroidPermissions();
    }
  }

  Future<void> _checkAndroidPermissions() async {
    final usageOk = await FocusGuardPlatform.hasAndroidUsageAccess();
    final overlayOk = await FocusGuardPlatform.hasAndroidOverlayPermission();
    final accOk = await FocusGuardPlatform.hasAndroidAccessibilityPermission();
    if (!mounted) return;
    setState(() {
      _androidUsageAccess = usageOk;
      _androidOverlayAccess = overlayOk;
      _androidAccessibility = accOk;
    });
    if (!FocusGuardPlatform.isWebPlatform &&
        (accOk || (usageOk && overlayOk)) &&
        !widget.state.alwaysShieldApps) {
      await widget.state.setAlwaysShieldApps(true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Shield ARMED! Instagram & blocked apps are now locked.'),
          ),
        );
      }
    } else if (!FocusGuardPlatform.isWebPlatform && widget.state.alwaysShieldApps) {
      await widget.state.setAlwaysShieldApps(true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mindDumpCtrl.dispose();
    _customAppCtrl.dispose();
    _customIdCtrl.dispose();
    super.dispose();
  }

  String _formatClock(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _showRegainBlockPreview(BlockedAppRule app) async {
    await widget.state.simulateBlockedAttempt(app.id);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: AppTheme.canvasBlack,
        child: AuroraMountainBackdrop(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const RegaMascot(pose: RegaPose.shielding, size: 92),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.mossyTint,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppTheme.limeBorder),
                    ),
                    child: const Text(
                      'MINDFUL PAUSE · STRICT MODE',
                      style: TextStyle(
                        color: AppTheme.regainLime,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${app.appName} is Shielded',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppTheme.crispWhite,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Take a deep breath. You are currently focusing on ${widget.state.timerSubject}.\nOpening ${app.appName} is blocked by StudySprint Focus Shield (+12m reclaimed!).',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppTheme.mutedGray,
                      fontSize: 14.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.crispWhite,
                      foregroundColor: AppTheme.ctaInk,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    ),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Return to StudySprint'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleFocusPledge(int amountInr) async {
    setState(() => _pledgeBusy = true);
    final goalText =
        'Reach ${widget.state.data.weeklyGoalHours.toStringAsFixed(0)}h weekly study goal with <3 distractions';
    final order = await widget.state.startFocusPledgeOrder(
      amountInr: amountInr,
      goalText: goalText,
    );
    if (!mounted) return;

    if (order.mode == 'razorpay_test' &&
        order.keyId != null &&
        order.orderId != null &&
        FocusGuardPlatform.isWebPlatform) {
      FocusGuardPlatform.openRazorpayCheckout(
        keyId: order.keyId!,
        orderId: order.orderId!,
        amountPaise: order.amountPaise,
        description: goalText,
        onSuccess: (paymentId, signature) async {
          await widget.state.activateFocusPledge(
            amountInr: amountInr,
            goalText: goalText,
            orderId: order.orderId!,
            paymentId: paymentId,
            signature: signature,
          );
          if (mounted) {
            setState(() => _pledgeBusy = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Focus Pledge activated in Razorpay Test Mode!')),
            );
          }
        },
        onError: (msg) async {
          // Clean fallback to Sandbox Test Confirmation dialog
          setState(() => _pledgeBusy = false);
          await _showSandboxPledgeConfirm(amountInr, goalText, order.orderId ?? 'order_sandbox');
        },
      );
      return;
    }

    setState(() => _pledgeBusy = false);
    await _showSandboxPledgeConfirm(amountInr, goalText, order.orderId ?? 'order_sandbox');
  }

  Future<void> _showSandboxPledgeConfirm(int amountInr, String goalText, String orderId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Razorpay Test Mode Pledge'),
        content: Text(
          'Simulate a ₹$amountInr Focus Pledge in Test Mode?\n\n'
          'Order: $orderId\n'
          'Goal: $goalText\n\n'
          'No real money is charged — this verifies test checkout & unlocks +50 Focus Coins.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Simulate Test Payment'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.state.activateFocusPledge(
        amountInr: amountInr,
        goalText: goalText,
        orderId: orderId,
        paymentId: 'pay_test_${DateTime.now().millisecondsSinceEpoch}',
        signature: 'sandbox_verified',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Focus Pledge activated (+50 Focus Coins)!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final totalSecs = s.selectedMinutes * 60;
    final progress = totalSecs == 0 ? 0.0 : 1 - (s.remainingSeconds / totalSecs);
    final subjects = s.knownSubjects;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 860;
        final timerCard = Card(
          color: AppTheme.surfaceDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: AppTheme.limeBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.mossyTint,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppTheme.limeBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                s.focusLockEnabled ? Icons.lock : Icons.lock_open_rounded,
                                size: 14,
                                color: AppTheme.regainLime,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                s.focusLockEnabled ? 'Strict Mode on' : 'Strict Mode off',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  color: AppTheme.regainLime,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceHigh,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppTheme.lineBorder),
                      ),
                      child: Text(
                        'Integrity ${s.sprintFocusIntegrity}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: AppTheme.crispWhite,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 224,
                  height: 224,
                  child: CustomPaint(
                    painter: PomodoroRingPainter(progress: progress, active: s.timerRunning),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RegaMascot(
                            pose: s.timerRunning ? RegaPose.shielding : RegaPose.studying,
                            size: 44,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatClock(s.remainingSeconds),
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                              color: AppTheme.crispWhite,
                            ),
                          ),
                          Text(
                            s.timerRunning ? 'Shield Active' : 'Focus Timer',
                            style: const TextStyle(
                              color: AppTheme.regainLime,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [15, 25, 45, 50].map((mins) {
                    return ChoiceChip(
                      label: Text('${mins}m'),
                      selected: s.selectedMinutes == mins,
                      onSelected: s.timerRunning ? null : (_) => s.configureTimer(minutes: mins),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                // Regain Focus Music Soundscapes Bar
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.lineBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.headphones_rounded,
                              size: 16, color: AppTheme.regainLime),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text(
                              'Focus Soundscapes',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              s.soundscape,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.regainLime,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: const [
                          'No Music',
                          'Lofi Calm',
                          'Deep Focus',
                          'Rain Noise',
                          'Binaural 40Hz',
                        ].map((track) {
                          final selected = s.soundscape == track;
                          return ChoiceChip(
                            label: Text(track, style: const TextStyle(fontSize: 11.5)),
                            selected: selected,
                            onSelected: (_) => s.previewSoundscape(track),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: subjects.contains(s.timerSubject) ? s.timerSubject : subjects.first,
                  dropdownColor: AppTheme.surfaceHigh,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Sprint Subject'),
                  items: subjects
                      .map((sub) => DropdownMenuItem(
                            value: sub,
                            child: Text(sub, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: s.timerRunning
                      ? null
                      : (v) {
                          if (v != null) s.configureTimer(subject: v);
                        },
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Focus Lock (Tab/App Switch Guard)',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text(
                    'Distractions detected this sprint: ${s.sprintDistractions}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: s.focusLockEnabled,
                  onChanged: (v) => s.setStrictFocusLock(v),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    if (!s.timerRunning)
                      FilledButton.icon(
                        onPressed: () => s.startTimer(requestFullscreen: false),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start Sprint'),
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: s.pauseTimer,
                        icon: const Icon(Icons.pause),
                        label: const Text('Pause'),
                      ),
                    OutlinedButton.icon(
                      onPressed: s.resetTimer,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                    ),
                    if (s.timerRunning && s.focusLockEnabled)
                      OutlinedButton.icon(
                        onPressed: s.recordDistractionSwitch,
                        icon: const Icon(Icons.warning_amber_rounded, size: 18),
                        label: const Text('Test Switch Alert'),
                      ),
                  ],
                ),
                const Divider(height: 26),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Confidence:', style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        DropdownButton<int>(
                          value: _sprintConfidence,
                          items: [1, 2, 3, 4, 5]
                              .map((c) => DropdownMenuItem(value: c, child: Text('$c / 5')))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _sprintConfidence = v);
                          },
                        ),
                      ],
                    ),
                    FilledButton(
                      onPressed: () async {
                        final mins = await s.logCompletedSprint(confidence: _sprintConfidence);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Logged ${mins}m ${s.timerSubject} sprint!')),
                          );
                        }
                      },
                      child: const Text('Log Sprint'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        final shieldCard = Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield_rounded, color: AppTheme.deepOrange),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Regain App & Shorts Shield',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                        Chip(
                          label: Text('${s.data.minutesReclaimed}m saved'),
                          backgroundColor: AppTheme.softPeach,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      FocusGuardPlatform.isWebPlatform
                          ? 'Browsers cannot block separate phone apps like Instagram. Install the Android APK below for real native app + Shorts blocking, or connect our Chrome Extension on desktop.'
                          : 'Android Shield: Accessibility ${_androidAccessibility ? "Granted" : "Missing"} · Usage ${_androidUsageAccess ? "Granted" : "Missing"} · Overlay ${_androidOverlayAccess ? "Granted" : "Missing"}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                    ),
                    if (FocusGuardPlatform.isWebPlatform) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: FocusGuardPlatform.downloadAndroidApk,
                        icon: const Icon(Icons.android, color: AppTheme.success),
                        label: const Text('Download Android APK (Blocks Instagram & Apps)'),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.softPeach,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.warmBorder),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SelectableText(
                              'Extension Workspace ID: ${s.workspaceId}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.deepOrange,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Copy Workspace ID',
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                            icon: const Icon(Icons.copy, size: 17, color: AppTheme.deepOrange),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: s.workspaceId));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Copied Workspace ID: ${s.workspaceId}')),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    if (!FocusGuardPlatform.isWebPlatform) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _androidAccessibility && (s.alwaysShieldApps || s.timerRunning)
                              ? AppTheme.mossyTint
                              : const Color(0xFF281214),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _androidAccessibility && (s.alwaysShieldApps || s.timerRunning)
                                ? AppTheme.regainLime
                                : AppTheme.danger.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _androidAccessibility
                                  ? ((s.alwaysShieldApps || s.timerRunning)
                                      ? 'SHIELD ARMED: Blocking toggled apps (Instagram, Shorts, etc.) right now!'
                                      : 'Accessibility Ready — turn on Always-On Blocker or Start Sprint to lock Instagram.')
                                  : 'Enable Accessibility Shield to Block Instagram & Shorts Instantly:',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: _androidAccessibility ? AppTheme.success : AppTheme.ink,
                              ),
                            ),
                            if (!_androidAccessibility) ...[
                              const SizedBox(height: 4),
                              const Text(
                                'If Android shows "Restricted setting", tap Open App Info -> 3 dots (⋮) top-right -> Allow restricted settings, then turn on StudySprint Focus Shield.',
                                style: TextStyle(fontSize: 11.5, color: AppTheme.mutedInk),
                              ),
                            ],
                            if (!_androidAccessibility || !_androidUsageAccess || !_androidOverlayAccess) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (!_androidAccessibility)
                                    FilledButton.icon(
                                      onPressed: FocusGuardPlatform.openAndroidAccessibilitySettings,
                                      icon: const Icon(Icons.accessibility_new, size: 17),
                                      label: const Text('1. Enable Accessibility Shield'),
                                    ),
                                  if (!_androidAccessibility || !_androidUsageAccess)
                                    OutlinedButton.icon(
                                      onPressed: FocusGuardPlatform.openAndroidAppSettings,
                                      icon: const Icon(Icons.security_outlined, size: 17),
                                      label: const Text('Open App Info (Restricted Fix)'),
                                    ),
                                  if (!_androidUsageAccess)
                                    OutlinedButton.icon(
                                      onPressed: FocusGuardPlatform.openAndroidUsageSettings,
                                      icon: const Icon(Icons.query_stats, size: 17),
                                      label: const Text('2. Usage Access'),
                                    ),
                                  if (!_androidOverlayAccess)
                                    OutlinedButton.icon(
                                      onPressed: FocusGuardPlatform.openAndroidOverlaySettings,
                                      icon: const Icon(Icons.layers_outlined, size: 17),
                                      label: const Text('3. Display Over Apps'),
                                    ),
                                  TextButton.icon(
                                    onPressed: _checkAndroidPermissions,
                                    icon: const Icon(Icons.refresh, size: 17),
                                    label: const Text('Recheck'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Always-On App Blocker (Block even when timer paused)',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: const Text(
                        'Locks toggled apps like Instagram immediately — no need to wait for timer.',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: s.alwaysShieldApps,
                      onChanged: (v) => s.setAlwaysShieldApps(v),
                    ),
                    // Regain YouTube Study Mode 3-Toggle Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceHigh,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.lineBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.play_circle_filled,
                                  size: 18, color: AppTheme.danger),
                              SizedBox(width: 6),
                              Text(
                                'YouTube Study Mode',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: const Text('Block Reels & YouTube Shorts',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            value: s.data.blockShortsAndReels,
                            onChanged: (v) => s.setBlockShorts(v),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: const Text('Block Homepage Feed',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            value: s.blockYtHomepage,
                            onChanged: s.setBlockYtHomepage,
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: const Text('Only Study Channels',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            value: s.onlyStudyChannels,
                            onChanged: s.setOnlyStudyChannels,
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    ...s.data.blockedApps.map((app) => MergeSemantics(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Semantics(
                                  label: 'Block ${app.appName} during focus sprint',
                                  toggled: app.blockedDuringFocus,
                                  child: Switch(
                                    value: app.blockedDuringFocus,
                                    onChanged: (_) => s.toggleAppBlock(app.id),
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(app.appName,
                                          style: const TextStyle(fontWeight: FontWeight.w700)),
                                      Text(
                                        '${app.category} · ${app.usedMinutesToday}/${app.dailyLimitMinutes}m today',
                                        style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                                      ),
                                    ],
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  label: 'Test block preview for ${app.appName}',
                                  child: TextButton(
                                    onPressed: () => _showRegainBlockPreview(app),
                                    child: const Text('Test Block'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _customAppCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Add Distracting App/Site',
                              hintText: 'e.g. Twitter / X',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            if (_customAppCtrl.text.trim().isEmpty) return;
                            s.addBlockedApp(
                              _customAppCtrl.text.trim(),
                              _customIdCtrl.text.trim().isEmpty
                                  ? '${_customAppCtrl.text.trim().toLowerCase().replaceAll(' ', '')}.com'
                                  : _customIdCtrl.text.trim(),
                              'Custom',
                              20,
                            );
                            _customAppCtrl.clear();
                          },
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Mind Dump Scratchpad
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mind Dump (Park Distractions)',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Write tempting thoughts here instead of switching apps.',
                      style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _mindDumpCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Distraction Note',
                              hintText: 'Reply to friend after sprint...',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            s.addMindDumpNote(_mindDumpCtrl.text);
                            _mindDumpCtrl.clear();
                          },
                          child: const Text('Park'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...s.data.mindDump.asMap().entries.map((entry) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.bookmark_border, color: AppTheme.deepOrange, size: 18),
                          title: Text(entry.value),
                          trailing: IconButton(
                            tooltip: 'Remove parked note',
                            icon: const Icon(Icons.check, size: 18),
                            onPressed: () => s.removeMindDumpNote(entry.key),
                          ),
                        )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Razorpay Test Mode Accountability Pledge
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Weekly Focus Pledge (Razorpay Test Mode)',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                        Chip(
                          label: Text(s.data.pledge.status.toUpperCase()),
                          backgroundColor: AppTheme.softPeach,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Sandbox accountability stake — test mode only, zero real charges.',
                      style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                    ),
                    const SizedBox(height: 10),
                    if (s.data.pledge.status == 'active') ...[
                      Text(
                        'Active Pledge: ₹${s.data.pledge.amountInr} · ${s.data.pledge.goalText}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: s.completeFocusPledge,
                        icon: const Icon(Icons.verified),
                        label: const Text('Claim Pledge Completion (+100 Coins)'),
                      ),
                    ] else ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [50, 100, 250].map((amt) {
                          return OutlinedButton(
                            onPressed: _pledgeBusy ? null : () => _handleFocusPledge(amt),
                            child: Text('Pledge ₹$amt (Test)'),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );

        return SingleChildScrollView(
          key: const PageStorageKey<String>('focus_scroll'),
          primary: false,
          padding: const EdgeInsets.all(16),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: timerCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 6, child: shieldCard),
                  ],
                )
              : Column(
                  children: [
                    timerCard,
                    const SizedBox(height: 14),
                    shieldCard,
                  ],
                ),
        );
      },
    );
  }
}
