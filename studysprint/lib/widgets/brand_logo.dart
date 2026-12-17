import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/focus_guard.dart';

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

const Map<String, ({Color bg, Color fg, String label})> kAvatarPresets = <String, ({Color bg, Color fg, String label})>{
  'preset:lime': (bg: Color(0xFF83D65C), fg: Color(0xFF0D0D0D), label: 'Forest Lime'),
  'preset:ocean': (bg: Color(0xFF38BDF8), fg: Color(0xFF082032), label: 'Ocean Sky'),
  'preset:gold': (bg: Color(0xFFFCBB00), fg: Color(0xFF1A1200), label: 'Sun Gold'),
  'preset:violet': (bg: Color(0xFFA78BFA), fg: Color(0xFF140D2B), label: 'Dusk Violet'),
  'preset:coral': (bg: Color(0xFFFF7B7B), fg: Color(0xFF2B0909), label: 'Coral Flame'),
};

/// Circular student/parent profile avatar supporting uploaded photos or preset themes.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.avatarData,
    this.size = 40,
  });

  final String name;
  final String? avatarData;
  final double size;

  Uint8List? _decodeDataUri(String? raw) {
    if (raw == null || !raw.startsWith('data:image')) return null;
    final comma = raw.indexOf(',');
    if (comma < 0 || comma + 1 >= raw.length) return null;
    try {
      return base64Decode(raw.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _decodeDataUri(avatarData);
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'S';
    final preset = kAvatarPresets[avatarData] ?? kAvatarPresets['preset:lime']!;

    if (bytes != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.brandLime, width: 1.5),
          image: DecorationImage(
            image: MemoryImage(bytes),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: preset.bg,
        border: Border.all(color: AppTheme.lineBorder),
      ),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.44,
          fontWeight: FontWeight.w900,
          color: preset.fg,
        ),
      ),
    );
  }
}

/// Interactive avatar chooser allowing photo upload + 5 crisp color themes.
class AvatarPickerRow extends StatelessWidget {
  const AvatarPickerRow({
    super.key,
    required this.name,
    required this.avatarData,
    required this.onChanged,
  });

  final String name;
  final String? avatarData;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.lineBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(name: name, avatarData: avatarData, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await FocusGuardPlatform.pickAvatarImage();
                        if (picked != null && picked.isNotEmpty) {
                          onChanged(picked);
                        }
                      },
                      icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                      label: Text(
                        (avatarData != null && avatarData!.startsWith('data:image'))
                            ? 'Change Photo'
                            : 'Add Photo',
                      ),
                    ),
                    if (avatarData != null && avatarData!.startsWith('data:image'))
                      TextButton(
                        onPressed: () => onChanged('preset:lime'),
                        child: const Text('Remove'),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kAvatarPresets.entries.map((entry) {
              final selected = avatarData == entry.key || (avatarData == null && entry.key == 'preset:lime');
              return Semantics(
                button: true,
                selected: selected,
                label: 'Select ${entry.value.label} avatar style',
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onChanged(entry.key),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: entry.value.bg,
                          border: Border.all(
                            color: selected ? AppTheme.crispWhite : Colors.transparent,
                            width: 2.2,
                          ),
                        ),
                        child: selected
                            ? Icon(Icons.check, size: 16, color: entry.value.fg)
                            : null,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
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
    return RepaintBoundary(
      child: DecoratedBox(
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
      ),
    );
  }
}
