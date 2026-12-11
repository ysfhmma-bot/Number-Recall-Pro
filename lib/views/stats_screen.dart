import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/progress_controller.dart';
import '../theme/app_theme.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stats'),
        backgroundColor: AppTheme.background,
        foregroundColor: AppTheme.textPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          _StatGrid(
            items: [
              _StatItem('Games played', '${p.gamesPlayed}'),
              _StatItem('Levels cleared', '${p.levelsCleared}'),
              _StatItem('Wins', '${p.wins}'),
              _StatItem('Perfect clears', '${p.perfectClears}'),
              _StatItem('Current streak', '${p.currentStreak}'),
              _StatItem('Best streak', '${p.bestStreak}'),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Best levels by mode',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _ModeStat(
            label: 'Classic',
            value: 'Level ${p.highestClassic}',
            color: AppTheme.accent,
          ),
          _ModeStat(
            label: 'Reverse',
            value: 'Level ${p.highestReverse}',
            color: AppTheme.reverseAccent,
          ),
          _ModeStat(
            label: 'Speed Rush',
            value: 'Level ${p.highestSpeed}',
            color: AppTheme.speedAccent,
          ),
          const SizedBox(height: 20),
          const Text(
            'Daily challenge',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _ModeStat(
            label: 'Current daily streak',
            value: '${p.dailyStreak}',
            color: AppTheme.dailyAccent,
          ),
          _ModeStat(
            label: 'Best daily streak',
            value: '${p.bestDailyStreak}',
            color: AppTheme.dailyAccent,
          ),
          if (p.dailyCompletedDate != null)
            _ModeStat(
              label: 'Last completed',
              value: p.dailyCompletedDate!,
              color: AppTheme.dailyAccent,
            ),
        ],
      ),
    );
  }
}

class _StatItem {
  const _StatItem(this.label, this.value);
  final String label;
  final String value;
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.items});

  final List<_StatItem> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items.map((item) {
        return SizedBox(
          width: (MediaQuery.sizeOf(context).width - 52) / 2,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.accent.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.label,
                  style: const TextStyle(color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ModeStat extends StatelessWidget {
  const _ModeStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppTheme.textMuted),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
