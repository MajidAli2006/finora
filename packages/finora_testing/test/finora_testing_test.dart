import 'dart:io';

import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pumpApp provides theme, design system strings and size', (
    tester,
  ) async {
    late BuildContext captured;
    await tester.pumpApp(
      Builder(
        builder: (context) {
          captured = context;
          return Text(context.dsL10n.retry);
        },
      ),
      width: 1200,
      height: 800,
      dark: true,
    );
    expect(find.text('Try again'), findsOneWidget);
    expect(captured.isDark, isTrue);
    expect(FinoraLayout.of(captured).sizeClass, WindowSizeClass.expanded);
  });

  testWidgets('pumpApp switches locale to Arabic', (tester) async {
    await tester.pumpApp(
      Builder(builder: (context) => Text(context.dsL10n.retry)),
      locale: const Locale('ar'),
    );
    expect(find.text('حاول مرة أخرى'), findsOneWidget);
  });

  test('MutableClock advances deterministically', () {
    final clock = MutableClock(DateTime.utc(2026))
      ..advance(const Duration(days: 1));
    expect(clock.now(), DateTime.utc(2026, 1, 2));
  });

  test('FakeLogger records entries and filters by level', () {
    final logger = FakeLogger()
      ..info('hello')
      ..error('boom', error: StateError('x'));
    expect(logger.messagesAt(LogLevel.error), ['boom']);
    expect(logger.entries.last.error, isA<StateError>());
  });

  test(
    'FixtureLoader reads JSON from the package fixtures directory',
    () async {
      final dir = Directory.systemTemp.createTempSync('finora_fixtures');
      addTearDown(() => dir.deleteSync(recursive: true));
      Directory('${dir.path}/assets/fixtures').createSync(recursive: true);
      File('${dir.path}/assets/fixtures/items.json').writeAsStringSync(
        '[{"id": 1}, {"id": 2}]',
      );
      final loader = FixtureLoader(packageRoot: dir.path);
      final items = await loader.loadList('items.json');
      expect(items.map((e) => e['id']), [1, 2]);
    },
  );
}
