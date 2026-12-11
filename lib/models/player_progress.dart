import 'achievement.dart';
import 'game_mode.dart';

class PlayerProgress {
  const PlayerProgress({
    this.highestClassic = 1,
    this.highestReverse = 1,
    this.highestSpeed = 1,
    this.gamesPlayed = 0,
    this.levelsCleared = 0,
    this.wins = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.perfectClears = 0,
    this.dailyCompletedDate,
    this.dailyStreak = 0,
    this.bestDailyStreak = 0,
    this.unlockedAchievements = const {},
    this.hapticsEnabled = true,
    this.hasSeenOnboarding = false,
  });

  final int highestClassic;
  final int highestReverse;
  final int highestSpeed;
  final int gamesPlayed;
  final int levelsCleared;
  final int wins;
  final int currentStreak;
  final int bestStreak;
  final int perfectClears;
  final String? dailyCompletedDate;
  final int dailyStreak;
  final int bestDailyStreak;
  final Set<AchievementId> unlockedAchievements;
  final bool hapticsEnabled;
  final bool hasSeenOnboarding;

  int highestFor(GameMode mode) {
    switch (mode) {
      case GameMode.classic:
        return highestClassic;
      case GameMode.reverse:
        return highestReverse;
      case GameMode.speedRush:
        return highestSpeed;
      case GameMode.daily:
        return 1;
    }
  }

  bool isAchievementUnlocked(AchievementId id) =>
      unlockedAchievements.contains(id);

  bool isDailyCompletedFor(String dateKey) => dailyCompletedDate == dateKey;

  PlayerProgress copyWith({
    int? highestClassic,
    int? highestReverse,
    int? highestSpeed,
    int? gamesPlayed,
    int? levelsCleared,
    int? wins,
    int? currentStreak,
    int? bestStreak,
    int? perfectClears,
    String? dailyCompletedDate,
    int? dailyStreak,
    int? bestDailyStreak,
    Set<AchievementId>? unlockedAchievements,
    bool? hapticsEnabled,
    bool? hasSeenOnboarding,
    bool clearDailyCompletedDate = false,
  }) {
    return PlayerProgress(
      highestClassic: highestClassic ?? this.highestClassic,
      highestReverse: highestReverse ?? this.highestReverse,
      highestSpeed: highestSpeed ?? this.highestSpeed,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      levelsCleared: levelsCleared ?? this.levelsCleared,
      wins: wins ?? this.wins,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      perfectClears: perfectClears ?? this.perfectClears,
      dailyCompletedDate: clearDailyCompletedDate
          ? null
          : (dailyCompletedDate ?? this.dailyCompletedDate),
      dailyStreak: dailyStreak ?? this.dailyStreak,
      bestDailyStreak: bestDailyStreak ?? this.bestDailyStreak,
      unlockedAchievements:
          unlockedAchievements ?? this.unlockedAchievements,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'highestClassic': highestClassic,
      'highestReverse': highestReverse,
      'highestSpeed': highestSpeed,
      'gamesPlayed': gamesPlayed,
      'levelsCleared': levelsCleared,
      'wins': wins,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'perfectClears': perfectClears,
      'dailyCompletedDate': dailyCompletedDate,
      'dailyStreak': dailyStreak,
      'bestDailyStreak': bestDailyStreak,
      'unlockedAchievements':
          unlockedAchievements.map((e) => e.name).toList(),
      'hapticsEnabled': hapticsEnabled,
      'hasSeenOnboarding': hasSeenOnboarding,
    };
  }

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    final achievementNames =
        (json['unlockedAchievements'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();

    return PlayerProgress(
      highestClassic: json['highestClassic'] as int? ?? 1,
      highestReverse: json['highestReverse'] as int? ?? 1,
      highestSpeed: json['highestSpeed'] as int? ?? 1,
      gamesPlayed: json['gamesPlayed'] as int? ?? 0,
      levelsCleared: json['levelsCleared'] as int? ?? 0,
      wins: json['wins'] as int? ?? 0,
      currentStreak: json['currentStreak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      perfectClears: json['perfectClears'] as int? ?? 0,
      dailyCompletedDate: json['dailyCompletedDate'] as String?,
      dailyStreak: json['dailyStreak'] as int? ?? 0,
      bestDailyStreak: json['bestDailyStreak'] as int? ?? 0,
      unlockedAchievements: achievementNames
          .map(_achievementFromName)
          .whereType<AchievementId>()
          .toSet(),
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      hasSeenOnboarding: json['hasSeenOnboarding'] as bool? ?? false,
    );
  }

  static AchievementId? _achievementFromName(String name) {
    for (final id in AchievementId.values) {
      if (id.name == name) return id;
    }
    return null;
  }
}
