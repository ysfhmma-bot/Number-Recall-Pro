import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:number_recall_pro/controllers/progress_controller.dart';
import 'package:number_recall_pro/main.dart';
import 'package:number_recall_pro/models/daily_challenge.dart';
import 'package:number_recall_pro/models/game_mode.dart';
import 'package:number_recall_pro/models/level_config.dart';
import 'package:number_recall_pro/services/progress_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LevelConfig matrix matches specification', () {
    expect(LevelConfig.forLevel(1).diskCount, 3);
    expect(LevelConfig.forLevel(5).memorizationSeconds, 3);
    expect(LevelConfig.forLevel(6).diskCount, 4);
    expect(LevelConfig.forLevel(10).memorizationSeconds, 3);
    expect(LevelConfig.forLevel(11).diskCount, 5);
    expect(LevelConfig.forLevel(20).memorizationSeconds, 4);
    expect(LevelConfig.forLevel(21).diskCount, 6);
    expect(LevelConfig.forLevel(30).memorizationSeconds, 4);
    expect(LevelConfig.forLevel(31).diskCount, 7);
    expect(LevelConfig.forLevel(40).memorizationSeconds, 5);
    expect(LevelConfig.forLevel(41).diskCount, 8);
    expect(LevelConfig.forLevel(50).memorizationSeconds, 5);
  });

  test('DailyChallenge is deterministic for a date', () {
    final a = DailyChallengeConfig.forDate(DateTime(2026, 6, 17));
    final b = DailyChallengeConfig.forDate(DateTime(2026, 6, 17));
    expect(a.dateKey, '2026-06-17');
    expect(a.seed, b.seed);
    expect(a.diskCount, b.diskCount);
    expect(a.diskCount >= 4 && a.diskCount <= 8, isTrue);
  });

  test('GameMode reverse is descending', () {
    expect(GameMode.reverse.isAscending, isFalse);
    expect(GameMode.classic.isAscending, isTrue);
    expect(GameMode.speedRush.usesSpeedRules, isTrue);
  });

  testWidgets('App shows splash then home', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'player_progress_v1':
          '{"highestClassic":1,"highestReverse":1,"highestSpeed":1,"gamesPlayed":0,"levelsCleared":0,"wins":0,"currentStreak":0,"bestStreak":0,"perfectClears":0,"dailyStreak":0,"bestDailyStreak":0,"unlockedAchievements":[],"hapticsEnabled":true,"hasSeenOnboarding":true}',
    });
    final service = ProgressService(await SharedPreferences.getInstance());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          progressServiceProvider.overrideWithValue(service),
        ],
        child: const NumberRecallProApp(),
      ),
    );

    expect(find.text('Number Recall Pro'), findsOneWidget);
    expect(find.text('Memorize. Recall. Master.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Continue Classic'), findsOneWidget);
    expect(find.text('Play Modes'), findsOneWidget);
    expect(find.text('Daily Challenge'), findsOneWidget);
  });
}
