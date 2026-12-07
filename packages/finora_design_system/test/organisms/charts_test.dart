import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump.dart';

const _segments = [
  ChartSegment(label: 'Groceries', value: 300, formattedValue: '£300'),
  ChartSegment(label: 'Transport', value: 100, formattedValue: '£100'),
];

void main() {
  group('DonutChart', () {
    testWidgets('describes each segment with its share of the total', (
      tester,
    ) async {
      await tester.pumpThemed(const DonutChart(segments: _segments));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Groceries: £300, 75% of total'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Transport: £100, 25% of total'),
        findsOneWidget,
      );
    });

    testWidgets('tapping the ring selects the segment under the finger', (
      tester,
    ) async {
      int? selected;
      await tester.pumpThemed(
        DonutChart(
          segments: _segments,
          size: 200,
          onSegmentSelected: (i) => selected = i,
        ),
      );
      await tester.pumpAndSettle();
      final center = tester.getCenter(find.byType(DonutChart));
      // Groceries covers the first 270° clockwise from 12 o'clock, so the
      // point directly right of centre on the ring is inside it ...
      await tester.tapAt(center + const Offset(85, 0));
      expect(selected, 0);
      // ... and the point just left of 12 o'clock is Transport.
      await tester.tapAt(center + const Offset(-40, -75));
      expect(selected, 1);
      // Tapping the hole clears the selection.
      await tester.tapAt(center);
      expect(selected, isNull);
    });

    testWidgets('re-animates when segments change and disposes cleanly', (
      tester,
    ) async {
      await tester.pumpThemed(const DonutChart(segments: _segments));
      await tester.pumpAndSettle();
      await tester.pumpThemed(
        const DonutChart(
          segments: [
            ChartSegment(label: 'Rent', value: 1, formattedValue: '£1'),
          ],
        ),
      );
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('LineChart', () {
    const points = [
      ChartPoint(x: 0, y: 10, label: 'Mon: 10'),
      ChartPoint(x: 0.5, y: 30, label: 'Tue: 30'),
      ChartPoint(x: 1, y: 20, label: 'Wed: 20'),
    ];

    testWidgets('scrubbing reports the nearest point and clears on release', (
      tester,
    ) async {
      final focused = <ChartPoint?>[];
      await tester.pumpThemed(
        LineChart(points: points, onPointFocused: focused.add),
        width: 300,
      );
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byType(LineChart));
      final gesture = await tester.startGesture(
        Offset(rect.left + rect.width * 0.55, rect.center.dy),
      );
      await tester.pump();
      await gesture.moveBy(const Offset(120, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(focused.map((p) => p?.label), ['Tue: 30', 'Wed: 20', null]);
    });

    testWidgets('exposes its semantic label', (tester) async {
      await tester.pumpThemed(
        const LineChart(points: points, semanticLabel: 'Balance over 7 days'),
      );
      expect(find.bySemanticsLabel('Balance over 7 days'), findsOneWidget);
    });
  });

  group('BarChart', () {
    testWidgets('each bar is a labelled, tappable semantics node', (
      tester,
    ) async {
      int? tapped;
      await tester.pumpThemed(
        BarChart(segments: _segments, onBarTap: (i) => tapped = i),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Groceries: £300'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Transport: £100'));
      expect(tapped, 1);
    });
  });

  testWidgets('Sparkline is excluded from semantics', (tester) async {
    await tester.pumpThemed(const Sparkline(values: [1, 2, 3]));
    expect(find.byType(ExcludeSemantics), findsWidgets);
  });
}
