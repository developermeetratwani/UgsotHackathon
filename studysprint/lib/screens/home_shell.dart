import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/study_models.dart';
import '../state/study_state.dart';
import '../widgets/brand_logo.dart';
import '../widgets/profile_setup_sheet.dart';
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

/// Responsive StudySprint shell adapting between mobile NavigationBar & desktop NavigationRail.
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
    final res = await showModalBottomSheet<Map<String, String?>>(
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
      avatarData: res['avatarData'],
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
    final page = switch (_tabIndex) {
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

    return RepaintBoundary(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 210),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.014),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey<int>(_tabIndex),
          child: page,
        ),
      ),
    );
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
                const StudySprintLogo(size: 28),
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
                          color: AppTheme.brandLime,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              if (!isWide) ...[
                IconButton(
                  tooltip: 'Log Study Session',
                  onPressed: () => _openSessionSheet(),
                  icon: const Icon(Icons.add_circle_outline, color: AppTheme.brandLime),
                ),
                IconButton(
                  tooltip: 'Study Coach & Badges',
                  onPressed: () => setState(() => _tabIndex = 5),
                  icon: Icon(
                    _tabIndex == 5 ? Icons.auto_awesome : Icons.auto_awesome_outlined,
                    color: _tabIndex == 5 ? AppTheme.brandLime : AppTheme.crispWhite,
                  ),
                ),
                IconButton(
                  tooltip: 'Parent Portal',
                  onPressed: () => setState(() => _tabIndex = 6),
                  icon: Icon(
                    _tabIndex == 6 ? Icons.family_restroom : Icons.family_restroom_outlined,
                    color: _tabIndex == 6 ? AppTheme.brandLime : AppTheme.crispWhite,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'More options',
                  color: AppTheme.surfaceHigh,
                  icon: const Icon(Icons.more_vert, color: AppTheme.crispWhite),
                  onSelected: (choice) {
                    if (choice == 'quiz') {
                      _openTopicQuiz(s.timerSubject, s.timerTopic);
                    } else if (choice == 'profile') {
                      _openProfileSheet();
                    } else if (choice == 'auth') {
                      _openAuthScreen(initialSignUp: !profile.isLoggedIn);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'quiz',
                      child: ListTile(
                        leading: Icon(Icons.quiz_outlined, color: AppTheme.brandLime),
                        title: Text('Take Topic Quiz'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'profile',
                      child: ListTile(
                        leading: Icon(Icons.school_outlined, color: AppTheme.brandLime),
                        title: Text('Class & Profile'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'auth',
                      child: ListTile(
                        leading: Icon(
                          profile.isLoggedIn ? Icons.verified_user : Icons.login,
                          color: AppTheme.brandLime,
                        ),
                        title: Text(profile.isLoggedIn ? 'Account' : 'Sign In / Sign Up'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ] else ...[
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
                    color: profile.isLoggedIn ? AppTheme.brandLime : AppTheme.crispWhite,
                  ),
                ),
                const SizedBox(width: 4),
              ],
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
                          backgroundColor: AppTheme.brandLime,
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
          floatingActionButton: null,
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
