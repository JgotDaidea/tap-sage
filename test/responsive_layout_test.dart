import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tap_sage/main.dart';
import 'package:tap_sage/pages/tap_game_page.dart';

void main() {
  testWidgets('centers the game content when the viewport has room', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final viewport in const [Size(800, 1024), Size(1440, 900)]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = viewport;

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final titleRect = tester.getRect(find.text('TAP SAGE'));
      final gameLayoutRect = tester.getRect(
        find.byKey(const ValueKey('gameLayout')),
      );
      final contentCenterY = (titleRect.top + gameLayoutRect.bottom) / 2;

      expect(
        contentCenterY,
        closeTo(viewport.height / 2, 1),
        reason: 'The content should be centered at $viewport.',
      );
      expect(
        gameLayoutRect.center.dx,
        closeTo(viewport.width / 2, 1),
        reason: 'The layout should be horizontally centered at $viewport.',
      );

      if (viewport.width >= 1200) {
        final timerCenter = tester.getRect(find.text('TIME LEFT')).center.dx;
        final targetRect = tester.getRect(
          find.byKey(const ValueKey('tapTarget')),
        );
        final startButtonRect = tester.getRect(
          find.widgetWithText(FilledButton, 'START TAPPING'),
        );
        final currentScoreCenter = tester
            .getRect(find.byKey(const ValueKey('currentScore')))
            .center
            .dx;
        final highScoreCenter = tester
            .getRect(find.byKey(const ValueKey('highScore')))
            .center
            .dx;

        expect(timerCenter, lessThan(targetRect.center.dx));
        expect(targetRect.center.dx, closeTo(viewport.width / 2, 1));
        expect(startButtonRect.center.dx, closeTo(viewport.width / 2, 1));
        expect(startButtonRect.top, greaterThan(targetRect.bottom));
        expect(currentScoreCenter, greaterThan(targetRect.center.dx));
        expect(highScoreCenter, greaterThan(targetRect.center.dx));
        expect(currentScoreCenter, closeTo(highScoreCenter, 1));
      }
    }
  });

  testWidgets('game layout fits phone, tablet, and desktop viewports', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    const viewports = [
      Size(320, 568),
      Size(360, 800),
      Size(390, 844),
      Size(640, 360),
      Size(844, 390),
      Size(800, 1024),
      Size(1024, 768),
      Size(1440, 900),
    ];

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final viewport in viewports) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = viewport;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isNull,
        reason: 'The layout should not overflow at $viewport.',
      );
      expect(find.text('TAP SAGE'), findsOneWidget);

      final targetSize = tester.getSize(
        find.byKey(const ValueKey('tapTarget')),
      );
      expect(targetSize.width, lessThanOrEqualTo(viewport.width));
      expect(targetSize.height, lessThanOrEqualTo(viewport.height));
    }

    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpWidget(
      MaterialApp(
        home: const TapGamePage(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.8),
            padding: const EdgeInsets.only(top: 32, bottom: 24),
          ),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.takeException(),
      isNull,
      reason: 'The layout should fit a small phone with large text and insets.',
    );
  });
}
