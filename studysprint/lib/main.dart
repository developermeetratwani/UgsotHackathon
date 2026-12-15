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
      home: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final isLoggedIn = widget.state.data.profile.isLoggedIn;
          if (!isLoggedIn && !_enteredAsGuest) {
            return AuthScreen(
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
            );
          }

          return HomeShell(
            state: widget.state,
            initialTabIndex: widget.state.data.profile.role == 'Parent' ? 6 : 0,
            onRequestAuth: () {
              if (!mounted) return;
              setState(() => _enteredAsGuest = false);
            },
          );
        },
      ),
    );
  }
}
