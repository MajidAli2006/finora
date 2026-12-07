import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_widgetbook/src/use_cases/support.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

const _spending = [
  ChartSegment(label: 'Rent', value: 900, formattedValue: '£900'),
  ChartSegment(label: 'Food', value: 420, formattedValue: '£420'),
  ChartSegment(label: 'Travel', value: 180, formattedValue: '£180'),
  ChartSegment(label: 'Fun', value: 120, formattedValue: '£120'),
];

final chartUseCases = <WidgetbookNode>[
  WidgetbookComponent(
    name: 'DonutChart',
    useCases: [
      WidgetbookUseCase(
        name: 'Interactive',
        builder: (context) => onPage(const _DonutDemo()),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'LineChart',
    useCases: [
      WidgetbookUseCase(
        name: 'Balance trend',
        builder: (context) => onPage(width: 420, const _LineDemo()),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'BarChart',
    useCases: [
      WidgetbookUseCase(
        name: 'Monthly spend',
        builder: (context) => onPage(
          width: 420,
          BarChart(
            segments: const [
              ChartSegment(label: 'Jul', value: 3, formattedValue: '£3k'),
              ChartSegment(label: 'Aug', value: 5, formattedValue: '£5k'),
              ChartSegment(label: 'Sep', value: 2, formattedValue: '£2k'),
              ChartSegment(label: 'Oct', value: 6, formattedValue: '£6k'),
              ChartSegment(label: 'Nov', value: 4, formattedValue: '£4k'),
              ChartSegment(label: 'Dec', value: 7, formattedValue: '£7k'),
            ],
            highlightIndex: context.knobs.int.slider(
              label: 'Highlight',
              initialValue: 5,
              max: 5,
            ),
          ),
        ),
      ),
    ],
  ),
];

class _DonutDemo extends StatefulWidget {
  const _DonutDemo();

  @override
  State<_DonutDemo> createState() => _DonutDemoState();
}

class _DonutDemoState extends State<_DonutDemo> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final selected = _selected == null ? null : _spending[_selected!];
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: FinoraSpacing.lg,
      children: [
        DonutChart(
          segments: _spending,
          size: 220,
          selectedIndex: _selected,
          onSegmentSelected: (i) => setState(() => _selected = i),
          center: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                selected?.label ?? 'Total',
                style: context.textTheme.labelMedium,
              ),
              Text(
                selected?.formattedValue ?? '£1,620',
                style: FinoraTypography.numeric(
                  context.textTheme.headlineSmall!,
                ),
              ),
            ],
          ),
        ),
        Text(
          'Tap a segment to focus it',
          style: context.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _LineDemo extends StatefulWidget {
  const _LineDemo();

  @override
  State<_LineDemo> createState() => _LineDemoState();
}

class _LineDemoState extends State<_LineDemo> {
  static const _points = [
    ChartPoint(x: 0, y: 1200, label: '1 Nov: £1,200'),
    ChartPoint(x: 0.17, y: 1480, label: '6 Nov: £1,480'),
    ChartPoint(x: 0.33, y: 900, label: '11 Nov: £900'),
    ChartPoint(x: 0.5, y: 1810, label: '16 Nov: £1,810'),
    ChartPoint(x: 0.67, y: 1650, label: '21 Nov: £1,650'),
    ChartPoint(x: 0.83, y: 2100, label: '26 Nov: £2,100'),
    ChartPoint(x: 1, y: 1960, label: '30 Nov: £1,960'),
  ];
  ChartPoint? _focused;

  @override
  Widget build(BuildContext context) => FinoraCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: FinoraSpacing.md,
      children: [
        Text(
          _focused?.label ?? 'Drag across the chart',
          style: context.textTheme.labelLarge,
        ),
        LineChart(
          points: _points,
          onPointFocused: (p) => setState(() => _focused = p),
          semanticLabel: 'Balance in November',
        ),
      ],
    ),
  );
}
