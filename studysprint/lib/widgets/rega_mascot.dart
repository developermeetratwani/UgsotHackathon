import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/app_theme.dart';

enum RegaPose { hero, studying, shielding, cheering }

/// Cute lime-green "Rega" buddy mascot modeled after Regain's signature
/// round leaf-sprout companion with expressive eyes and mood poses.
class RegaMascot extends StatelessWidget {
  const RegaMascot({
    super.key,
    this.pose = RegaPose.studying,
    this.size = 64,
    this.semanticLabel,
  });

  final RegaPose pose;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final painter = CustomPaint(
      size: Size(size, size),
      painter: _RegaMascotPainter(pose: pose),
    );
    if (semanticLabel == null) return painter;
    return Semantics(
      image: true,
      label: semanticLabel,
      child: painter,
    );
  }
}

class _RegaMascotPainter extends CustomPainter {
  const _RegaMascotPainter({required this.pose});

  final RegaPose pose;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.56);
    final r = math.min(w, h) * 0.34;

    // Soft lime aura halo behind Rega
    final aura = Paint()
      ..color = AppTheme.regainLime.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, r * 1.18, aura);

    // Stem & leaf sprout on head
    final stemPaint = Paint()
      ..color = AppTheme.regainLimeBright
      ..strokeWidth = math.max(2.0, w * 0.045)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(center.dx, center.dy - r * 0.92),
      Offset(center.dx, center.dy - r * 1.28),
      stemPaint,
    );

    final leafPaint = Paint()..color = AppTheme.regainLime;
    final leafPath = Path()
      ..moveTo(center.dx, center.dy - r * 1.24)
      ..quadraticBezierTo(
        center.dx + r * 0.42,
        center.dy - r * 1.56,
        center.dx + r * 0.48,
        center.dy - r * 1.18,
      )
      ..quadraticBezierTo(
        center.dx + r * 0.18,
        center.dy - r * 1.05,
        center.dx,
        center.dy - r * 1.24,
      )
      ..close();
    canvas.drawPath(leafPath, leafPaint);

    // Main plump body gradient
    final bodyPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.25, -0.3),
        radius: 0.95,
        colors: [Color(0xFFA7EF84), AppTheme.regainLime, Color(0xFF56A932)],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: r * 2.05, height: r * 1.86),
        Radius.circular(r * 0.92),
      ),
      bodyPaint,
    );

    // Little stubby hands according to pose
    final limbPaint = Paint()..color = const Color(0xFF70C549);
    if (pose == RegaPose.cheering) {
      canvas.drawCircle(Offset(center.dx - r * 1.02, center.dy - r * 0.35), r * 0.22, limbPaint);
      canvas.drawCircle(Offset(center.dx + r * 1.02, center.dy - r * 0.35), r * 0.22, limbPaint);
    } else if (pose == RegaPose.shielding) {
      canvas.drawCircle(Offset(center.dx - r * 0.98, center.dy + r * 0.05), r * 0.22, limbPaint);
      canvas.drawCircle(Offset(center.dx + r * 0.98, center.dy + r * 0.05), r * 0.22, limbPaint);
    } else {
      canvas.drawCircle(Offset(center.dx - r * 0.96, center.dy + r * 0.18), r * 0.2, limbPaint);
      canvas.drawCircle(Offset(center.dx + r * 0.96, center.dy + r * 0.18), r * 0.2, limbPaint);
    }

    // Glossy eyes
    final eyePaint = Paint()..color = AppTheme.ctaInk;
    final eyeY = center.dy - r * 0.08;
    final eyeOffsetX = r * 0.36;
    final eyeR = r * 0.145;
    canvas.drawCircle(Offset(center.dx - eyeOffsetX, eyeY), eyeR, eyePaint);
    canvas.drawCircle(Offset(center.dx + eyeOffsetX, eyeY), eyeR, eyePaint);

    // Sparkle catchlights
    final shinePaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(center.dx - eyeOffsetX - eyeR * 0.3, eyeY - eyeR * 0.3),
      eyeR * 0.36,
      shinePaint,
    );
    canvas.drawCircle(
      Offset(center.dx + eyeOffsetX - eyeR * 0.3, eyeY - eyeR * 0.3),
      eyeR * 0.36,
      shinePaint,
    );

    // Cute rosy cheeks
    final cheekPaint = Paint()..color = const Color(0x55FF7B7B);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - r * 0.56, center.dy + r * 0.14),
        width: r * 0.28,
        height: r * 0.16,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + r * 0.56, center.dy + r * 0.14),
        width: r * 0.28,
        height: r * 0.16,
      ),
      cheekPaint,
    );

    // Mouth / expression
    final mouthPaint = Paint()
      ..color = AppTheme.ctaInk
      ..strokeWidth = math.max(1.8, r * 0.08)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (pose == RegaPose.shielding) {
      // Determined straight/smirk mouth + small shield badge
      canvas.drawLine(
        Offset(center.dx - r * 0.2, center.dy + r * 0.22),
        Offset(center.dx + r * 0.2, center.dy + r * 0.18),
        mouthPaint,
      );
      final shieldPaint = Paint()..color = AppTheme.crispWhite;
      final sCenter = Offset(center.dx + r * 0.85, center.dy + r * 0.45);
      final shieldPath = Path()
        ..moveTo(sCenter.dx, sCenter.dy - r * 0.28)
        ..lineTo(sCenter.dx + r * 0.26, sCenter.dy - r * 0.16)
        ..lineTo(sCenter.dx + r * 0.22, sCenter.dy + r * 0.15)
        ..lineTo(sCenter.dx, sCenter.dy + r * 0.3)
        ..lineTo(sCenter.dx - r * 0.22, sCenter.dy + r * 0.15)
        ..lineTo(sCenter.dx - r * 0.26, sCenter.dy - r * 0.16)
        ..close();
      canvas.drawPath(shieldPath, shieldPaint);
      canvas.drawPath(
        shieldPath,
        Paint()
          ..color = AppTheme.forestDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    } else {
      // Cheerful curved smile
      final smileRect = Rect.fromCenter(
        center: Offset(center.dx, center.dy + r * 0.15),
        width: r * 0.4,
        height: r * 0.28,
      );
      canvas.drawArc(smileRect, 0.15, math.pi - 0.3, false, mouthPaint);
    }

    // Little open study book if pose == studying
    if (pose == RegaPose.studying) {
      final bookRect = Rect.fromCenter(
        center: Offset(center.dx, center.dy + r * 0.72),
        width: r * 0.9,
        height: r * 0.42,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(bookRect, Radius.circular(r * 0.1)),
        Paint()..color = AppTheme.crispWhite,
      );
      canvas.drawLine(
        Offset(center.dx, bookRect.top + 2),
        Offset(center.dx, bookRect.bottom - 2),
        Paint()
          ..color = AppTheme.forestDark
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RegaMascotPainter oldDelegate) => oldDelegate.pose != pose;
}

/// Starry green-aurora & distant dark mountain ridge backdrop matching Regain's
/// calm focus atmosphere (#050505 sky -> #113601 aurora glow -> crisp horizon silhouettes).
class AuroraMountainBackdrop extends StatelessWidget {
  const AuroraMountainBackdrop({
    super.key,
    required this.child,
    this.height,
  });

  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _AuroraPainter(),
              size: Size(double.infinity, height ?? double.infinity),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = Offset.zero & size;
    canvas.drawRect(bgRect, Paint()..color = AppTheme.canvasBlack);

    // Subtle forest-green aurora radial glow near top-center
    final glowRect = Rect.fromCircle(
      center: Offset(size.width * 0.5, size.height * 0.18),
      radius: math.max(size.width, size.height) * 0.62,
    );
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppTheme.regainLime.withValues(alpha: 0.16),
            AppTheme.forestDark.withValues(alpha: 0.48),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(glowRect),
    );

    // Deterministic gentle starfield
    final starPaint = Paint()..color = AppTheme.crispWhite.withValues(alpha: 0.38);
    const stars = <(double, double, double)>[
      (0.11, 0.08, 1.4),
      (0.24, 0.15, 1.0),
      (0.37, 0.06, 1.7),
      (0.54, 0.11, 1.2),
      (0.68, 0.05, 1.5),
      (0.83, 0.14, 1.1),
      (0.91, 0.09, 1.6),
      (0.16, 0.24, 1.1),
      (0.75, 0.22, 1.3),
      (0.42, 0.20, 0.9),
    ];
    for (final (sx, sy, sr) in stars) {
      canvas.drawCircle(Offset(size.width * sx, size.height * sy), sr, starPaint);
    }

    // Layered dark mountain ridges at the bottom horizon
    final farRidge = Path()
      ..moveTo(0, size.height * 0.72)
      ..lineTo(size.width * 0.22, size.height * 0.56)
      ..lineTo(size.width * 0.48, size.height * 0.67)
      ..lineTo(size.width * 0.74, size.height * 0.52)
      ..lineTo(size.width, size.height * 0.65)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(farRidge, Paint()..color = const Color(0xFF0A1408));

    final nearRidge = Path()
      ..moveTo(0, size.height * 0.80)
      ..lineTo(size.width * 0.18, size.height * 0.68)
      ..lineTo(size.width * 0.42, size.height * 0.76)
      ..lineTo(size.width * 0.68, size.height * 0.66)
      ..lineTo(size.width * 0.88, size.height * 0.74)
      ..lineTo(size.width, size.height * 0.70)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(nearRidge, Paint()..color = AppTheme.canvasBlack.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) => false;
}
