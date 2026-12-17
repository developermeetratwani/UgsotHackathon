import 'dart:ui';

import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'state/study_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = StudyState();
  await state.init();
  runApp(StudySprintApp(state: state));
}

class _SmoothScrollBehavior extends MaterialScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }
}

class StudySprintApp extends StatefulWidget {
  const StudySprintApp({super.key, required this.state});

  final StudyState state;

  @override
  State<StudySprintApp> createState() => _StudySprintAppState();
}

class _StudySprintAppState extends State<StudySprintApp> {
  bool _enteredAsGuest = false;

  @override
  Widget build(BuildContext context) {
    final pageParam = Uri.base.queryParameters['page']?.toLowerCase();
    final startWithSignUp = pageParam == 'signup' || pageParam == 'register';

    return MaterialApp(
      title: 'StudySprint — Smart Study Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(),
      scrollBehavior: const _SmoothScrollBehavior(),
      home: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final isLoggedIn = widget.state.data.profile.isLoggedIn;
          final showHome = isLoggedIn || _enteredAsGuest;

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.015),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: !showHome
                ? AuthScreen(
                    key: const ValueKey<String>('auth_landing'),
                    state: widget.state,
                    initialSignUp: startWithSignUp,
                    onDone: (role) {
                      if (!mounted) return;
                      setState(() {
                        if (role == null) {
                          _enteredAsGuest = true;
                        }
                      });
                    },
                  )
                : HomeShell(
                    key: const ValueKey<String>('home_shell'),
                    state: widget.state,
                    initialTabIndex: widget.state.data.profile.role == 'Parent' ? 6 : 0,
                    onRequestAuth: () {
                      if (!mounted) return;
                      setState(() => _enteredAsGuest = false);
                    },
                  ),
          );
        },
      ),
    );
  }
}
