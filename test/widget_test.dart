import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:number_recall_pro/main.dart';
import 'package:number_recall_pro/models/level_config.dart';

void main() {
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

  testWidgets('App shows splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: NumberRecallProApp()));

    expect(find.text('Number Recall Pro'), findsOneWidget);
    expect(find.text('Memorize. Recall. Master.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
