import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_widgetbook/src/use_cases/support.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

final moleculeUseCases = <WidgetbookNode>[
  WidgetbookComponent(
    name: 'StatTile',
    useCases: [
      WidgetbookUseCase(
        name: 'Metrics row',
        builder: (context) => onPage(
          width: 560,
          Row(
            spacing: FinoraSpacing.md,
            children: [
              const Expanded(
                child: StatTile(
                  caption: 'Net worth',
                  value: '£42,910.00',
                  style: FinoraCardStyle.brand,
                ),
              ),
              Expanded(
                child: StatTile(
                  caption: 'Spent this month',
                  value: '£1,284.20',
                  icon: Icons.payments_outlined,
                  trailing: TrendDelta(
                    sign: context.knobs.boolean(label: 'Spending up') ? 1 : -1,
                    formattedAmount: '8%',
                    positiveIsGood: false,
                  ),
                ),
              ),
              const Expanded(
                child: StatTile(
                  caption: 'Savings',
                  value: '£6,400',
                  trailing: Sparkline(values: [2, 3, 2.5, 4, 3.8, 5, 6]),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'FinoraListTile',
    useCases: [
      WidgetbookUseCase(
        name: 'Transactions',
        builder: (context) => onPage(
          width: 400,
          FinoraCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                FinoraListTile(
                  leading: const FinoraAvatar(initials: 'WF', seed: 2),
                  title: 'Whole Foods Market',
                  subtitle: 'Groceries · Yesterday',
                  trailing: Text(
                    '-£64.20',
                    style: FinoraTypography.numeric(
                      context.textTheme.bodyLarge!,
                    ),
                  ),
                  onTap: () {},
                ),
                const Divider(),
                FinoraListTile(
                  leading: const FinoraAvatar(
                    icon: Icons.work_outline_rounded,
                    seed: 1,
                  ),
                  title: 'Salary',
                  subtitle: 'Income · 1 Dec',
                  trailing: Text(
                    '+£3,200.00',
                    style: FinoraTypography.numeric(
                      context.textTheme.bodyLarge!.copyWith(
                        color: context.finoraColors.income,
                      ),
                    ),
                  ),
                  trailingSubtitle: 'Current',
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'SegmentedControl',
    useCases: [
      WidgetbookUseCase(
        name: 'Period picker',
        builder: (context) => onPage(width: 320, const _SegmentedDemo()),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'States',
    useCases: [
      WidgetbookUseCase(
        name: 'Empty',
        builder: (context) => onPage(
          EmptyState(
            icon: Icons.savings_outlined,
            title: 'No goals yet',
            message: 'Create a goal to start putting money aside.',
            actionLabel: 'Create goal',
            onAction: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Error',
        builder: (context) => onPage(
          ErrorState(
            message: 'Check your connection and try again.',
            onRetry: () {},
          ),
        ),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'FinoraSwitchTile',
    useCases: [
      WidgetbookUseCase(
        name: 'Setting',
        builder: (context) => onPage(width: 360, const _SwitchDemo()),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Feedback',
    useCases: [
      WidgetbookUseCase(
        name: 'Snack bars',
        builder: (context) => onPage(
          Builder(
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              spacing: FinoraSpacing.sm,
              children: [
                for (final tone in FeedbackTone.values)
                  FinoraButton.secondary(
                    label: tone.name,
                    onPressed: () => FinoraFeedback.show(
                      context,
                      'This is a ${tone.name} message',
                      tone: tone,
                      actionLabel: 'Undo',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  ),
];

class _SegmentedDemo extends StatefulWidget {
  const _SegmentedDemo();

  @override
  State<_SegmentedDemo> createState() => _SegmentedDemoState();
}

class _SegmentedDemoState extends State<_SegmentedDemo> {
  String _selected = 'month';

  @override
  Widget build(BuildContext context) => SegmentedControl<String>(
    options: const [
      SegmentOption(value: 'week', label: 'Week'),
      SegmentOption(value: 'month', label: 'Month'),
      SegmentOption(value: 'year', label: 'Year'),
    ],
    selected: _selected,
    onChanged: (value) => setState(() => _selected = value),
  );
}

class _SwitchDemo extends StatefulWidget {
  const _SwitchDemo();

  @override
  State<_SwitchDemo> createState() => _SwitchDemoState();
}

class _SwitchDemoState extends State<_SwitchDemo> {
  bool _value = true;

  @override
  Widget build(BuildContext context) => FinoraCard(
    padding: EdgeInsets.zero,
    child: FinoraSwitchTile(
      icon: Icons.fingerprint_rounded,
      title: 'Biometric unlock',
      subtitle: 'Require Face ID when returning to the app',
      value: _value,
      onChanged: (value) => setState(() => _value = value),
    ),
  );
}
