import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump.dart';

void main() {
  const longTitle = 'Notifications and account alerts';

  List<Widget> actions() => [
    IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
    IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list)),
  ];

  testWidgets('keeps the title whole and does not overflow when actions do '
      'not fit beside it', (tester) async {
    await tester.pumpThemed(
      FinoraPageHeader(title: longTitle, actions: actions()),
      width: 320,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(longTitle), findsOneWidget);
  });

  testWidgets('lays out without overflow at 300% text', (tester) async {
    await tester.pumpThemed(
      FinoraPageHeader(title: longTitle, actions: actions()),
      width: 320,
      textScale: 3,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(longTitle), findsOneWidget);
  });
}
