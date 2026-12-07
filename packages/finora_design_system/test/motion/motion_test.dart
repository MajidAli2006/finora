import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump.dart';

void main() {
  testWidgets('FadeSlideIn animates to fully visible and disposes cleanly', (
    tester,
  ) async {
    await tester.pumpThemed(const FadeSlideIn(child: Text('hello')));
    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(FadeSlideIn),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, lessThan(1));
    await tester.pumpAndSettle();
    expect(fade.opacity.value, 1);
    // Replacing the tree disposes the controller; a leaked ticker would fail
    // the test framework's ticker check.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('FadeSlideIn is instant when the platform reduces motion', (
    tester,
  ) async {
    await tester.pumpThemed(
      const FadeSlideIn(child: Text('hello')),
      reduceMotion: true,
    );
    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(FadeSlideIn),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1);
  });

  testWidgets('FadeSlideIn honours its delay', (tester) async {
    await tester.pumpThemed(
      const FadeSlideIn(
        delay: Duration(milliseconds: 300),
        child: Text('late'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(FadeSlideIn),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 0);
    await tester.pumpAndSettle();
    expect(fade.opacity.value, 1);
  });

  testWidgets('AnimatedCount moves from the old value to the new one', (
    tester,
  ) async {
    Widget build(int value) => AnimatedCount(
      value: value,
      builder: (_, v) => Text('$v', textDirection: TextDirection.ltr),
    );
    await tester.pumpThemed(build(0));
    expect(find.text('0'), findsOneWidget);
    await tester.pumpThemed(build(1000));
    await tester.pump(const Duration(milliseconds: 200));
    final mid = int.parse(tester.widget<Text>(find.byType(Text)).data!);
    expect(mid, inExclusiveRange(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('1000'), findsOneWidget);
  });

  testWidgets('AnimatedCount counts up from zero on first appearance', (
    tester,
  ) async {
    await tester.pumpThemed(
      AnimatedCount(
        value: 500,
        builder: (_, v) => Text('$v', textDirection: TextDirection.ltr),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    final mid = int.parse(tester.widget<Text>(find.byType(Text)).data!);
    expect(mid, inExclusiveRange(0, 500));
    await tester.pumpAndSettle();
    expect(find.text('500'), findsOneWidget);
  });

  testWidgets('AnimatedCount shows the final value at once with reduced '
      'motion', (tester) async {
    await tester.pumpThemed(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: AnimatedCount(
          value: 500,
          builder: (_, v) => Text('$v', textDirection: TextDirection.ltr),
        ),
      ),
    );
    expect(find.text('500'), findsOneWidget);
  });

  testWidgets('PressScale shrinks while pressed and restores on release', (
    tester,
  ) async {
    await tester.pumpThemed(
      const PressScale(
        child: ColoredBox(
          color: Colors.red,
          child: SizedBox.square(dimension: 100),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressScale)),
    );
    // First frame starts the ticker; the second advances it to the end.
    await tester.pump();
    await tester.pump(FinoraMotion.fast);
    final scale = tester.widget<ScaleTransition>(
      find.descendant(
        of: find.byType(PressScale),
        matching: find.byType(ScaleTransition),
      ),
    );
    expect(scale.scale.value, closeTo(0.97, 0.001));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(scale.scale.value, 1);
  });

  testWidgets('Shimmer stops its ticker under reduced motion', (tester) async {
    await tester.pumpThemed(
      const Shimmer(child: SizedBox.square(dimension: 20)),
      reduceMotion: true,
    );
    // pumpAndSettle would never return if the shimmer were still repeating.
    await tester.pumpAndSettle();
  });
}
