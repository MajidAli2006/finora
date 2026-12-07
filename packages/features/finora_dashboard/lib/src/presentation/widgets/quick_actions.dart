import 'package:finora_dashboard/l10n/generated/dashboard_localizations.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

/// Three shortcuts under the net-worth card.
final class QuickActions extends StatelessWidget {
  const QuickActions({
    required this.onInsights,
    required this.onTransactions,
    required this.onGoals,
    super.key,
  });

  final VoidCallback onInsights;
  final VoidCallback onTransactions;
  final VoidCallback onGoals;

  @override
  Widget build(BuildContext context) {
    final l10n = DashboardLocalizations.of(context);
    return Row(
      spacing: FinoraSpacing.md,
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.donut_large_rounded,
            label: l10n.quickInsights,
            onTap: onInsights,
          ),
        ),
        Expanded(
          child: _QuickAction(
            icon: Icons.receipt_long_rounded,
            label: l10n.quickTransactions,
            onTap: onTransactions,
          ),
        ),
        Expanded(
          child: _QuickAction(
            icon: Icons.flag_rounded,
            label: l10n.quickGoals,
            onTap: onGoals,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return FinoraCard(
      padding: const EdgeInsets.symmetric(
        vertical: FinoraSpacing.lg,
        horizontal: FinoraSpacing.sm,
      ),
      onTap: onTap,
      semanticLabel: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: colors.brandGradient,
              borderRadius: FinoraRadii.control,
              boxShadow: FinoraShadows.glow(colors.accent),
            ),
            child: SizedBox.square(
              dimension: 44,
              child: Icon(icon, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(height: FinoraSpacing.md),
          Text(
            label,
            style: context.textTheme.labelMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
