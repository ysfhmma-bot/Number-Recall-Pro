import 'package:flutter/material.dart';

import '../../controllers/game_controller.dart';
import '../../models/disk_model.dart';
import '../../theme/app_theme.dart';

class DiskWidget extends StatelessWidget {
  const DiskWidget({
    super.key,
    required this.disk,
    required this.showNumber,
    required this.onTap,
    this.accent = AppTheme.accent,
    this.animationDelay = 0,
  });

  final DiskModel disk;
  final bool showNumber;
  final VoidCallback onTap;
  final Color accent;
  final int animationDelay;

  @override
  Widget build(BuildContext context) {
    final diameter = GameController.diskDiameter;
    final half = diameter / 2;

    Color diskColor = AppTheme.surface;
    Color borderColor = accent.withValues(alpha: 0.55);

    if (disk.isWrong) {
      diskColor = AppTheme.error.withValues(alpha: 0.35);
      borderColor = AppTheme.error;
    } else if (disk.isTapped) {
      diskColor = AppTheme.success.withValues(alpha: 0.35);
      borderColor = AppTheme.success;
    }

    return Positioned(
      left: disk.position.dx - half,
      top: disk.position.dy - half,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 400 + animationDelay * 80),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: diskColor,
              border: Border.all(color: borderColor, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: borderColor.withValues(alpha: 0.35),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Center(
              child: AnimatedOpacity(
                opacity: showNumber ? 1 : 0,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeInOut,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: disk.number >= 10 ? 22 : 28,
                    fontWeight: FontWeight.w800,
                    color: disk.isWrong
                        ? AppTheme.error
                        : disk.isTapped
                            ? AppTheme.success
                            : AppTheme.textPrimary,
                  ),
                  child: Text('${disk.number}'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
