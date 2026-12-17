import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Layered dark glass card with subtle top-lit gradient depth and optional lime accent.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.featured = false,
    this.borderRadius = 20,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final bool featured;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: featured
              ? const [Color(0xFF1A3A0E), Color(0xFF11220B), Color(0xFF0B1109)]
              : const [Color(0xFF181A17), Color(0xFF111211)],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: featured ? AppTheme.limeBorder : AppTheme.lineBorder,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Animated radial progress ring for weekly study goals and syllabus completion.
class GoalRadialRing extends StatelessWidget {
  const GoalRadialRing({
    super.key,
    required this.ratio,
    required this.label,
    this.size = 68,
  });

  final double ratio;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final clamped = ratio.clamp(0.0, 1.0);
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: clamped),
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeOutCubic,
        builder: (_, value, __) => SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RadialGaugePainter(value: value),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: size * 0.22,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.crispWhite,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadialGaugePainter extends CustomPainter {
  const _RadialGaugePainter({required this.value});

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 5;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppTheme.surfaceHigh
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    if (value > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * value,
        false,
        Paint()
          ..shader = const SweepGradient(
            startAngle: -math.pi / 2,
            endAngle: 1.5 * math.pi,
            colors: [AppTheme.brandLime, AppTheme.brandLimeBright],
          ).createShader(Rect.fromCircle(center: center, radius: radius))
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadialGaugePainter oldDelegate) => oldDelegate.value != value;
}

/// 5-pip visual confidence meter replacing plain numeric confidence badges.
class ConfidenceDotBar extends StatelessWidget {
  const ConfidenceDotBar({
    super.key,
    required this.confidence,
    required this.accent,
  });

  final int confidence;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...List.generate(5, (i) {
            final filled = i < confidence;
            return Container(
              width: 6,
              height: 6,
              margin: EdgeInsets.only(right: i == 4 ? 5 : 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? accent : AppTheme.surfaceHigher,
              ),
            );
          }),
          Text(
            '$confidence/5',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

/// Thin animated progress meter for blocked app daily budgets and goals.
class UsageMeterBar extends StatelessWidget {
  const UsageMeterBar({
    super.key,
    required this.ratio,
    required this.color,
    this.height = 4,
  });

  final double ratio;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = ratio.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: height,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: clamped),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          builder: (_, val, __) => LinearProgressIndicator(
            value: val,
            minHeight: height,
            backgroundColor: AppTheme.surfaceHigh,
            color: color,
          ),
        ),
      ),
    );
  }
}
