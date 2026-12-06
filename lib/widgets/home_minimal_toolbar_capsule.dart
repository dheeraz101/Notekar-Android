import 'package:flutter/cupertino.dart';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/adaptive_engine.dart';
import 'package:notekar/widgets/pressable_scale.dart';

/// Minimal, floating capsule toolbar for the Home Screen.
class HomeMinimalToolbarCapsule extends StatelessWidget {
  const HomeMinimalToolbarCapsule({
    super.key,
    required this.palette,
    required this.mode,
    required this.enableTranslucency,
    required this.onToggleMode,
    required this.onOpenHistory,
    required this.onOpenSettings,
    this.isSessionActive = false,
    this.isPaused = false,
    this.onTogglePause,
  });

  final Palette palette;
  final String mode;
  final bool enableTranslucency;
  final VoidCallback onToggleMode;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenSettings;
  final bool isSessionActive;
  final bool isPaused;
  final VoidCallback? onTogglePause;

  @override
  Widget build(BuildContext context) {
    final isLight = !palette.isDark;
    final iconColor = palette.text;
    final secondaryIconColor = palette.text2;
    final useGlassBlur =
        enableTranslucency &&
        AdaptiveEngine().supportsBlur &&
        palette.name != 'matrix' &&
        palette.name != 'eink' &&
        !MediaQuery.highContrastOf(context) &&
        !MediaQuery.disableAnimationsOf(context);

    final pillContent = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: palette.surface2.withValues(
          alpha: useGlassBlur ? (isLight ? 0.82 : 0.72) : 0.96,
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isLight
              ? const Color(0xFFD1D1D6).withValues(alpha: 0.85)
              : palette.border.withValues(alpha: 0.35),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isLight ? 0.14 : 0.12),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PressableScale(
            onTap: isSessionActive && onTogglePause != null
                ? onTogglePause!
                : onToggleMode,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Icon(
                  isSessionActive
                      ? (isPaused
                            ? CupertinoIcons.play_fill
                            : CupertinoIcons.pause_fill)
                      : (mode == 'single'
                            ? CupertinoIcons.circle_fill
                            : CupertinoIcons.infinite),
                  size: 18,
                  color: isSessionActive
                      ? (isPaused ? palette.orange : palette.text)
                      : palette.accent,
                ),
              ),
            ),
          ),
          Container(
            width: 0.5,
            height: 16,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            color: palette.border.withValues(alpha: 0.5),
          ),
          PressableScale(
            onTap: onOpenHistory,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Icon(CupertinoIcons.clock, size: 18, color: iconColor),
              ),
            ),
          ),
          Container(
            width: 0.5,
            height: 16,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            color: palette.border.withValues(alpha: 0.5),
          ),
          PressableScale(
            onTap: onOpenSettings,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Icon(
                  CupertinoIcons.settings,
                  size: 18,
                  color: secondaryIconColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: useGlassBlur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: pillContent,
            )
          : pillContent,
    );
  }
}
