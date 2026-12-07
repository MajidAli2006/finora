import 'package:finora_app/l10n/generated/app_localizations.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Wraps the stateful shell in the adaptive navigation chrome: bottom bar on
/// phones, rail on tablets, sidebar on desktop and wide web.
final class ShellScaffold extends StatelessWidget {
  const ShellScaffold({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdaptiveNavigationScaffold(
      items: [
        FinoraNavigationItem(
          label: l10n.navHome,
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
        ),
        FinoraNavigationItem(
          label: l10n.navAccounts,
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet_rounded,
        ),
        FinoraNavigationItem(
          label: l10n.navInsights,
          icon: Icons.donut_large_outlined,
          selectedIcon: Icons.donut_large_rounded,
        ),
        FinoraNavigationItem(
          label: l10n.navGoals,
          icon: Icons.flag_outlined,
          selectedIcon: Icons.flag_rounded,
        ),
      ],
      selectedIndex: shell.currentIndex,
      // Re-selecting the active tab pops it back to its root, the behaviour
      // people expect from a tab bar.
      onSelected: (index) => shell.goBranch(
        index,
        initialLocation: index == shell.currentIndex,
      ),
      header: _SidebarBrand(label: l10n.appName),
      body: shell,
    );
  }
}

class _SidebarBrand extends StatelessWidget {
  const _SidebarBrand({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return Row(
      spacing: FinoraSpacing.md,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: colors.brandGradient,
            borderRadius: FinoraRadii.control,
          ),
          child: const SizedBox.square(
            dimension: 36,
            child: Icon(
              Icons.auto_graph_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
        Text(
          label,
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
