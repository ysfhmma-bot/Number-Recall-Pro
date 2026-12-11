import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/game_controller.dart';
import '../controllers/progress_controller.dart';
import '../models/achievement.dart';
import '../models/daily_challenge.dart';
import '../models/game_mode.dart';
import '../theme/app_theme.dart';
import 'achievements_screen.dart';
import 'game_screen.dart';
import 'mode_select_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'widgets/onboarding_sheet.dart';


class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showOnboardingIfNeeded(context, ref);
    });
  }

  Future<void> _openGame({
    required GameMode mode,
    required int level,
    DailyChallengeConfig? daily,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          args: GameSessionArgs(mode: mode, level: level, daily: daily),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressControllerProvider);
    final daily = DailyChallengeConfig.forDate(DateTime.now());
    final dailyDone = progress.isDailyCompletedFor(daily.dateKey);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/icons/app_icon.png',
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Number Recall Pro',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Memorize. Recall. Master.',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.settings_rounded, color: AppTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _HomeCard(
              accent: AppTheme.accent,
              icon: Icons.play_arrow_rounded,
              title: 'Continue Classic',
              subtitle: 'Resume at level ${progress.highestClassic}',
              onTap: () => _openGame(
                mode: GameMode.classic,
                level: progress.highestClassic,
              ),
            ),
            const SizedBox(height: 12),
            _HomeCard(
              accent: AppTheme.accent,
              icon: Icons.grid_view_rounded,
              title: 'Play Modes',
              subtitle: 'Classic · Reverse · Speed Rush',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ModeSelectScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _HomeCard(
              accent: AppTheme.dailyAccent,
              icon: Icons.today_rounded,
              title: 'Daily Challenge',
              subtitle: dailyDone
                  ? 'Completed for ${daily.dateKey}'
                  : '${daily.diskCount} disks · ${daily.memorizationSeconds}s · today',
              trailing: dailyDone
                  ? const Icon(Icons.check_circle, color: AppTheme.success)
                  : null,
              onTap: dailyDone
                  ? null
                  : () => _openGame(
                        mode: GameMode.daily,
                        level: daily.levelLabel,
                        daily: daily,
                      ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _HomeCard(
                    accent: AppTheme.reverseAccent,
                    icon: Icons.bar_chart_rounded,
                    title: 'Stats',
                    subtitle: '${progress.levelsCleared} clears',
                    compact: true,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const StatsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _HomeCard(
                    accent: AppTheme.speedAccent,
                    icon: Icons.emoji_events_rounded,
                    title: 'Achievements',
                    subtitle:
                        '${progress.unlockedAchievements.length}/${kAchievements.length}',
                    compact: true,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AchievementsScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.surface.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppTheme.accent.withValues(alpha: 0.2),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Today at a glance',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Build streaks across Classic, Reverse, and Speed Rush. '
                    'Come back daily for a seeded challenge that changes every day.',
                    style: TextStyle(color: AppTheme.textMuted, height: 1.45),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.accent,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    this.compact = false,
  });

  final Color accent;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: EdgeInsets.all(compact ? 16 : 18),
          decoration: BoxDecoration(
            color: AppTheme.surface.withValues(alpha: enabled ? 0.95 : 0.55),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Container(
                width: compact ? 40 : 46,
                height: compact ? 40 : 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: compact ? 15 : 17,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
              if (trailing == null && enabled)
                Icon(Icons.chevron_right_rounded, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
