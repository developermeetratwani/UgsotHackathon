import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/study_models.dart';
import '../state/study_state.dart';

/// Interactive Topic Mastery Quiz triggered after finishing a topic or from AI Practice.
class TopicQuizDialog extends StatefulWidget {
  const TopicQuizDialog({
    super.key,
    required this.state,
    required this.subject,
    required this.topic,
  });

  final StudyState state;
  final String subject;
  final String topic;

  @override
  State<TopicQuizDialog> createState() => _TopicQuizDialogState();
}

class _TopicQuizDialogState extends State<TopicQuizDialog> {
  bool _loading = true;
  String _source = 'local';
  List<QuizQuestion> _questions = const <QuizQuestion>[];
  int _index = 0;
  int? _pickedOption;
  bool _checked = false;
  int _score = 0;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final res = await widget.state.generateTopicQuiz(
      subject: widget.subject,
      topic: widget.topic,
    );
    if (!mounted) return;
    setState(() {
      _source = res.source;
      _questions = res.questions;
      _loading = false;
    });
  }

  Future<void> _checkOrNext() async {
    if (!_checked) {
      if (_pickedOption == null) return;
      final correct = _questions[_index].correctIndex == _pickedOption;
      setState(() {
        _checked = true;
        if (correct) _score++;
      });
      return;
    }

    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _pickedOption = null;
        _checked = false;
      });
    } else {
      setState(() => _finished = true);
      await widget.state.recordQuizAttempt(
        subject: widget.subject,
        topic: widget.topic,
        score: _score,
        total: _questions.length,
        source: _source,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.data.profile;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: AppTheme.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppTheme.lineBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _loading
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppTheme.primaryOrange),
                    SizedBox(height: 14),
                    Text('Preparing AI practice quiz for your Class & Exam...'),
                  ],
                )
              : _finished
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.emoji_events, size: 54, color: AppTheme.primaryOrange),
                        const SizedBox(height: 10),
                        Text(
                          'Quiz Complete: $_score / ${_questions.length}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${widget.subject} · ${widget.topic} (${p.studentClass} · ${p.boardOrExam})',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.mutedInk),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.softPeach,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Score saved to your History, Parent Portal & Group Leaderboard! (+${(_score / _questions.length) >= 0.75 ? 30 : 15} Focus Coins)',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.deepOrange,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Done'),
                          ),
                        ),
                      ],
                    )
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${widget.subject} Quiz · ${p.studentClass} (${p.boardOrExam})',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.deepOrange,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(_source == 'groq' ? 'Groq AI' : 'Curriculum Bank'),
                                backgroundColor: AppTheme.softPeach,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Semantics(
                            label: 'Quiz progress',
                            value: 'Question ${_index + 1} of ${_questions.length}',
                            child: LinearProgressIndicator(
                              value: (_index + 1) / _questions.length,
                              backgroundColor: AppTheme.softPeach,
                              color: AppTheme.primaryOrange,
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Question ${_index + 1} of ${_questions.length}',
                            style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _questions[_index].question,
                            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          ..._questions[_index].options.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final opt = entry.value;
                            final isCorrect = idx == _questions[_index].correctIndex;
                            final isPicked = _pickedOption == idx;

                            Color borderColor = AppTheme.lineBorder;
                            Color bgColor = AppTheme.cardDark;
                            IconData? statusIcon;
                            Color? statusColor;
                            if (_checked) {
                              if (isCorrect) {
                                borderColor = AppTheme.success;
                                bgColor = AppTheme.success.withValues(alpha: 0.1);
                                statusIcon = Icons.check_circle;
                                statusColor = AppTheme.success;
                              } else if (isPicked) {
                                borderColor = AppTheme.danger;
                                bgColor = AppTheme.danger.withValues(alpha: 0.1);
                                statusIcon = Icons.cancel;
                                statusColor = AppTheme.danger;
                              }
                            } else if (isPicked) {
                              borderColor = AppTheme.deepOrange;
                              bgColor = AppTheme.softPeach;
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: Semantics(
                                button: true,
                                selected: isPicked,
                                enabled: !_checked,
                                label:
                                    'Option ${idx + 1}: $opt${_checked && isCorrect ? ', Correct answer' : _checked && isPicked ? ', Incorrect' : ''}',
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: _checked ? null : () => setState(() => _pickedOption = idx),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(minHeight: 48),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: bgColor,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: borderColor, width: 1.5),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(opt,
                                                style: const TextStyle(fontWeight: FontWeight.w600)),
                                          ),
                                          if (statusIcon != null) ...[
                                            const SizedBox(width: 8),
                                            Icon(statusIcon, color: statusColor, size: 20),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                          if (_checked) ...[
                            const SizedBox(height: 6),
                            Semantics(
                              container: true,
                              liveRegion: true,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.softPeach,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _questions[_index].explanation,
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Close'),
                              ),
                              FilledButton(
                                onPressed: _pickedOption == null ? null : _checkOrNext,
                                child: Text(
                                  !_checked
                                      ? 'Check Answer'
                                      : (_index + 1 < _questions.length ? 'Next' : 'Finish Quiz'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }
}
