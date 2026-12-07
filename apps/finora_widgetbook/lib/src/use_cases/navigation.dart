import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

final navigationUseCases = <WidgetbookNode>[
  WidgetbookComponent(
    name: 'AdaptiveNavigationScaffold',
    useCases: [
      WidgetbookUseCase(
        name: 'Resize the viewport',
        builder: (context) => const _NavigationDemo(),
      ),
    ],
  ),
];

class _NavigationDemo extends StatefulWidget {
  const _NavigationDemo();

  @override
  State<_NavigationDemo> createState() => _NavigationDemoState();
}

class _NavigationDemoState extends State<_NavigationDemo> {
  int _index = 0;

  static const _items = [
    FinoraNavigationItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    FinoraNavigationItem(
      label: 'Accounts',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
    ),
    FinoraNavigationItem(
      label: 'Insights',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
      badge: true,
    ),
    FinoraNavigationItem(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) => AdaptiveNavigationScaffold(
    items: _items,
    selectedIndex: _index,
    onSelected: (i) => setState(() => _index = i),
    header: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: FinoraSpacing.sm,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: context.finoraColors.brandGradient,
            borderRadius: BorderRadius.circular(FinoraRadii.sm),
          ),
        ),
        if (FinoraLayout.of(context).sizeClass.isExpanded)
          Text('Finora', style: context.textTheme.titleLarge),
      ],
    ),
    body: ContentWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FinoraPageHeader(
            title: _items[_index].label,
            subtitle: 'Window: ${FinoraLayout.of(context).sizeClass.name}',
          ),
          const Expanded(
            child: EmptyState(icon: Icons.dashboard_customize_outlined),
          ),
        ],
      ),
    ),
  );
}
