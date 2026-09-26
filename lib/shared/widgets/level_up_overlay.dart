import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_di/just_di.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/leveling/xp_engine.dart';
import '../../l10n/l10n.dart';

/// Shows a "Level up!" banner above every screen whenever the player level
/// rises, then clears [XpEngine.leveledUp].
class LevelUpOverlay extends StatefulWidget {
  const LevelUpOverlay({super.key, required this.child});

  final Widget child;

  @override
  State<LevelUpOverlay> createState() => _LevelUpOverlayState();
}

class _LevelUpOverlayState extends State<LevelUpOverlay> {
  final XpEngine _xp = JustDi.get<XpEngine>();
  Timer? _hideTimer;
  int? _shownLevel;

  @override
  void initState() {
    super.initState();
    _xp.leveledUp.addListener(_onLevelUp);
  }

  @override
  void dispose() {
    _xp.leveledUp.removeListener(_onLevelUp);
    _hideTimer?.cancel();
    super.dispose();
  }

  void _onLevelUp() {
    if (!_xp.leveledUp.value) return;
    _xp.acknowledgeLevelUp();
    setState(() => _shownLevel = _xp.progress.value.level);
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _shownLevel = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final level = _shownLevel;
    return Stack(
      children: [
        widget.child,
        Positioned(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: MediaQuery.paddingOf(context).top + AppSpacing.md,
          child: IgnorePointer(
            ignoring: level == null,
            child: AnimatedSlide(
              offset: level == null ? const Offset(0, -2) : Offset.zero,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              child: AnimatedOpacity(
                opacity: level == null ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  color: AppColors.primary,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: AppColors.onColor,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            level == null
                                ? ''
                                : context.l10n.sharedLevelUpBanner(level),
                            style: const TextStyle(
                              color: AppColors.onColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
