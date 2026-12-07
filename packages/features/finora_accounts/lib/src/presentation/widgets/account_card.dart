import 'package:finora_accounts/src/domain/entities/account.dart';
import 'package:finora_accounts/src/presentation/widgets/account_formatting.dart';
import 'package:finora_accounts/src/presentation/widgets/account_type_presentation.dart';
import 'package:finora_accounts/src/presentation/widgets/masked_amount.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

/// How an [AccountCard] arranges itself.
///
/// [row] is the overview list; [tile] is a tinted vertical card for
/// carousels and grids, where the name needs the full width.
enum AccountCardLayout { row, tile }

/// One account. The avatar is a hero shared with the detail page header.
/// Names and institutions wrap rather than truncate.
final class AccountCard extends StatelessWidget {
  const AccountCard({
    required this.account,
    required this.hidden,
    super.key,
    this.onTap,
    this.layout = AccountCardLayout.row,
  });

  final Account account;
  final bool hidden;
  final VoidCallback? onTap;
  final AccountCardLayout layout;

  static String heroTag(Account account) => 'account-avatar-${account.id}';

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final format = AccountFormatting.of(context);
    final l10n = format.l10n;
    final balanceText = format.balance(account.balance, hidden: hidden);
    final balanceColor = account.balance.isNegative
        ? colors.expense
        : colors.textPrimary;
    final institution =
        '${account.institution} · ${l10n.endingIn(account.maskedNumber)}';

    return Semantics(
      label: l10n.accountSemantics(
        account.name,
        account.type.label(l10n),
        hidden ? l10n.balancesHidden : balanceText,
      ),
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: switch (layout) {
        AccountCardLayout.row => _RowCard(
          account: account,
          institution: institution,
          balanceText: balanceText,
          balanceColor: balanceColor,
          hidden: hidden,
          onTap: onTap,
        ),
        AccountCardLayout.tile => _TileCard(
          account: account,
          institution: institution,
          balanceText: balanceText,
          balanceColor: balanceColor,
          hidden: hidden,
          onTap: onTap,
        ),
      },
    );
  }
}

class _RowCard extends StatelessWidget {
  const _RowCard({
    required this.account,
    required this.institution,
    required this.balanceText,
    required this.balanceColor,
    required this.hidden,
    required this.onTap,
  });

  final Account account;
  final String institution;
  final String balanceText;
  final Color balanceColor;
  final bool hidden;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final stacked = FinoraTextScale.of(context).isLarge;
    final balance = MaskedAmount(
      text: balanceText,
      hidden: hidden,
      textAlign: stacked ? TextAlign.start : TextAlign.end,
      style: context.textTheme.titleMedium!.copyWith(
        fontWeight: FontWeight.w700,
        color: balanceColor,
      ),
    );
    return FinoraCard(
      onTap: onTap,
      child: Row(
        spacing: FinoraSpacing.md,
        children: [
          Hero(
            tag: AccountCard.heroTag(account),
            child: FinoraAvatar(
              icon: account.type.icon,
              seed: account.colorIndex,
              size: 48,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: FinoraSpacing.xxs,
              children: [
                Text(account.name, style: context.textTheme.titleMedium),
                Text(
                  institution,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                if (stacked)
                  Padding(
                    padding: const EdgeInsets.only(top: FinoraSpacing.xs),
                    child: balance,
                  ),
              ],
            ),
          ),
          if (!stacked) Flexible(child: balance),
          Icon(
            Icons.chevron_right_rounded,
            color: colors.textMuted,
            textDirection: Directionality.of(context),
          ),
        ],
      ),
    );
  }
}

class _TileCard extends StatelessWidget {
  const _TileCard({
    required this.account,
    required this.institution,
    required this.balanceText,
    required this.balanceColor,
    required this.hidden,
    required this.onTap,
  });

  final Account account;
  final String institution;
  final String balanceText;
  final Color balanceColor;
  final bool hidden;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final l10n = AccountFormatting.of(context).l10n;
    final tint = colors.chartColor(account.colorIndex);
    return FinoraCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              tint.withValues(alpha: context.isDark ? 0.22 : 0.14),
              tint.withValues(alpha: 0.02),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(FinoraSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: AccountCard.heroTag(account),
                    child: FinoraAvatar(
                      icon: account.type.icon,
                      seed: account.colorIndex,
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: FinoraBadge(label: account.type.label(l10n)),
                  ),
                ],
              ),
              const SizedBox(height: FinoraSpacing.lg),
              Text(account.name, style: context.textTheme.titleMedium),
              const SizedBox(height: FinoraSpacing.xxs),
              Text(
                institution,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: FinoraSpacing.lg),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: MaskedAmount(
                  text: balanceText,
                  hidden: hidden,
                  style: context.textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.w800,
                    color: balanceColor,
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
