import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/achievement.dart';
import '../models/daily_challenge.dart';
import '../models/game_mode.dart';
import '../models/player_progress.dart';
import '../services/progress_service.dart';

final progressServiceProvider = Provider<ProgressService>((ref) {
  throw UnimplementedError('ProgressService must be overridden in main()');
});

final progressControllerProvider =
    StateNotifierProvider<ProgressController, PlayerProgress>((ref) {
  final service = ref.watch(progressServiceProvider);
  return ProgressController(service);
});

class ProgressController extends StateNotifier<PlayerProgress> {
  ProgressController(this._service) : super(_service.load());

  final ProgressService _service;

  Future<void> _persist(PlayerProgress next) async {
    state = next;
    await _service.save(next);
  }

  Future<void> setHapticsEnabled(bool enabled) {
    return _persist(state.copyWith(hapticsEnabled: enabled));
  }

  Future<void> markOnboardingSeen() {
    return _persist(state.copyWith(hasSeenOnboarding: true));
  }

  Future<List<AchievementId>> recordLevelOutcome({
    required GameMode mode,
    required int level,
    required bool won,
    required bool perfect,
    String? dailyDateKey,
  }) async {
    var next = state.copyWith(gamesPlayed: state.gamesPlayed + 1);
    final newlyUnlocked = <AchievementId>{};

    if (!won) {
      next = next.copyWith(currentStreak: 0);
      await _persist(next);
      return const [];
    }

    final streak = next.currentStreak + 1;
    next = next.copyWith(
      levelsCleared: next.levelsCleared + 1,
      wins: next.wins + 1,
      currentStreak: streak,
      bestStreak: streak > next.bestStreak ? streak : next.bestStreak,
      perfectClears: perfect ? next.perfectClears + 1 : next.perfectClears,
    );

    switch (mode) {
      case GameMode.classic:
        next = next.copyWith(
          highestClassic: level >= next.highestClassic
              ? (level < 50 ? level + 1 : 50)
              : next.highestClassic,
        );
      case GameMode.reverse:
        next = next.copyWith(
          highestReverse: level >= next.highestReverse
              ? (level < 50 ? level + 1 : 50)
              : next.highestReverse,
        );
      case GameMode.speedRush:
        next = next.copyWith(
          highestSpeed: level >= next.highestSpeed
              ? (level < 50 ? level + 1 : 50)
              : next.highestSpeed,
        );
      case GameMode.daily:
        final dateKey =
            dailyDateKey ?? DailyChallengeConfig.dateKeyFor(DateTime.now());
        next = _applyDailyWin(next, dateKey);
    }

    newlyUnlocked.addAll(_evaluateAchievements(next, mode, level, perfect));
    if (newlyUnlocked.isNotEmpty) {
      next = next.copyWith(
        unlockedAchievements: {
          ...next.unlockedAchievements,
          ...newlyUnlocked,
        },
      );
    }

    await _persist(next);
    return newlyUnlocked.toList();
  }

  PlayerProgress _applyDailyWin(PlayerProgress current, String dateKey) {
    if (current.dailyCompletedDate == dateKey) {
      return current;
    }

    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayKey = DailyChallengeConfig.dateKeyFor(yesterday);
    final continued = current.dailyCompletedDate == yesterdayKey;
    final streak = continued ? current.dailyStreak + 1 : 1;

    return current.copyWith(
      dailyCompletedDate: dateKey,
      dailyStreak: streak,
      bestDailyStreak:
          streak > current.bestDailyStreak ? streak : current.bestDailyStreak,
    );
  }

  Set<AchievementId> _evaluateAchievements(
    PlayerProgress progress,
    GameMode mode,
    int level,
    bool perfect,
  ) {
    final unlocked = <AchievementId>{};

    void maybe(AchievementId id, bool condition) {
      if (condition && !progress.unlockedAchievements.contains(id)) {
        unlocked.add(id);
      }
    }

    maybe(AchievementId.firstClear, progress.levelsCleared >= 1);
    maybe(AchievementId.level10, progress.highestClassic >= 10);
    maybe(AchievementId.level25, progress.highestClassic >= 25);
    maybe(AchievementId.level50, progress.highestClassic >= 50);
    maybe(AchievementId.reverseStarter, mode == GameMode.reverse);
    maybe(AchievementId.speedStarter, mode == GameMode.speedRush);
    maybe(AchievementId.dailyClear, mode == GameMode.daily);
    maybe(AchievementId.dailyStreak3, progress.dailyStreak >= 3);
    maybe(AchievementId.perfectLevel, perfect);

    // Also unlock historical thresholds if already met before checks.
    maybe(AchievementId.level10, level >= 10 && mode == GameMode.classic);
    maybe(AchievementId.level25, level >= 25 && mode == GameMode.classic);
    maybe(AchievementId.level50, level >= 50 && mode == GameMode.classic);

    return unlocked;
  }
}
