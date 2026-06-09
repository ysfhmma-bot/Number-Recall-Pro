class LevelConfig {
  const LevelConfig({
    required this.level,
    required this.diskCount,
    required this.memorizationSeconds,
  });

  final int level;
  final int diskCount;
  final int memorizationSeconds;

  static LevelConfig forLevel(int level) {
    final clamped = level.clamp(1, 50);

    return LevelConfig(
      level: clamped,
      diskCount: _diskCountForLevel(clamped),
      memorizationSeconds: _memorizationSecondsForLevel(clamped),
    );
  }

  static int _diskCountForLevel(int level) {
    if (level <= 5) return 3;
    if (level <= 10) return 4;
    if (level <= 20) return 5;
    if (level <= 30) return 6;
    if (level <= 40) return 7;
    return 8;
  }

  static int _memorizationSecondsForLevel(int level) {
    if (level <= 10) return 3;
    if (level <= 30) return 4;
    return 5;
  }
}
