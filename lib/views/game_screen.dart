import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/game_controller.dart';
import '../controllers/progress_controller.dart';
import '../models/game_phase.dart';
import '../theme/app_theme.dart';
import 'widgets/disk_widget.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key, required this.args});

  final GameSessionArgs args;

  void _maybeHaptic(WidgetRef ref) {
    if (ref.read(progressControllerProvider).hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameControllerProvider(args));
    final controller = ref.read(gameControllerProvider(args).notifier);
    final accent = game.mode.accentColor;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _GameHeader(
              game: game,
              accent: accent,
              onRestart: () {
                _maybeHaptic(ref);
                controller.restartLevel();
              },
              onHome: () => Navigator.of(context).pop(),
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
                        _PlayAreaBackground(phase: game.phase, accent: accent),
                        ...game.disks.asMap().entries.map(
                              (entry) => DiskWidget(
                                disk: entry.value,
                                showNumber: game.showNumbers,
                                animationDelay: entry.key,
                                accent: accent,
                                onTap: () {
                                  _maybeHaptic(ref);
                                  controller.onDiskTap(entry.value);
                                },
                              ),
                            ),
                        if (game.showRetry)
                          _RetryOverlay(
                            accent: accent,
                            onRetry: controller.retryLevel,
                            onHome: () => Navigator.of(context).pop(),
                          ),
                        if (game.phase == GamePhase.completed)
                          _CompletionOverlay(
                            game: game,
                            accent: accent,
                            onNext: controller.nextLevel,
                            onHome: () => Navigator.of(context).pop(),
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
    required this.accent,
    required this.onRestart,
    required this.onHome,
  });

  final GameState game;
  final Color accent;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final phaseLabel = switch (game.phase) {
      GamePhase.memorizing => 'Memorize the numbers',
      GamePhase.action => game.orderHint,
      GamePhase.completed => 'Level complete!',
      GamePhase.failed => 'Out of lives',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onHome,
            tooltip: 'Back to home',
            icon: const Icon(Icons.home_rounded, color: AppTheme.textMuted),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.isDaily
                      ? '${game.mode.shortLabel} · Lv ${game.level}'
                      : '${game.mode.shortLabel} · Level ${game.level}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: accent,
                        fontSize: 20,
                      ),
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
            accent: accent,
          ),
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
    required this.accent,
  });

  final int seconds;
  final bool visible;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.timer_outlined, size: 18, color: accent),
            const SizedBox(width: 6),
            Text(
              '${seconds}s',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: accent,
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
              style: const TextStyle(
                color: AppTheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayAreaBackground extends StatelessWidget {
  const _PlayAreaBackground({
    required this.phase,
    required this.accent,
  });

  final GamePhase phase;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final borderColor = switch (phase) {
      GamePhase.memorizing => accent.withValues(alpha: 0.3),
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
  const _RetryOverlay({
    required this.accent,
    required this.onRetry,
    required this.onHome,
  });

  final Color accent;
  final VoidCallback onRetry;
  final VoidCallback onHome;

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
              const Icon(
                Icons.heart_broken_rounded,
                color: AppTheme.error,
                size: 64,
              ),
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
                style: ElevatedButton.styleFrom(backgroundColor: accent),
                child: const Text('Retry Level'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: onHome,
                child: const Text('Back to Home'),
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
    required this.game,
    required this.accent,
    required this.onNext,
    required this.onHome,
  });

  final GameState game;
  final Color accent;
  final VoidCallback onNext;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final title = game.isDaily
        ? 'Daily challenge complete'
        : (game.isLastLevel
            ? 'You finished all 50 levels!'
            : 'Level ${game.level} complete');

    return Positioned.fill(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 350),
        builder: (context, value, child) {
          return Opacity(opacity: value, child: child);
        },
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: AppTheme.background.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.success,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Score ${game.score} · Lives left ${game.lives}'
                '${game.isPerfectClear ? ' · Perfect' : ''}',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (game.mode.hasLevelProgression && !game.isLastLevel)
                ElevatedButton(
                  onPressed: onNext,
                  style: ElevatedButton.styleFrom(backgroundColor: accent),
                  child: const Text('Next Level'),
                )
              else
                Text(
                  game.isDaily ? 'Come back tomorrow!' : 'Recall master!',
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 16,
                  ),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: onHome,
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
