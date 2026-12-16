import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Bespoke StudySprint brand mark using the app's official dark-forest & lime icon.
class StudySprintLogo extends StatelessWidget {
  const StudySprintLogo({
    super.key,
    this.size = 44,
    this.semanticLabel,
    this.showBorder = true,
  });

  final double size;
  final String? semanticLabel;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final radius = (size * 0.26).clamp(6.0, 20.0);
    final widget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF081106),
        borderRadius: BorderRadius.circular(radius),
        border: showBorder ? Border.all(color: AppTheme.limeBorder, width: 1.2) : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: Image.asset(
          'assets/images/logo.jpg',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
    if (semanticLabel == null) return widget;
    return Semantics(
      image: true,
      label: semanticLabel,
      child: widget,
    );
  }
}

/// Calm nocturnal forest-gradient backdrop for auth and focus overlays.
class FocusBackdrop extends StatelessWidget {
  const FocusBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.7),
          radius: 1.15,
          colors: [
            Color(0xFF132D09),
            Color(0xFF081006),
            AppTheme.canvasBlack,
          ],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: child,
    );
  }
}
