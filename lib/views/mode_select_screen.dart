import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/game_controller.dart';
import '../controllers/progress_controller.dart';
import '../models/game_mode.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';

class ModeSelectScreen extends ConsumerWidget {
  const ModeSelectScreen({super.key});

  Future<void> _open(
    BuildContext context,
    WidgetRef ref, {
    required GameMode mode,
  }) {
    final progress = ref.read(progressControllerProvider);
    final level = progress.highestFor(mode);

    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          args: GameSessionArgs(mode: mode, level: level),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressControllerProvider);
    const modes = [GameMode.classic, GameMode.reverse, GameMode.speedRush];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Play Modes'),
        backgroundColor: AppTheme.background,
        foregroundColor: AppTheme.textPrimary,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        itemCount: modes.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final mode = modes[index];
          final highest = progress.highestFor(mode);
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _open(context, ref, mode: mode),
              borderRadius: BorderRadius.circular(18),
              child: Ink(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: mode.accentColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: mode.accentColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(mode.icon, color: mode.accentColor),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mode.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            mode.subtitle,
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Unlocked level $highest / 50',
                            style: TextStyle(
                              color: mode.accentColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: mode.accentColor),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
