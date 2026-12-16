import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/date_utils.dart';
import '../core/validators.dart';
import '../models/study_models.dart';

const List<String> kConceptTags = <String>[
  'None',
  'Needs Practice',
  'Formula Weak',
  'Solved Mock',
];

const List<String> kConfidenceLabels = <String>[
  'Very Low',
  'Low',
  'Medium',
  'Good',
  'High',
];

/// Shared Add (F1) and Edit (F3) modal bottom sheet with strict inline validation.
class SessionEditorSheet extends StatefulWidget {
  const SessionEditorSheet({
    super.key,
    required this.knownSubjects,
    required this.todayIso,
    this.existing,
    this.initialSubject,
    this.initialTopic,
    this.initialMinutes,
  });

  final List<String> knownSubjects;
  final String todayIso;
  final StudySession? existing;
  final String? initialSubject;
  final String? initialTopic;
  final int? initialMinutes;

  @override
  State<SessionEditorSheet> createState() => _SessionEditorSheetState();
}

class _SessionEditorSheetState extends State<SessionEditorSheet> {
  late final TextEditingController _dateCtrl;
  late final TextEditingController _subjectCtrl;
  late final TextEditingController _topicCtrl;
  late final TextEditingController _minutesCtrl;
  late int _confidence;
  late String _tag;
  String? _formError;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _dateCtrl = TextEditingController(text: e?.date ?? widget.todayIso);
    _subjectCtrl = TextEditingController(text: e?.subject ?? widget.initialSubject ?? '');
    _topicCtrl = TextEditingController(text: e?.topic ?? widget.initialTopic ?? '');
    _minutesCtrl = TextEditingController(
      text: e != null
          ? e.minutes.toString()
          : (widget.initialMinutes != null ? widget.initialMinutes.toString() : '45'),
    );
    _confidence = e?.confidence ?? 3;
    _tag = e != null && kConceptTags.contains(e.tag) ? e.tag : 'None';
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _subjectCtrl.dispose();
    _topicCtrl.dispose();
    _minutesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final parsed = StudyDateUtils.parseStrictDate(_dateCtrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: parsed,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dateCtrl.text = StudyDateUtils.formatLocalDate(picked);
        _formError = null;
      });
    }
  }

  void _submit() {
    final dateErr = StudyValidators.validateStudyDate(_dateCtrl.text, todayIso: widget.todayIso);
    final subjErr = StudyValidators.validateSubject(_subjectCtrl.text);
    final minErr = StudyValidators.validateMinutes(_minutesCtrl.text);
    final confErr = StudyValidators.validateConfidence(_confidence);

    final firstError = dateErr ?? subjErr ?? minErr ?? confErr;
    if (firstError != null) {
      setState(() => _formError = firstError);
      return;
    }

    Navigator.of(context).pop(<String, dynamic>{
      'date': _dateCtrl.text.trim(),
      'subject': _subjectCtrl.text.trim(),
      'topic': _topicCtrl.text.trim(),
      'minutes': int.parse(_minutesCtrl.text.trim()),
      'confidence': _confidence,
      'tag': _tag,
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? 'Edit Study Session' : 'Log Study Session',
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Close session editor',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (_formError != null) ...[
              const SizedBox(height: 8),
              Semantics(
                container: true,
                liveRegion: true,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.danger.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    _formError!,
                    style: const TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _dateCtrl,
              decoration: InputDecoration(
                labelText: 'Date (YYYY-MM-DD)',
                suffixIcon: IconButton(
                  tooltip: 'Pick date',
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today, color: AppTheme.deepOrange),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Quick Pick Subject', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: widget.knownSubjects.map((subj) {
                final selected = _subjectCtrl.text.trim().toLowerCase() == subj.toLowerCase();
                return ChoiceChip(
                  label: Text(subj),
                  selected: selected,
                  onSelected: (_) => setState(() {
                    _subjectCtrl.text = subj;
                    _formError = null;
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _subjectCtrl,
              decoration: const InputDecoration(
                labelText: 'Subject *',
                hintText: 'e.g., Maths, Science, History',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _topicCtrl,
              decoration: const InputDecoration(
                labelText: 'Topic (optional)',
                hintText: 'e.g., Algebra, Chemical Equations',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _minutesCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Minutes Studied *',
                hintText: 'Positive minutes (e.g. 45)',
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [15, 30, 45, 60, 90].map((m) {
                return ActionChip(
                  label: Text('${m}m'),
                  onPressed: () => setState(() => _minutesCtrl.text = '$m'),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text(
              'Confidence Rating: $_confidence/5 (${kConfidenceLabels[_confidence - 1]})',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              children: List<Widget>.generate(5, (idx) {
                final val = idx + 1;
                final active = _confidence == val;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: idx == 4 ? 0 : 6),
                    child: Semantics(
                      button: true,
                      selected: active,
                      label: 'Confidence $val of 5, ${kConfidenceLabels[idx]}',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _confidence = val),
                        child: ExcludeSemantics(
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active ? AppTheme.regainLime : AppTheme.mossyTint,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: active ? AppTheme.regainLime : AppTheme.limeBorder,
                              ),
                            ),
                            child: Text(
                              '$val',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: active ? AppTheme.ctaInk : AppTheme.crispWhite,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            const Text('Concept / Mistake Tag', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: kConceptTags.map((tag) {
                return ChoiceChip(
                  label: Text(tag),
                  selected: _tag == tag,
                  onSelected: (_) => setState(() => _tag = tag),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: Icon(_isEditing ? Icons.check : Icons.add),
                label: Text(_isEditing ? 'Save Changes' : 'Save Study Session'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
