// goldenTest registers a test and returns a future the framework owns.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

/// Applies the Finora theme and strings inside alchemist's own wrapper. A
/// nested MaterialApp would have unbounded constraints, so a plain Theme and
/// a Localizations override are used instead.
class _Themed extends StatelessWidget {
  const _Themed({required this.child, required this.dark});

  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final theme = dark ? FinoraTheme.dark() : FinoraTheme.light();
    return Localizations.override(
      context: context,
      delegates: DesignSystemLocalizations.localizationsDelegates,
      child: Theme(
        data: theme,
        child: Material(
          color: theme.scaffoldBackgroundColor,
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}

GoldenTestScenario _scenario(String name, Widget child, {required bool dark}) =>
    GoldenTestScenario(
      name: name,
      child: _Themed(dark: dark, child: child),
    );

void main() {
  for (final dark in [false, true]) {
    final suffix = dark ? 'dark' : 'light';

    goldenTest(
      'buttons ($suffix)',
      fileName: 'buttons_$suffix',
      pumpBeforeTest: precacheImages,
      builder: () => GoldenTestGroup(
        columns: 2,
        children: [
          _scenario(
            'primary',
            FinoraButton.primary(label: 'Continue', onPressed: () {}),
            dark: dark,
          ),
          _scenario(
            'secondary with icon',
            FinoraButton.secondary(
              label: 'Add account',
              icon: Icons.add,
              onPressed: () {},
            ),
            dark: dark,
          ),
          _scenario(
            'tonal small',
            FinoraButton.tonal(
              label: 'See all',
              size: FinoraButtonSize.small,
              onPressed: () {},
            ),
            dark: dark,
          ),
          _scenario(
            'disabled',
            const FinoraButton.primary(label: 'Disabled', onPressed: null),
            dark: dark,
          ),
          _scenario(
            'danger',
            FinoraButton.danger(label: 'Sign out', onPressed: () {}),
            dark: dark,
          ),
          _scenario(
            'ghost',
            FinoraButton.ghost(label: 'Skip', onPressed: () {}),
            dark: dark,
          ),
        ],
      ),
    );

    goldenTest(
      'cards and tiles ($suffix)',
      fileName: 'cards_$suffix',
      builder: () => GoldenTestGroup(
        columns: 2,
        children: [
          _scenario(
            'stat tile',
            const SizedBox(
              width: 220,
              child: StatTile(
                caption: 'Spent this month',
                value: '£1,284.20',
                icon: Icons.payments_outlined,
                trailing: TrendDelta(
                  sign: -1,
                  formattedAmount: '8%',
                  positiveIsGood: false,
                ),
              ),
            ),
            dark: dark,
          ),
          _scenario(
            'brand tile',
            const SizedBox(
              width: 220,
              child: StatTile(
                caption: 'Net worth',
                value: '£42,910.00',
                style: FinoraCardStyle.brand,
              ),
            ),
            dark: dark,
          ),
          _scenario(
            'list tile',
            SizedBox(
              width: 320,
              child: FinoraListTile(
                leading: const FinoraAvatar(initials: 'WF', seed: 2),
                title: 'Whole Foods Market',
                subtitle: 'Groceries · Yesterday',
                trailing: Text(
                  '-£64.20',
                  style: FinoraTypography.numeric(const TextStyle()),
                ),
                trailingSubtitle: 'Current',
                onTap: () {},
              ),
            ),
            dark: dark,
          ),
          _scenario(
            'badges',
            const Wrap(
              spacing: 8,
              children: [
                FinoraBadge(label: 'Pending'),
                FinoraBadge(label: 'Cleared', tone: FinoraBadgeTone.success),
                FinoraBadge(label: 'Failed', tone: FinoraBadgeTone.danger),
                FinoraBadge(label: 'Beta', tone: FinoraBadgeTone.accent),
              ],
            ),
            dark: dark,
          ),
        ],
      ),
    );

    goldenTest(
      'charts ($suffix)',
      fileName: 'charts_$suffix',
      pumpWidget: (tester, widget) async {
        await tester.pumpWidget(widget);
        await tester.pump(const Duration(seconds: 2));
      },
      builder: () => GoldenTestGroup(
        columns: 2,
        children: [
          _scenario(
            'donut',
            const DonutChart(
              segments: [
                ChartSegment(label: 'Rent', value: 900, formattedValue: ''),
                ChartSegment(label: 'Food', value: 420, formattedValue: ''),
                ChartSegment(label: 'Travel', value: 180, formattedValue: ''),
                ChartSegment(label: 'Fun', value: 120, formattedValue: ''),
              ],
              selectedIndex: 1,
              center: Text('£1,620'),
            ),
            dark: dark,
          ),
          _scenario(
            'line',
            const SizedBox(
              width: 320,
              child: LineChart(
                points: [
                  ChartPoint(x: 0, y: 10, label: ''),
                  ChartPoint(x: 0.25, y: 14, label: ''),
                  ChartPoint(x: 0.5, y: 9, label: ''),
                  ChartPoint(x: 0.75, y: 18, label: ''),
                  ChartPoint(x: 1, y: 16, label: ''),
                ],
              ),
            ),
            dark: dark,
          ),
          _scenario(
            'bars',
            const SizedBox(
              width: 320,
              child: BarChart(
                segments: [
                  ChartSegment(label: 'Jul', value: 3, formattedValue: ''),
                  ChartSegment(label: 'Aug', value: 5, formattedValue: ''),
                  ChartSegment(label: 'Sep', value: 2, formattedValue: ''),
                  ChartSegment(label: 'Oct', value: 6, formattedValue: ''),
                  ChartSegment(label: 'Nov', value: 4, formattedValue: ''),
                  ChartSegment(label: 'Dec', value: 7, formattedValue: ''),
                ],
                highlightIndex: 5,
              ),
            ),
            dark: dark,
          ),
          _scenario(
            'progress ring',
            const FinoraProgressRing(progress: 0.64, child: Text('64%')),
            dark: dark,
          ),
        ],
      ),
    );
  }
}
