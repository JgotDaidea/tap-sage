import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tap_sage/widgets/tap_target.dart';

void main() {
  testWidgets('shrinks and brightens while pressed, then bounces back', (
    tester,
  ) async {
    var tapCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: TapTarget(
              isPlaying: true,
              onTap: () => tapCount++,
              size: 200,
              tapStreak: 12,
            ),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('tapTarget'))),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      0.94,
    );
    expect(find.text('10 TAP STREAK'), findsOneWidget);
    expect(_glowBlurRadius(tester), 52);

    await gesture.up();
    await tester.pump();

    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    expect(_glowBlurRadius(tester), 36);
    expect(tapCount, 1);

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

double _glowBlurRadius(WidgetTester tester) {
  final container = tester.widget<AnimatedContainer>(
    find.byType(AnimatedContainer),
  );
  final decoration = container.decoration! as BoxDecoration;
  return decoration.boxShadow!.single.blurRadius;
}
