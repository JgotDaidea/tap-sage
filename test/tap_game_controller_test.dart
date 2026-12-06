import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tap_sage/controllers/tap_game_controller.dart';
import 'package:tap_sage/services/high_score_storage.dart';
import 'package:tap_sage/widgets/game_results_panel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('keeps unsaved best in memory and retries persistence', (
    tester,
  ) async {
    final storage = _FailOnceHighScoreStorage(initialScore: 4);
    var now = DateTime(2026, 1, 1);
    final controller = TapGameController(
      gameDuration: const Duration(seconds: 1),
      clock: () => now,
      highScoreStorage: storage,
    );
    addTearDown(controller.dispose);

    await controller.loadHighScore();
    controller.startGame();
    for (var tap = 0; tap < 6; tap++) {
      controller.tapTarget();
    }

    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(controller.highScore, 6);
    expect(controller.persistedHighScore, 4);
    expect(controller.pendingHighScore, 6);
    expect(controller.highScoreSaveError, isNotNull);
    expect(controller.isNewPersonalBest, isTrue);
    expect(storage.savedScore, 4);

    await controller.retrySaveHighScore();

    expect(controller.highScore, 6);
    expect(controller.persistedHighScore, 6);
    expect(controller.pendingHighScore, isNull);
    expect(controller.highScoreSaveError, isNull);
    expect(storage.savedScore, 6);
    expect(storage.saveAttempts, 2);
  });

  testWidgets('tracks taps and persists a new high score', (tester) async {
    SharedPreferences.setMockInitialValues({'tap_sage_high_score': 5});
    var now = DateTime(2026, 1, 1);
    final controller = TapGameController(
      gameDuration: const Duration(seconds: 2),
      clock: () => now,
    );
    addTearDown(controller.dispose);

    await controller.loadHighScore();
    expect(controller.highScore, 5);
    expect(controller.isLoadingHighScore, isFalse);

    controller.startGame();
    controller.tapTarget();
    controller.tapTarget();
    expect(controller.score, 2);

    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(controller.secondsRemaining, 1);

    controller.tapTarget();
    controller.tapTarget();
    controller.tapTarget();
    controller.tapTarget();
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(controller.isPlaying, isFalse);
    expect(controller.hasFinished, isTrue);
    expect(controller.isNewPersonalBest, isTrue);
    expect(controller.secondsRemaining, 0);
    expect(controller.score, 6);
    expect(controller.tapsPerSecond, 3);

    await tester.pump();
    expect(controller.highScore, 6);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getInt('tap_sage_high_score'), 6);
  });

  testWidgets('shows the final score and new personal best result', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GameResultsPanel(
            score: 42,
            tapsPerSecond: 1.4,
            isNewPersonalBest: true,
          ),
        ),
      ),
    );

    expect(find.text('NEW PERSONAL BEST!'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.text('1.4'), findsOneWidget);
  });

  testWidgets('calculates countdown from the end time after delayed ticks', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 1, 1);
    final controller = TapGameController(
      gameDuration: const Duration(seconds: 10),
      clock: () => now,
    );
    addTearDown(controller.dispose);

    await controller.loadHighScore();
    controller.startGame();

    now = now.add(const Duration(milliseconds: 4500));
    await tester.pump(const Duration(seconds: 1));
    expect(controller.secondsRemaining, 6);

    now = now.add(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(controller.secondsRemaining, 3);

    now = now.add(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(seconds: 1));
    expect(controller.isPlaying, isFalse);
    expect(controller.secondsRemaining, 0);
  });

  testWidgets('pauses elapsed time in background and resumes remaining time', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 1, 1);
    final controller = TapGameController(
      gameDuration: const Duration(seconds: 10),
      clock: () => now,
    );
    addTearDown(controller.dispose);

    await controller.loadHighScore();
    controller.startGame();

    now = now.add(const Duration(milliseconds: 2250));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(controller.isPlaying, isTrue);
    expect(controller.secondsRemaining, 8);

    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    expect(controller.isPlaying, isTrue);
    expect(controller.secondsRemaining, 8);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    now = now.add(const Duration(milliseconds: 7750));
    await tester.pump(const Duration(seconds: 8));

    expect(controller.isPlaying, isFalse);
    expect(controller.secondsRemaining, 0);
  });

  testWidgets('does not count taps after the wall-clock deadline', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 1, 1);
    final controller = TapGameController(
      gameDuration: const Duration(seconds: 2),
      clock: () => now,
    );
    addTearDown(controller.dispose);

    await controller.loadHighScore();
    controller.startGame();
    controller.tapTarget();
    now = now.add(const Duration(seconds: 2));

    controller.tapTarget();

    expect(controller.score, 1);
    expect(controller.isPlaying, isFalse);
    expect(controller.hasFinished, isTrue);
  });

  testWidgets('supports sub-second game durations', (tester) async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 1, 1);
    final controller = TapGameController(
      gameDuration: const Duration(milliseconds: 500),
      clock: () => now,
    );
    addTearDown(controller.dispose);

    await controller.loadHighScore();
    controller.startGame();

    expect(controller.secondsRemaining, 1);
    controller.tapTarget();
    now = now.add(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));

    expect(controller.score, 1);
    expect(controller.isPlaying, isFalse);
  });

  testWidgets('changes duration and tracks tap streak', (tester) async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 1, 1);
    final controller = TapGameController(
      gameDuration: const Duration(seconds: 30),
      clock: () => now,
    );
    addTearDown(controller.dispose);

    await controller.loadHighScore();
    controller.setGameDuration(const Duration(seconds: 10));
    expect(controller.gameDuration, const Duration(seconds: 10));
    expect(controller.secondsRemaining, 10);

    controller.startGame();
    for (var tap = 0; tap < 12; tap++) {
      controller.tapTarget();
    }

    expect(controller.tapStreak, 12);
    now = now.add(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();
    expect(controller.isPlaying, isFalse);
  });
}

class _FailOnceHighScoreStorage implements HighScoreStorage {
  _FailOnceHighScoreStorage({required this.initialScore})
    : savedScore = initialScore;

  final int initialScore;
  int? savedScore;
  int saveAttempts = 0;

  @override
  Future<int> loadHighScore() async => initialScore;

  @override
  Future<bool> saveHighScore(int score) async {
    saveAttempts++;
    if (saveAttempts == 1) return false;
    savedScore = score;
    return true;
  }
}
