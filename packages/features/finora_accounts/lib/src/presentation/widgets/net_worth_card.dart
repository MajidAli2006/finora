import 'package:finora_accounts/src/domain/services/net_worth_calculator.dart';
import 'package:finora_accounts/src/presentation/widgets/account_formatting.dart';
import 'package:finora_accounts/src/presentation/widgets/masked_amount.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

/// Headline net worth on the brand gradient, with assets and liabilities
/// in glass pills beneath. The total counts up on first appearance and on
/// refresh. Everything wraps, so the card simply grows at large text sizes.
final class NetWorthCard extends StatelessWidget {
  const NetWorthCard({
    required this.summary,
    required this.hidden,
    required this.onToggleHidden,
    super.key,
  });

  final NetWorthSummary summary;
  final bool hidden;
  final VoidCallback onToggleHidden;

  @override
  Widget build(BuildContext context) {
    final format = AccountFormatting.of(context);
    final l10n = format.l10n;
    const onBrand = Colors.white;
    final headline = FinoraTypography.numeric(
      context.textTheme.displayMedium!.copyWith(color: onBrand),
    );

    return FinoraCard(
      style: FinoraCardStyle.brand,
      borderRadius: FinoraRadii.hero,
      padding: const EdgeInsets.all(FinoraSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: FinoraSpacing.sm),
                  child: Text(
                    l10n.netWorth.toUpperCase(),
                    style: FinoraTypography.eyebrow(
                      context.textTheme.labelSmall!.copyWith(
                        color: onBrand.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
                ),
              ),
              Semantics(
                toggled: hidden,
                child: IconButton(
                  onPressed: onToggleHidden,
                  tooltip: hidden ? l10n.showBalances : l10n.hideBalances,
                  style: IconButton.styleFrom(
                    foregroundColor: onBrand,
                    backgroundColor: onBrand.withValues(alpha: 0.16),
                  ),
                  icon: AnimatedSwitcher(
                    duration: MotionPreferences.resolve(
                      context,
                      FinoraMotion.fast,
                    ),
                    child: Icon(
                      hidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      key: ValueKey(hidden),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FinoraSpacing.sm),
          // A figure must never break across lines, so at very large text
          // it shrinks to the card's width instead.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: hidden
                ? MaskedAmount(
                    text: format.money.format(summary.total),
                    hidden: true,
                    style: headline,
                  )
                : AnimatedCount(
                    value: summary.total.minorUnits,
                    builder: (context, value) {
                      final text = format.money.format(
                        Money(minorUnits: value, currency: summary.currency),
                      );
                      return MaskedAmount(
                        text: text,
                        hidden: false,
                        style: headline,
                      );
                    },
                  ),
          ),
          const SizedBox(height: FinoraSpacing.xl),
          Wrap(
            spacing: FinoraSpacing.sm,
            runSpacing: FinoraSpacing.sm,
            children: [
              _Figure(
                caption: l10n.assets,
                value: format.balance(summary.assets, hidden: hidden),
                hidden: hidden,
                icon: Icons.trending_up_rounded,
              ),
              _Figure(
                caption: l10n.liabilities,
                value: format.balance(summary.liabilities, hidden: hidden),
                hidden: hidden,
                icon: Icons.trending_down_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.caption,
    required this.value,
    required this.hidden,
    required this.icon,
  });

  final String caption;
  final String value;
  final bool hidden;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    const onBrand = Colors.white;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: onBrand.withValues(alpha: 0.14),
          borderRadius: FinoraRadii.control,
          border: Border.all(color: onBrand.withValues(alpha: 0.18)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FinoraSpacing.md,
            vertical: FinoraSpacing.sm + FinoraSpacing.xxs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: FinoraSpacing.xxs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: FinoraSpacing.xs,
                children: [
                  Icon(icon, size: 14, color: onBrand.withValues(alpha: 0.85)),
                  Flexible(
                    child: Text(
                      caption,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: onBrand.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: MaskedAmount(
                  text: value,
                  hidden: hidden,
                  style: context.textTheme.titleMedium!.copyWith(
                    color: onBrand,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
