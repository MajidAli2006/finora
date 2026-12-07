import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump.dart';

const _items = [
  FinoraNavigationItem(
    label: 'Home',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
  ),
  FinoraNavigationItem(
    label: 'Accounts',
    icon: Icons.wallet_outlined,
    selectedIcon: Icons.wallet,
    badge: true,
  ),
];

Widget _scaffold(ValueChanged<int> onSelected) => AdaptiveNavigationScaffold(
  items: _items,
  selectedIndex: 0,
  onSelected: onSelected,
  body: const Text('body'),
  header: const Text('Finora'),
);

void main() {
  testWidgets('compact width uses a bottom navigation bar', (tester) async {
    int? selected;
    await tester.pumpThemed(_scaffold((i) => selected = i));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    await tester.tap(find.text('Accounts'));
    expect(selected, 1);
  });

  testWidgets('medium width uses a navigation rail with the header', (
    tester,
  ) async {
    await tester.pumpThemed(_scaffold((_) {}), width: 800, height: 600);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Finora'), findsOneWidget);
  });

  testWidgets('expanded width uses the sidebar', (tester) async {
    int? selected;
    await tester.pumpThemed(
      _scaffold((i) => selected = i),
      width: 1280,
      height: 800,
    );
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.bySemanticsLabel('Navigation'), findsOneWidget);
    await tester.tap(find.text('Accounts'));
    expect(selected, 1);
  });

  testWidgets('badged items render a badge', (tester) async {
    await tester.pumpThemed(_scaffold((_) {}));
    expect(find.byType(Badge), findsWidgets);
  });
}
