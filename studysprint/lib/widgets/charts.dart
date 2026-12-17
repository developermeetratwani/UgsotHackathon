import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/date_utils.dart';
import '../models/study_models.dart';
import '../services/analytics_engine.dart';

/// Responsive horizontal bar chart of study minutes per subject.
class SubjectHoursChart extends StatefulWidget {
  const SubjectHoursChart({super.key, required this.stats});

  final List<SubjectStat> stats;

  @override
  State<SubjectHoursChart> createState() => _SubjectHoursChartState();
}

class _SubjectHoursChartState extends State<SubjectHoursChart> {
  bool _last7Only = true;

  @override
  Widget build(BuildContext context) {
    final items = widget.stats
        .where((s) => (_last7Only ? s.last7DaysMinutes : s.totalMinutes) > 0)
        .toList()
      ..sort((a, b) {
        final av = _last7Only ? a.last7DaysMinutes : a.totalMinutes;
        final bv = _last7Only ? b.last7DaysMinutes : b.totalMinutes;
        return bv.compareTo(av);
      });

    final maxMins = items.isEmpty
        ? 1
        : items
            .map((e) => _last7Only ? e.last7DaysMinutes : e.totalMinutes)
            .reduce(math.max);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Study Time per Subject',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('7 Days')),
                    ButtonSegment(value: false, label: Text('All Time')),
                  ],
                  selected: <bool>{_last7Only},
                  onSelectionChanged: (v) => setState(() => _last7Only = v.first),
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No study sessions in this range yet.',
                    style: TextStyle(color: AppTheme.mutedInk),
                  ),
                ),
              )
            else
              ...items.map((stat) {
                final mins = _last7Only ? stat.last7DaysMinutes : stat.totalMinutes;
                final ratio = (mins / maxMins).clamp(0.05, 1.0);
                final confColor = stat.avgConfidence <= 2.4
                    ? AppTheme.danger
                    : stat.avgConfidence < 3.6
                        ? AppTheme.warning
                        : AppTheme.success;

                return MergeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                stat.subject,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: confColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Conf ${stat.avgConfidence.toStringAsFixed(1)}/5',
                                      style: TextStyle(
                                        color: confColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    StudyDateUtils.formatMinutesCompact(mins),
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: ratio),
                            duration: const Duration(milliseconds: 380),
                            curve: Curves.easeOutCubic,
                            builder: (_, animatedVal, __) => LinearProgressIndicator(
                              value: animatedVal,
                              minHeight: 11,
                              backgroundColor: AppTheme.softPeach,
                              color: AppTheme.primaryOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

/// 7-day daily study minutes vertical bar chart using CustomPainter.
class DailyStudyChart extends StatelessWidget {
  const DailyStudyChart({
    super.key,
    required this.points,
    required this.todayIso,
  });

  final List<DailyStudyPoint> points;
  final String todayIso;

  @override
  Widget build(BuildContext context) {
    final maxMins = points.isEmpty
        ? 60
        : math.max(60, points.map((p) => p.minutes).reduce(math.max));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Last 7 Days Activity',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Today + previous 6 calendar days',
              style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(46) + 92,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: points.map((pt) {
                  final parsed = StudyDateUtils.parseStrictDate(pt.dateIso);
                  const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                  final label = parsed == null ? '?' : weekdays[parsed.weekday - 1];
                  final isToday = pt.dateIso == todayIso;
                  final barHeight = pt.minutes == 0 ? 6.0 : (pt.minutes / maxMins) * 86.0;

                  return Expanded(
                    child: MergeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                pt.minutes > 0 ? '${pt.minutes}m' : '0',
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                                  color: isToday ? AppTheme.deepOrange : AppTheme.mutedInk,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              height: barHeight,
                              decoration: BoxDecoration(
                                color: pt.minutes == 0
                                    ? AppTheme.softPeach
                                    : isToday
                                        ? AppTheme.deepOrange
                                        : AppTheme.primaryOrange,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                isToday ? 'Today' : label,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                                  color: isToday ? AppTheme.deepOrange : AppTheme.mutedInk,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Confidence progression line chart across chronological study sessions.
class ConfidenceTrendChart extends StatefulWidget {
  const ConfidenceTrendChart({
    super.key,
    required this.sessions,
    required this.subjects,
  });

  final List<StudySession> sessions;
  final List<String> subjects;

  @override
  State<ConfidenceTrendChart> createState() => _ConfidenceTrendChartState();
}

class _ConfidenceTrendChartState extends State<ConfidenceTrendChart> {
  String _selectedSubject = 'All';

  @override
  Widget build(BuildContext context) {
    final options = <String>['All', ...widget.subjects];
    if (!options.contains(_selectedSubject)) _selectedSubject = 'All';

    final filtered = widget.sessions.where((s) {
      if (_selectedSubject == 'All') return true;
      return s.subject.toLowerCase() == _selectedSubject.toLowerCase();
    }).toList()
      ..sort((a, b) {
        final d = a.date.compareTo(b.date);
        return d != 0 ? d : a.createdAt.compareTo(b.createdAt);
      });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Confidence Trend (1–5)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Semantics(
                  label: 'Filter confidence trend by subject',
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: DropdownButton<String>(
                      value: _selectedSubject,
                      isExpanded: true,
                      items: options
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedSubject = v);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 130,
              width: double.infinity,
              child: filtered.isEmpty
                  ? const Center(
                      child: Text(
                        'Log sessions to visualize confidence growth.',
                        style: TextStyle(color: AppTheme.mutedInk),
                      ),
                    )
                  : Semantics(
                      label: 'Confidence trend chart for $_selectedSubject',
                      value:
                          '${filtered.length} sessions, latest ${filtered.last.confidence} out of 5',
                      child: ExcludeSemantics(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _LineChartPainter(
                              values: filtered.map((e) => e.confidence.toDouble()).toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({required this.values});

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppTheme.cardBorder
      ..strokeWidth = 1;

    const topPad = 12.0;
    const bottomPad = 14.0;
    const sidePad = 24.0;
    final usableH = size.height - topPad - bottomPad;
    final usableW = math.max(10.0, size.width - sidePad * 2);

    // Draw horizontal guides for ratings 1, 3, 5.
    for (final rating in [1.0, 3.0, 5.0]) {
      final y = topPad + usableH * (1 - (rating - 1) / 4);
      canvas.drawLine(Offset(sidePad, y), Offset(size.width - 8, y), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: rating.toInt().toString(),
          style: const TextStyle(fontSize: 10, color: AppTheme.mutedInk),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(4, y - 6));
    }

    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? sidePad + usableW / 2
          : sidePad + (i / (values.length - 1)) * usableW;
      final y = topPad + usableH * (1 - ((values[i] - 1) / 4).clamp(0.0, 1.0));
      points.add(Offset(x, y));
    }

    if (points.length >= 2) {
      final areaPath = Path()
        ..moveTo(points.first.dx, topPad + usableH)
        ..lineTo(points.first.dx, points.first.dy);
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
        areaPath.lineTo(points[i].dx, points[i].dy);
      }
      areaPath
        ..lineTo(points.last.dx, topPad + usableH)
        ..close();

      canvas.drawPath(
        areaPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.brandLime.withValues(alpha: 0.25),
              Colors.transparent,
            ],
          ).createShader(Rect.fromLTWH(sidePad, topPad, usableW, usableH)),
      );

      final linePaint = Paint()
        ..color = AppTheme.brandLime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, linePaint);
    }

    final dotFill = Paint()..color = AppTheme.canvasBlack;
    final dotStroke = Paint()
      ..color = AppTheme.brandLime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;

    for (final p in points) {
      canvas.drawCircle(p, 5, dotFill);
      canvas.drawCircle(p, 5, dotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => oldDelegate.values != values;
}

/// Circular progress ring painter for StudySprint Focus Timer.
class PomodoroRingPainter extends CustomPainter {
  PomodoroRingPainter({required this.progress, required this.active});

  final double progress;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;

    if (active) {
      final glowPaint = Paint()
        ..color = AppTheme.brandLime.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
        ..strokeWidth = 18;
      canvas.drawCircle(center, radius, glowPaint);
    }

    final trackPaint = Paint()
      ..color = AppTheme.surfaceHigh
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [AppTheme.brandLime, AppTheme.crispWhite, AppTheme.brandLime],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 11;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant PomodoroRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.active != active;
}
