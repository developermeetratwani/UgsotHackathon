import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/study_models.dart';

const List<String> kStudentClasses = <String>[
  'Class 6',
  'Class 7',
  'Class 8',
  'Class 9',
  'Class 10',
  'Class 11',
  'Class 12',
  'Dropper / College',
];

const List<String> kBoardsAndExams = <String>[
  'CBSE',
  'ICSE',
  'State Board',
  'JEE (Main & Adv)',
  'NEET UG',
  'CUET',
  'Olympiad / NTSE',
];

/// Quick Student Onboarding / Sign Up (No Password) to select Class & Board / Entrance Exam.
class ProfileSetupSheet extends StatefulWidget {
  const ProfileSetupSheet({super.key, required this.initial});

  final StudentProfile initial;

  @override
  State<ProfileSetupSheet> createState() => _ProfileSetupSheetState();
}

class _ProfileSetupSheetState extends State<ProfileSetupSheet> {
  late final TextEditingController _nameCtrl;
  late String _selectedClass;
  late String _selectedBoard;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initial.name);
    _selectedClass = kStudentClasses.contains(widget.initial.studentClass)
        ? widget.initial.studentClass
        : 'Class 10';
    _selectedBoard = kBoardsAndExams.contains(widget.initial.boardOrExam)
        ? widget.initial.boardOrExam
        : 'CBSE';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 18, 18, inset + 22),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Student Profile · Class & Exam',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Close profile setup',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Text(
              'Personalizes AI Topic Quizzes, Parent Reports & Group Leaderboard (no password required).',
              style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Student Alias / Name (Fictional)',
                hintText: 'e.g. Riya (Sample)',
              ),
            ),
            const SizedBox(height: 14),
            const Text('Select Class / Level',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: kStudentClasses.map((cls) {
                return ChoiceChip(
                  label: Text(cls),
                  selected: _selectedClass == cls,
                  onSelected: (_) => setState(() => _selectedClass = cls),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const Text('Select Board or Entrance Exam',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: kBoardsAndExams.map((b) {
                return ChoiceChip(
                  label: Text(b),
                  selected: _selectedBoard == b,
                  onSelected: (_) => setState(() => _selectedBoard = b),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pop(<String, String>{
                    'name': _nameCtrl.text.trim(),
                    'studentClass': _selectedClass,
                    'boardOrExam': _selectedBoard,
                  });
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Save Class & Exam Profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
