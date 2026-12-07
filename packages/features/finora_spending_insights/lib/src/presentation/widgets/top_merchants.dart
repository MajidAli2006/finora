import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_summary.dart';
import 'package:finora_spending_insights/src/presentation/widgets/spending_formatting.dart';
import 'package:flutter/material.dart';

final class TopMerchants extends StatelessWidget {
  const TopMerchants({required this.merchants, super.key});

  final List<MerchantSpend> merchants;

  /// Sits beside the name at normal text size and beneath it at large text,
  /// where the two would not fit on one line.
  Widget _amount(
    BuildContext context,
    SpendingFormatting format,
    MerchantSpend merchant,
  ) => Text(
    format.money.format(merchant.total),
    style: FinoraTypography.numeric(context.textTheme.bodyMedium!),
  );

  @override
  Widget build(BuildContext context) {
    final format = SpendingFormatting.of(context);
    final l10n = format.l10n;
    final colors = context.finoraColors;
    final large = FinoraTextScale.of(context).isLarge;
    final top = merchants.isEmpty ? null : merchants.first.total;
    return FinoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.topMerchants, style: context.textTheme.titleMedium),
          const SizedBox(height: FinoraSpacing.sm),
          for (final (index, merchant) in merchants.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: FinoraSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      FinoraAvatar(
                        initials: merchant.merchant.isEmpty
                            ? '?'
                            : merchant.merchant[0].toUpperCase(),
                        seed: index,
                        size: 36,
                        semanticLabel: merchant.merchant,
                      ),
                      const SizedBox(width: FinoraSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              merchant.merchant,
                              style: context.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              l10n.visits(merchant.count),
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            if (large) _amount(context, format, merchant),
                          ],
                        ),
                      ),
                      if (!large) _amount(context, format, merchant),
                    ],
                  ),
                  const SizedBox(height: FinoraSpacing.sm),
                  ClipRRect(
                    borderRadius: FinoraRadii.chip,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(
                        end: top == null ? 0 : merchant.total.ratioOf(top),
                      ),
                      duration: MotionPreferences.resolve(
                        context,
                        FinoraMotion.slow,
                      ),
                      curve: FinoraMotion.emphasised,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: colors.surfaceMuted,
                        color: colors.chartColor(index),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
