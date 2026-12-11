class DailyChallengeConfig {
  const DailyChallengeConfig({
    required this.dateKey,
    required this.seed,
    required this.diskCount,
    required this.memorizationSeconds,
    required this.levelLabel,
  });

  final String dateKey;
  final int seed;
  final int diskCount;
  final int memorizationSeconds;
  final int levelLabel;

  static String dateKeyFor(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DailyChallengeConfig forDate(DateTime date) {
    final key = dateKeyFor(date);
    final seed = key.hashCode;
    final diskCount = 4 + (seed.abs() % 5); // 4..8
    final memorizationSeconds = diskCount <= 5 ? 3 : (diskCount <= 7 ? 4 : 5);
    final levelLabel = 10 + (seed.abs() % 31); // 10..40 feel

    return DailyChallengeConfig(
      dateKey: key,
      seed: seed,
      diskCount: diskCount,
      memorizationSeconds: memorizationSeconds,
      levelLabel: levelLabel,
    );
  }
}
