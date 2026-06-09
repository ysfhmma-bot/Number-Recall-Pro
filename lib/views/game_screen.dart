import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/game_controller.dart';
import '../../models/game_phase.dart';
import '../../theme/app_theme.dart';
import 'widgets/disk_widget.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _GameHeader(
              game: game,
              onRestart: controller.restartLevel,
            ),
            if (game.failureMessage != null && !game.showRetry)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _StatusBanner(message: game.failureMessage!),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final playArea = Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      controller.updatePlayArea(playArea);
                    });

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _PlayAreaBackground(phase: game.phase),
                        ...game.disks.asMap().entries.map(
                              (entry) => DiskWidget(
                                disk: entry.value,
                                showNumber: game.showNumbers,
                                animationDelay: entry.key,
                                onTap: () =>
                                    controller.onDiskTap(entry.value),
                              ),
                            ),
                        if (game.showRetry)
                          _RetryOverlay(onRetry: controller.retryLevel),
                        if (game.phase == GamePhase.completed)
                          _CompletionOverlay(
                            level: game.level,
                            isLastLevel: game.isLastLevel,
                            onNext: controller.nextLevel,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameHeader extends StatelessWidget {
  const _GameHeader({
    required this.game,
    required this.onRestart,
  });

  final GameState game;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final phaseLabel = switch (game.phase) {
      GamePhase.memorizing => 'Memorize the numbers',
      GamePhase.action => 'Tap in order: ${game.nextExpectedNumber}',
      GamePhase.completed => 'Level complete!',
      GamePhase.failed => 'Out of lives',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level ${game.level}',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  phaseLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          _LivesIndicator(lives: game.lives),
          const SizedBox(width: 8),
          _TimerBadge(
            seconds: game.remainingSeconds,
            visible: game.phase == GamePhase.memorizing,
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: onRestart,
            tooltip: 'Restart level',
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}

class _LivesIndicator extends StatelessWidget {
  const _LivesIndicator({required this.lives});

  final int lives;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(GameState.maxLives, (index) {
        final isActive = index < lives;
        return Padding(
          padding: EdgeInsets.only(left: index == 0 ? 0 : 4),
          child: Icon(
            isActive ? Icons.favorite : Icons.favorite_border,
            size: 22,
            color: isActive ? AppTheme.error : AppTheme.textMuted,
          ),
        );
      }),
    );
  }
}

class _TimerBadge extends StatelessWidget {
  const _TimerBadge({
    required this.seconds,
    required this.visible,
  });

  final int seconds;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.accent.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.timer_outlined, size: 18, color: AppTheme.accent),
            const SizedBox(width: 6),
            Text(
              '${seconds}s',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.error.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.error, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppTheme.error, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayAreaBackground extends StatelessWidget {
  const _PlayAreaBackground({required this.phase});

  final GamePhase phase;

  @override
  Widget build(BuildContext context) {
    final borderColor = switch (phase) {
      GamePhase.memorizing => AppTheme.accent.withValues(alpha: 0.25),
      GamePhase.action => AppTheme.accentSecondary.withValues(alpha: 0.2),
      GamePhase.completed => AppTheme.success.withValues(alpha: 0.3),
      GamePhase.failed => AppTheme.error.withValues(alpha: 0.25),
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 1.5),
      ),
    );
  }
}

class _RetryOverlay extends StatelessWidget {
  const _RetryOverlay({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 350),
        builder: (context, value, child) {
          return Opacity(opacity: value, child: child);
        },
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.background.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.heart_broken_rounded, color: AppTheme.error, size: 64),
              const SizedBox(height: 16),
              Text(
                'Out of lives',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap Retry to restart this level',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Retry Level'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletionOverlay extends StatelessWidget {
  const _CompletionOverlay({
    required this.level,
    required this.isLastLevel,
    required this.onNext,
  });

  final int level;
  final bool isLastLevel;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 350),
        builder: (context, value, child) {
          return Opacity(opacity: value, child: child);
        },
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.background.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 64),
              const SizedBox(height: 16),
              Text(
                isLastLevel ? 'You finished all 50 levels!' : 'Level $level complete',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (!isLastLevel)
                ElevatedButton(
                  onPressed: onNext,
                  child: const Text('Next Level'),
                )
              else
                const Text(
                  'Memory master!',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 16),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
