import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tap_sage/main.dart';
import 'package:tap_sage/pages/tap_game_page.dart';

void main() {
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
