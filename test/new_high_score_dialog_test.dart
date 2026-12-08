import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tap_sage/controllers/tap_game_controller.dart';
import 'package:tap_sage/pages/tap_game_page.dart';

void main() {
  testWidgets('shows countdown and starts game after it finishes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 1, 1);
    final controller = TapGameController(
      gameDuration: const Duration(seconds: 10),
      clock: () => now,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: TapGamePage(controller: controller)),
    );
    await controller.loadHighScore();
    await tester.pump();

    expect(find.text('10s'), findsOneWidget);
    final tapTarget = find.byKey(const ValueKey('tapTarget'));
    expect(find.text('START TAPPING'), findsOneWidget);
    await tester.tap(tapTarget);
    await tester.pump();
    expect(find.text('READY'), findsOneWidget);
    expect(controller.isPlaying, isFalse);

    await tester.tap(tapTarget);
    await tester.pump();
    expect(find.text('3'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));

    expect(controller.isPlaying, isTrue);
    expect(find.byKey(const ValueKey('countdownValue')), findsNothing);
    now = now.add(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();
    expect(controller.isPlaying, isFalse);
  });

  testWidgets('shows an animated celebration when a round sets a new best', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'tap_sage_high_score': 3});
    var now = DateTime(2026, 1, 1);
    final controller = TapGameController(
      gameDuration: const Duration(seconds: 1),
      clock: () => now,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: TapGamePage(controller: controller)),
    );
    await controller.loadHighScore();
    await tester.pump();

    controller.startGame();
    for (var tap = 0; tap < 4; tap++) {
      controller.tapTarget();
    }
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('NEW HIGH SCORE!'), findsOneWidget);
    expect(find.byKey(const ValueKey('newHighScoreValue')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('newHighScoreValue'))).data,
      '4',
    );
    expect(find.text('AWESOME!'), findsOneWidget);
    final confetti = find.byKey(const ValueKey('newHighScoreConfetti'));
    expect(confetti, findsOneWidget);
    expect(tester.getSize(confetti).width, greaterThan(400));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('newHighScoreConfetti')), findsOneWidget);
    expect(
      tester.widget<TweenAnimationBuilder<double>>(
        find.byType(TweenAnimationBuilder<double>),
      ),
      isNotNull,
    );

    await tester.tap(find.text('AWESOME!'));
    await tester.pumpAndSettle();
    expect(find.text('NEW HIGH SCORE!'), findsNothing);
  });

  testWidgets('does not show the celebration for a non-record round', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'tap_sage_high_score': 4});
    var now = DateTime(2026, 1, 1);
    final controller = TapGameController(
      gameDuration: const Duration(seconds: 1),
      clock: () => now,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: TapGamePage(controller: controller)),
    );
    await controller.loadHighScore();
    await tester.pump();

    controller.startGame();
    controller.tapTarget();
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('NEW HIGH SCORE!'), findsNothing);
    expect(find.text('ROUND COMPLETE'), findsOneWidget);
  });
}
