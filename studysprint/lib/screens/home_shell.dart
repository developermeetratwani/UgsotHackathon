import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/study_models.dart';
import '../state/study_state.dart';
import '../widgets/profile_setup_sheet.dart';
import '../widgets/rega_mascot.dart';
import '../widgets/session_editor_sheet.dart';
import '../widgets/topic_quiz_dialog.dart';
import 'auth_screen.dart';
import 'coach_tab.dart';
import 'focus_tab.dart';
import 'groups_tab.dart';
import 'history_tab.dart';
import 'overview_tab.dart';
import 'parent_tab.dart';
import 'plan_tab.dart';

/// Responsive Regain-styled shell adapting between mobile NavigationBar & desktop NavigationRail.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.state,
    this.initialTabIndex = 0,
    this.onRequestAuth,
  });

  final StudyState state;
  final int initialTabIndex;
  final VoidCallback? onRequestAuth;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  late int _tabIndex;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTabIndex;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final page = Uri.base.queryParameters['page']?.toLowerCase();
      if (!mounted) return;
      if (page == 'login' || page == 'signin') {
        _openAuthScreen(initialSignUp: false);
      } else if (page == 'signup' || page == 'register') {
        _openAuthScreen(initialSignUp: true);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      widget.state.recordDistractionSwitch();
    }
  }

  Future<void> _openSessionSheet({StudySession? existing}) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceDark,
      builder: (ctx) => SessionEditorSheet(
        existing: existing,
        todayIso: widget.state.todayIso,
        knownSubjects: widget.state.knownSubjects,
      ),
    );

    if (result == null) return;
    if (existing == null) {
      await widget.state.addSession(
        date: result['date'] as String,
        subject: result['subject'] as String,
        topic: result['topic'] as String,
        minutes: result['minutes'] as int,
        confidence: result['confidence'] as int,
        tag: (result['tag'] as String?) ?? 'None',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logged ${result['minutes']} mins of ${result['subject']}!')),
        );
      }
    } else {
      await widget.state.updateSession(
        existing.copyWith(
          date: result['date'] as String,
          subject: result['subject'] as String,
          topic: result['topic'] as String,
          minutes: result['minutes'] as int,
          confidence: result['confidence'] as int,
          tag: (result['tag'] as String?) ?? 'None',
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session updated.')),
        );
      }
    }
  }

  Future<void> _openProfileSheet() async {
    final res = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceDark,
      builder: (ctx) => ProfileSetupSheet(initial: widget.state.data.profile),
    );
    if (res == null) return;
    await widget.state.updateProfile(
      name: res['name'] ?? '',
      studentClass: res['studentClass'] ?? 'Class 10',
      boardOrExam: res['boardOrExam'] ?? 'CBSE',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Profile updated: ${res['studentClass']} · ${res['boardOrExam']}',
          ),
        ),
      );
    }
  }

  Future<void> _openAuthScreen({bool initialSignUp = false}) async {
    final role = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => AuthScreen(
          state: widget.state,
          initialSignUp: initialSignUp,
        ),
      ),
    );
    if (!mounted || role == null) return;
    setState(() {
      if (role == 'Parent') {
        _tabIndex = 6;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Signed in as ${widget.state.data.profile.name} (${widget.state.data.profile.role})',
        ),
      ),
    );
  }

  Future<void> _openTopicQuiz(String subject, String topic) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => TopicQuizDialog(
        state: widget.state,
        subject: subject,
        topic: topic,
      ),
    );
  }

  Future<void> _startFocusForSubject(String subject) async {
    widget.state.configureTimer(subject: subject, topic: '$subject Recovery');
    setState(() => _tabIndex = 1);
    await widget.state.startTimer();
  }

  Widget _buildBody(bool isWide) {
    final s = widget.state;
    return switch (_tabIndex) {
      0 => OverviewTab(
          state: s,
          onOpenAddSession: () => _openSessionSheet(),
          onStartFocusForSubject: _startFocusForSubject,
          onOpenProfile: _openProfileSheet,
          onTakeQuiz: _openTopicQuiz,
          onOpenAuth: () => _openAuthScreen(initialSignUp: !s.data.profile.isLoggedIn),
        ),
      1 => FocusTab(state: s),
      2 => HistoryTab(
          state: s,
          onEditSession: (session) => _openSessionSheet(existing: session),
          onTakeQuiz: _openTopicQuiz,
        ),
      3 => PlanTab(
          state: s,
          onStartRevision: _startFocusForSubject,
          onTakeQuiz: _openTopicQuiz,
        ),
      4 => GroupsTab(state: s),
      5 => CoachTab(
          state: s,
          onStartRecommendedSprint: (sub, mins) {
            s.configureTimer(minutes: mins, subject: sub);
            setState(() => _tabIndex = 1);
            unawaited(s.startTimer());
          },
        ),
      6 => ParentTab(state: s),
      _ => AuthScreen(
          state: s,
          embedded: true,
          onDone: (role) {
            if (role == 'Parent') {
              setState(() => _tabIndex = 6);
            } else if (role == 'Student') {
              setState(() => _tabIndex = 0);
            }
          },
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final s = widget.state;
        final width = MediaQuery.sizeOf(context).width;
        final isWide = width >= 880;
        final profile = s.data.profile;

        return Scaffold(
          backgroundColor: AppTheme.canvasBlack,
          appBar: AppBar(
            backgroundColor: AppTheme.cardDark,
            surfaceTintColor: Colors.transparent,
            titleSpacing: 16,
            shape: const Border(
              bottom: BorderSide(color: AppTheme.lineBorder),
            ),
            title: Row(
              children: [
                const RegaMascot(pose: RegaPose.studying, size: 28),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'StudySprint',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                      color: AppTheme.crispWhite,
                    ),
                  ),
                ),
                if (width >= 520) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: ActionChip(
                      visualDensity: VisualDensity.compact,
                      backgroundColor: AppTheme.mossyTint,
                      side: const BorderSide(color: AppTheme.limeBorder),
                      onPressed: _openProfileSheet,
                      label: Text(
                        '${profile.studentClass} · ${profile.boardOrExam}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.regainLime,
                        ),
                      ),
                    ),
                  ),
                ],
                if (width >= 600) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceHigh,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: s.backendOnline ? AppTheme.limeBorder : AppTheme.lineBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: s.backendOnline ? AppTheme.regainLime : AppTheme.warning,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s.backendOnline ? 'Cloud Synced' : 'Offline Mode',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.crispWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              if (!isWide) ...[
                IconButton(
                  tooltip: 'AI Coach & Badges',
                  onPressed: () => setState(() => _tabIndex = 5),
                  icon: Icon(
                    _tabIndex == 5 ? Icons.auto_awesome : Icons.auto_awesome_outlined,
                    color: _tabIndex == 5 ? AppTheme.regainLime : AppTheme.crispWhite,
                  ),
                ),
                IconButton(
                  tooltip: 'Parent Portal',
                  onPressed: () => setState(() => _tabIndex = 6),
                  icon: Icon(
                    _tabIndex == 6 ? Icons.family_restroom : Icons.family_restroom_outlined,
                    color: _tabIndex == 6 ? AppTheme.regainLime : AppTheme.crispWhite,
                  ),
                ),
              ],
              IconButton(
                tooltip: 'Take Topic Quiz',
                onPressed: () => _openTopicQuiz(s.timerSubject, s.timerTopic),
                icon: const Icon(Icons.quiz_outlined, color: AppTheme.crispWhite),
              ),
              IconButton(
                tooltip: profile.isLoggedIn ? 'Account Settings' : 'Sign In or Sign Up',
                onPressed: () => _openAuthScreen(initialSignUp: !profile.isLoggedIn),
                icon: Icon(
                  profile.isLoggedIn ? Icons.verified_user : Icons.login,
                  color: profile.isLoggedIn ? AppTheme.regainLime : AppTheme.crispWhite,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: isWide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _tabIndex,
                      onDestinationSelected: (i) => setState(() => _tabIndex = i),
                      labelType: NavigationRailLabelType.all,
                      backgroundColor: AppTheme.cardDark,
                      leading: Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 12),
                        child: FloatingActionButton.small(
                          heroTag: 'rail_add',
                          backgroundColor: AppTheme.regainLime,
                          foregroundColor: AppTheme.ctaInk,
                          tooltip: 'Log Study Session',
                          onPressed: () => _openSessionSheet(),
                          child: const Icon(Icons.add),
                        ),
                      ),
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.dashboard_outlined),
                          selectedIcon: Icon(Icons.dashboard),
                          label: Text('Overview'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.timer_outlined),
                          selectedIcon: Icon(Icons.timer),
                          label: Text('Focus'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.history_outlined),
                          selectedIcon: Icon(Icons.history),
                          label: Text('History'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.event_note_outlined),
                          selectedIcon: Icon(Icons.event_note),
                          label: Text('Plan'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.groups_outlined),
                          selectedIcon: Icon(Icons.groups),
                          label: Text('Groups'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.auto_awesome_outlined),
                          selectedIcon: Icon(Icons.auto_awesome),
                          label: Text('AI Coach'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.family_restroom_outlined),
                          selectedIcon: Icon(Icons.family_restroom),
                          label: Text('Parent'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.account_circle_outlined),
                          selectedIcon: Icon(Icons.account_circle),
                          label: Text('Account'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1, color: AppTheme.lineBorder),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: _buildBody(true),
                        ),
                      ),
                    ),
                  ],
                )
              : _buildBody(false),
          floatingActionButton: isWide || _tabIndex == 1 || _tabIndex == 7
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _openSessionSheet(),
                  backgroundColor: AppTheme.regainLime,
                  foregroundColor: AppTheme.ctaInk,
                  icon: const Icon(Icons.add),
                  label: const Text('Log'),
                ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  backgroundColor: AppTheme.cardDark,
                  selectedIndex: _tabIndex < 5 ? _tabIndex : 0,
                  onDestinationSelected: (i) => setState(() => _tabIndex = i),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard),
                      label: 'Overview',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.timer_outlined),
                      selectedIcon: Icon(Icons.timer),
                      label: 'Focus',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.history_outlined),
                      selectedIcon: Icon(Icons.history),
                      label: 'History',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.event_note_outlined),
                      selectedIcon: Icon(Icons.event_note),
                      label: 'Plan',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.groups_outlined),
                      selectedIcon: Icon(Icons.groups),
                      label: 'Groups',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
