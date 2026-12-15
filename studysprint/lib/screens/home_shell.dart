import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/study_models.dart';
import '../state/study_state.dart';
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

/// Responsive shell adapting between mobile bottom NavigationBar and desktop NavigationRail.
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
        _openAuthScreen(signUp: false);
      } else if (page == 'signup' || page == 'register') {
        _openAuthScreen(signUp: true);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.paused ||
        lifecycleState == AppLifecycleState.inactive) {
      widget.state.recordDistractionSwitch();
    }
  }

  Future<void> _openSessionSheet({
    StudySession? existing,
    String? initialSubject,
    int? initialMinutes,
  }) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => SessionEditorSheet(
        knownSubjects: widget.state.knownSubjects,
        todayIso: widget.state.todayIso,
        existing: existing,
        initialSubject: initialSubject,
        initialMinutes: initialMinutes,
      ),
    );
    if (result == null) return;

    if (existing != null) {
      await widget.state.updateSession(existing.copyWith(
        date: result['date'] as String,
        subject: result['subject'] as String,
        topic: result['topic'] as String,
        minutes: result['minutes'] as int,
        confidence: result['confidence'] as int,
        tag: result['tag'] as String,
      ));
    } else {
      await widget.state.addSession(
        date: result['date'] as String,
        subject: result['subject'] as String,
        topic: result['topic'] as String,
        minutes: result['minutes'] as int,
        confidence: result['confidence'] as int,
        tag: result['tag'] as String,
      );
      if (mounted) {
        final sub = result['subject'] as String;
        final top = (result['topic'] as String).isEmpty ? sub : result['topic'] as String;
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logged $sub session! Test your mastery?'),
            action: SnackBarAction(
              label: 'Take Quiz',
              onPressed: () => _openTopicQuiz(sub, top),
            ),
          ),
        );
      }
    }
  }

  Future<void> _openTopicQuiz(String subject, String topic) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => TopicQuizDialog(
        state: widget.state,
        subject: subject,
        topic: topic,
      ),
    );
  }

  Future<void> _openProfileSheet() async {
    final res = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => ProfileSetupSheet(initial: widget.state.data.profile),
    );
    if (res != null) {
      await widget.state.updateProfile(
        name: res['name'] ?? 'Riya (Sample)',
        studentClass: res['studentClass'] ?? 'Class 10',
        boardOrExam: res['boardOrExam'] ?? 'CBSE',
      );
    }
  }

  Future<void> _openAuthScreen({bool signUp = false}) async {
    final role = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => AuthScreen(
          state: widget.state,
          initialSignUp: signUp,
        ),
      ),
    );
    if (role == 'Parent' && mounted) {
      setState(() => _tabIndex = 6);
    }
  }

  void _jumpToFocus(String subject, {int? minutes}) {
    widget.state.configureTimer(subject: subject, minutes: minutes);
    setState(() => _tabIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final s = widget.state;
        final pages = <Widget>[
          OverviewTab(
            state: s,
            onOpenAddSession: () => _openSessionSheet(),
            onStartFocusForSubject: (sub) => _jumpToFocus(sub),
            onOpenProfile: _openProfileSheet,
            onTakeQuiz: _openTopicQuiz,
            onOpenAuth: () => _openAuthScreen(signUp: true),
            onOpenAuthMode: (signUp) => _openAuthScreen(signUp: signUp),
          ),
          FocusTab(state: s),
          HistoryTab(
            state: s,
            onEditSession: (session) => _openSessionSheet(existing: session),
            onTakeQuiz: _openTopicQuiz,
          ),
          PlanTab(
            state: s,
            onStartRevision: (sub) => _jumpToFocus(sub, minutes: 30),
            onTakeQuiz: _openTopicQuiz,
          ),
          GroupsTab(state: s),
          CoachTab(
            state: s,
            onStartRecommendedSprint: (sub, mins) => _jumpToFocus(sub, minutes: mins),
          ),
          ParentTab(state: s),
          AuthScreen(
            state: s,
            initialSignUp: true,
            embedded: true,
            onDone: (role) => setState(() => _tabIndex = role == 'Parent' ? 6 : 0),
          ),
        ];

        const destinations = <({IconData icon, IconData active, String label})>[
          (icon: Icons.dashboard_outlined, active: Icons.dashboard, label: 'Overview'),
          (icon: Icons.timer_outlined, active: Icons.timer, label: 'Focus'),
          (icon: Icons.history_outlined, active: Icons.history, label: 'History'),
          (icon: Icons.checklist_outlined, active: Icons.checklist, label: 'Plan'),
          (icon: Icons.groups_outlined, active: Icons.groups, label: 'Groups'),
          (icon: Icons.auto_awesome_outlined, active: Icons.auto_awesome, label: 'Coach'),
          (icon: Icons.family_restroom_outlined, active: Icons.family_restroom, label: 'Parent'),
          (icon: Icons.person_outline, active: Icons.person, label: 'Account'),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 760;
            final isCompact = constraints.maxWidth < 520;
            final isLargeScale = MediaQuery.textScalerOf(context).scale(1.0) >= 1.5;

            return Scaffold(
              appBar: AppBar(
                titleSpacing: 12,
                title: Row(
                  children: [
                    ExcludeSemantics(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Image.asset(
                          'assets/images/logo.jpg',
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryOrange,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(Icons.bolt, color: AppTheme.white, size: 19),
                          ),
                        ),
                      ),
                    ),
                    if (!(isCompact && isLargeScale)) ...[
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          'StudySprint',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                        ),
                      ),
                    ],
                  ],
                ),
                actions: [
                  if (!isCompact)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        avatar: const Icon(Icons.school_outlined, size: 16, color: AppTheme.deepOrange),
                        label: Text(
                          '${s.data.profile.studentClass} · ${s.data.profile.boardOrExam}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        onPressed: _openProfileSheet,
                      ),
                    ),
                  if (!isCompact)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: OutlinedButton.icon(
                        onPressed: () => _openAuthScreen(signUp: !s.data.profile.isLoggedIn),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          foregroundColor: s.data.profile.isLoggedIn
                              ? AppTheme.success
                              : AppTheme.deepOrange,
                          side: BorderSide(
                            color: s.data.profile.isLoggedIn
                                ? AppTheme.success
                                : AppTheme.warmBorder,
                          ),
                        ),
                        icon: Icon(
                          s.data.profile.isLoggedIn
                              ? Icons.verified_user_outlined
                              : Icons.login,
                          size: 17,
                        ),
                        label: Text(
                          s.data.profile.isLoggedIn ? s.data.profile.name : 'Sign In / Up',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    )
                  else
                    IconButton(
                      tooltip: s.data.profile.isLoggedIn
                          ? 'Account: ${s.data.profile.name}'
                          : 'Sign In or Sign Up',
                      onPressed: () => _openAuthScreen(signUp: !s.data.profile.isLoggedIn),
                      icon: Icon(
                        s.data.profile.isLoggedIn
                            ? Icons.verified_user_outlined
                            : Icons.login,
                        color: s.data.profile.isLoggedIn
                            ? AppTheme.success
                            : AppTheme.deepOrange,
                      ),
                    ),
                  if (!isDesktop) ...[
                    IconButton(
                      tooltip: 'AI Study Coach',
                      isSelected: _tabIndex == 5,
                      onPressed: () => setState(() => _tabIndex = 5),
                      icon: Icon(
                        _tabIndex == 5 ? Icons.auto_awesome : Icons.auto_awesome_outlined,
                        color: _tabIndex == 5 ? AppTheme.deepOrange : AppTheme.ink,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Parent Portal',
                      isSelected: _tabIndex == 6,
                      onPressed: () => setState(() => _tabIndex = 6),
                      icon: Icon(
                        _tabIndex == 6 ? Icons.family_restroom : Icons.family_restroom_outlined,
                        color: _tabIndex == 6 ? AppTheme.deepOrange : AppTheme.ink,
                      ),
                    ),
                  ],
                  if (!isCompact)
                    Semantics(
                      label: s.backendOnline
                          ? 'Sync status: Backend API Live'
                          : 'Sync status: Browser Local Storage',
                      child: ExcludeSemantics(
                        child: Tooltip(
                          message: s.backendOnline
                              ? 'Backend API Live (${s.storageEngine})'
                              : 'Browser Local Storage',
                          child: Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.softPeach,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.warmBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  s.backendOnline
                                      ? Icons.cloud_done_outlined
                                      : Icons.storage_outlined,
                                  size: 15,
                                  color: s.backendOnline ? AppTheme.success : AppTheme.deepOrange,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  s.backendOnline ? 'API Live' : 'Local',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: isCompact && isLargeScale
                        ? IconButton.filled(
                            tooltip: 'Log Study Session',
                            onPressed: () => _openSessionSheet(),
                            style: IconButton.styleFrom(
                              backgroundColor: AppTheme.deepOrange,
                              foregroundColor: AppTheme.white,
                            ),
                            icon: const Icon(Icons.add),
                          )
                        : FilledButton.icon(
                            onPressed: () => _openSessionSheet(),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(48, 44),
                              padding: const EdgeInsets.symmetric(horizontal: 11),
                            ),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Log'),
                          ),
                  ),
                ],
              ),
              body: Row(
                children: [
                  if (isDesktop)
                    NavigationRail(
                      selectedIndex: _tabIndex,
                      onDestinationSelected: (i) => setState(() => _tabIndex = i),
                      labelType: NavigationRailLabelType.all,
                      backgroundColor: AppTheme.white,
                      indicatorColor: AppTheme.softPeach,
                      destinations: destinations
                          .map((d) => NavigationRailDestination(
                                icon: Icon(d.icon),
                                selectedIcon: Icon(d.active, color: AppTheme.deepOrange),
                                label: Text(d.label),
                              ))
                          .toList(),
                    ),
                  if (isDesktop) const VerticalDivider(width: 1, color: AppTheme.cardBorder),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: IndexedStack(index: _tabIndex, children: pages),
                      ),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: isDesktop
                  ? null
                  : _tabIndex >= 5
                      ? Container(
                          decoration: const BoxDecoration(
                            color: AppTheme.white,
                            border: Border(top: BorderSide(color: AppTheme.cardBorder)),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: SafeArea(
                            top: false,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton.icon(
                                  onPressed: () => setState(() => _tabIndex = 0),
                                  icon: const Icon(Icons.arrow_back, size: 18),
                                  label: const Text('Overview'),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: AppTheme.softPeach,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: AppTheme.warmBorder),
                                    ),
                                    child: Text(
                                      _tabIndex == 5 ? 'AI Study Coach' : 'Parent Portal',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                        color: AppTheme.deepOrange,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : NavigationBar(
                          selectedIndex: _tabIndex,
                          onDestinationSelected: (i) => setState(() => _tabIndex = i),
                          destinations: destinations
                              .take(5)
                              .map((d) => NavigationDestination(
                                    icon: Icon(d.icon),
                                    selectedIcon: Icon(d.active),
                                    label: d.label,
                                  ))
                              .toList(),
                        ),
            );
          },
        );
      },
    );
  }
}
