import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'screens/home_shell.dart';
import 'state/study_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = StudyState();
  await state.init();
  runApp(StudySprintApp(state: state));
}

class StudySprintApp extends StatelessWidget {
  const StudySprintApp({super.key, required this.state});

  final StudyState state;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudySprint — Smart Study Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(),
      home: HomeShell(state: state),
    );
  }
}
