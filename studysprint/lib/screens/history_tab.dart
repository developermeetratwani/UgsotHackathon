import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/date_utils.dart';
import '../models/study_models.dart';
import '../services/focus_guard.dart';
import '../state/study_state.dart';
import '../widgets/session_editor_sheet.dart';

/// Saved History (F2), Edit/Delete (F3), Filter & Search (F4), and CSV Export.
class HistoryTab extends StatefulWidget {
  const HistoryTab({
    super.key,
    required this.state,
    required this.onEditSession,
    required this.onTakeQuiz,
  });

  final StudyState state;
  final Future<void> Function(StudySession session) onEditSession;
  final void Function(String subject, String topic) onTakeQuiz;

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _fromCtrl = TextEditingController();
  final TextEditingController _toCtrl = TextEditingController();

  String _subjectFilter = 'All';
  String _tagFilter = 'All';
  String _preset = 'All'; // All | 7D | 30D

  @override
  void dispose() {
    _searchCtrl.dispose();
    _fromCtrl.dispose();
    _toCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(String preset) {
    final today = widget.state.todayIso;
    setState(() {
      _preset = preset;
      if (preset == '7D') {
        _fromCtrl.text = StudyDateUtils.addDays(today, -6);
        _toCtrl.text = today;
      } else if (preset == '30D') {
        _fromCtrl.text = StudyDateUtils.addDays(today, -29);
        _toCtrl.text = today;
      } else {
        _fromCtrl.clear();
        _toCtrl.clear();
      }
    });
  }

  void _clearFilters() {
    setState(() {
      _searchCtrl.clear();
      _subjectFilter = 'All';
      _tagFilter = 'All';
      _preset = 'All';
      _fromCtrl.clear();
      _toCtrl.clear();
    });
  }

  Future<void> _exportCsv() async {
    final csv = widget.state.buildCsvExport();
    final downloaded = await FocusGuardPlatform.downloadTextFile(
      filename: 'studysprint_sessions.csv',
      content: csv,
      mimeType: 'text/csv',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          downloaded
              ? 'Downloaded studysprint_sessions.csv'
              : 'Copied CSV study report to clipboard!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.state.sortedSessions;
    final subjectOptions = <String>['All', ...widget.state.knownSubjects];
    if (!subjectOptions.contains(_subjectFilter)) _subjectFilter = 'All';

    final q = _searchCtrl.text.trim().toLowerCase();
    final fromValid = StudyDateUtils.parseStrictDate(_fromCtrl.text);
    final toValid = StudyDateUtils.parseStrictDate(_toCtrl.text);

    final filtered = all.where((s) {
      if (_subjectFilter != 'All' &&
          s.subject.trim().toLowerCase() != _subjectFilter.toLowerCase()) {
        return false;
      }
      if (_tagFilter == 'Weak Concepts') {
        if (s.confidence > 2 && s.tag != 'Needs Practice' && s.tag != 'Formula Weak') {
          return false;
        }
      } else if (_tagFilter != 'All' && s.tag != _tagFilter) {
        return false;
      }
      if (fromValid != null && s.date.compareTo(_fromCtrl.text.trim()) < 0) {
        return false;
      }
      if (toValid != null && s.date.compareTo(_toCtrl.text.trim()) > 0) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay = '${s.subject} ${s.topic} ${s.tag}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      key: const PageStorageKey<String>('history_scroll'),
      primary: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Filter & Search Sessions',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _exportCsv,
                        icon: const Icon(Icons.download, size: 17),
                        label: const Text('Export CSV'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Search Sessions',
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search subject, topic, or tag...',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        width: 170,
                        child: DropdownButtonFormField<String>(
                          value: _subjectFilter,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Subject'),
                          items: subjectOptions
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s, overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _subjectFilter = v);
                          },
                        ),
                      ),
                      SizedBox(
                        width: 185,
                        child: DropdownButtonFormField<String>(
                          value: _tagFilter,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Concept / Tag'),
                          items: <String>['All', 'Weak Concepts', ...kConceptTags]
                              .map((t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t, overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _tagFilter = v);
                          },
                        ),
                      ),
                      SizedBox(
                        width: 170,
                        child: TextField(
                          controller: _fromCtrl,
                          onChanged: (_) => setState(() => _preset = 'Custom'),
                          decoration: const InputDecoration(
                            labelText: 'From Date',
                            hintText: 'YYYY-MM-DD',
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 170,
                        child: TextField(
                          controller: _toCtrl,
                          onChanged: (_) => setState(() => _preset = 'Custom'),
                          decoration: const InputDecoration(
                            labelText: 'To Date',
                            hintText: 'YYYY-MM-DD',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _preset == 'All',
                        onSelected: (_) => _applyPreset('All'),
                      ),
                      ChoiceChip(
                        label: const Text('Last 7 Days'),
                        selected: _preset == '7D',
                        onSelected: (_) => _applyPreset('7D'),
                      ),
                      ChoiceChip(
                        label: const Text('Last 30 Days'),
                        selected: _preset == '30D',
                        onSelected: (_) => _applyPreset('30D'),
                      ),
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text('Clear Filters'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Saved History (${filtered.length} of ${all.length} · newest first)',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No matching study sessions found. Try clearing filters or log a new session.',
                    style: TextStyle(color: AppTheme.mutedInk),
                  ),
                ),
              ),
            )
          else
            ...filtered.map((session) {
              final confColor = session.confidence <= 2
                  ? AppTheme.danger
                  : session.confidence == 3
                      ? AppTheme.warning
                      : AppTheme.success;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              session.topic.isEmpty
                                  ? session.subject
                                  : '${session.subject} · ${session.topic}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                          ),
                          Text(
                            '${session.minutes} min',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.deepOrange,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${StudyDateUtils.formatFriendly(session.date, widget.state.todayIso)} (${session.date})',
                            style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: confColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Confidence ${session.confidence}/5',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: confColor,
                              ),
                            ),
                          ),
                          if (session.tag != 'None')
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.softPeach,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                session.tag,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.deepOrange,
                                ),
                              ),
                            ),
                          Text(
                            'Focus ${session.focusIntegrity}%',
                            style: const TextStyle(fontSize: 11, color: AppTheme.mutedInk),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 4,
                        children: [
                          TextButton.icon(
                            onPressed: () => widget.onTakeQuiz(
                              session.subject,
                              session.topic.isEmpty ? session.subject : session.topic,
                            ),
                            icon: const Icon(Icons.quiz_outlined, size: 17),
                            label: const Text('Quiz'),
                          ),
                          TextButton.icon(
                            onPressed: () => widget.onEditSession(session),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Edit'),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
                            onPressed: () async {
                              final deleted = await widget.state.deleteSession(session.id);
                              if (deleted != null && context.mounted) {
                                ScaffoldMessenger.of(context).clearSnackBars();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Deleted ${deleted.subject} session'),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: () => widget.state.restoreSession(deleted),
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
