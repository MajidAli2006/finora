import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump.dart';

void main() {
  testWidgets('SegmentedControl reports the tapped value', (tester) async {
    String? chosen;
    await tester.pumpThemed(
      SegmentedControl<String>(
        options: const [
          SegmentOption(value: 'w', label: 'Week'),
          SegmentOption(value: 'm', label: 'Month'),
          SegmentOption(value: 'y', label: 'Year'),
        ],
        selected: 'w',
        onChanged: (v) => chosen = v,
      ),
    );
    await tester.tap(find.text('Year'));
    expect(chosen, 'y');
    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.text('Week')),
      isSemantics(isSelected: true, isInMutuallyExclusiveGroup: true),
    );
    expect(
      tester.getSemantics(find.text('Month')),
      isSemantics(isSelected: false),
    );
    handle.dispose();
  });

  testWidgets('SegmentedControl stacks its segments at 300% text', (
    tester,
  ) async {
    Future<void> pump(double textScale) => tester.pumpThemed(
      SegmentedControl<String>(
        options: const [
          SegmentOption(value: 's', label: 'System', icon: Icons.tonality),
          SegmentOption(value: 'l', label: 'Light', icon: Icons.light_mode),
          SegmentOption(value: 'd', label: 'Dark', icon: Icons.dark_mode),
        ],
        selected: 's',
        onChanged: (_) {},
      ),
      textScale: textScale,
    );
    await pump(1);
    expect(
      tester.getTopLeft(find.text('Light')).dy,
      tester.getTopLeft(find.text('System')).dy,
    );

    // Three segments side by side cannot hold 42px labels on a phone, so
    // they go one under another and nothing overflows.
    await pump(3);
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('Light')).dy,
      greaterThan(tester.getBottomLeft(find.text('System')).dy - 1),
    );
  });

  testWidgets('FinoraAvatar keeps its initials inside the shape at 300% '
      'text', (tester) async {
    await tester.pumpThemed(
      const Center(child: FinoraAvatar(initials: 'AM', size: 52)),
      textScale: 3,
    );
    final avatar = tester.getRect(find.byType(FinoraAvatar));
    final text = tester.getRect(find.text('AM'));
    expect(avatar.width, 52);
    expect(text.width, lessThan(avatar.width));
    expect(text.height, lessThan(avatar.height));
  });

  testWidgets('ErrorState shows the message and wires retry', (tester) async {
    var retried = 0;
    await tester.pumpThemed(
      ErrorState(message: 'Could not load', onRetry: () => retried++),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load'), findsOneWidget);
    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, 1);
  });

  testWidgets('ErrorState is localised in Arabic', (tester) async {
    await tester.pumpThemed(
      const ErrorState(message: 'x'),
      locale: const Locale('ar'),
    );
    await tester.pumpAndSettle();
    expect(find.text('حدث خطأ ما'), findsOneWidget);
  });

  testWidgets('TrendDelta colours by direction and desirability', (
    tester,
  ) async {
    await tester.pumpThemed(
      const Column(
        children: [
          TrendDelta(sign: 1, formattedAmount: '12%'),
          TrendDelta(sign: 1, formattedAmount: '5%', positiveIsGood: false),
          TrendDelta(sign: 0, formattedAmount: '0'),
        ],
      ),
    );
    final badges = tester
        .widgetList<FinoraBadge>(find.byType(FinoraBadge))
        .toList();
    expect(badges[0].tone, FinoraBadgeTone.success);
    expect(badges[0].label, 'Up 12%');
    expect(badges[1].tone, FinoraBadgeTone.danger);
    expect(badges[2].label, 'Unchanged');
  });

  testWidgets('EmptyState falls back to the default title', (tester) async {
    await tester.pumpThemed(const EmptyState(icon: Icons.inbox));
    await tester.pumpAndSettle();
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('StatTile exposes caption and value as one semantic label', (
    tester,
  ) async {
    await tester.pumpThemed(
      const StatTile(caption: 'Net worth', value: '£12,400'),
    );
    expect(
      find.bySemanticsLabel(RegExp('Net worth, £12,400')),
      findsOneWidget,
    );
  });

  testWidgets('FinoraSwitchTile toggles from a tap anywhere on the row', (
    tester,
  ) async {
    bool? value;
    await tester.pumpThemed(
      FinoraSwitchTile(
        title: 'Biometric unlock',
        value: false,
        onChanged: (v) => value = v,
      ),
    );
    await tester.tap(find.text('Biometric unlock'));
    expect(value, isTrue);
  });

  testWidgets('FinoraListTile pins the trailing amount to the row end', (
    tester,
  ) async {
    const title = 'Everyday current account with a deliberately long name';
    const trailing = '-£9.44';
    await tester.pumpThemed(
      const FinoraListTile(title: title, trailingSubtitle: trailing),
      width: 360,
    );
    final tileRight = tester.getBottomRight(find.byType(FinoraListTile)).dx;
    final trailingRight = tester.getBottomRight(find.text(trailing)).dx;
    final titleWidth = tester.getSize(find.text(title)).width;
    expect(
      trailingRight,
      greaterThan(tileRight * 0.75),
      reason: 'the amount sits at the end of the row, not near the middle',
    );
    expect(titleWidth, greaterThan(0), reason: 'the title keeps real width');
  });
}
