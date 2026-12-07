import 'package:finora_design_system/src/atoms/finora_badge.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// "Up 12%" / "Down £40" pill. [positiveIsGood] flips the colour mapping
/// for spending, where going down is the good news.
final class TrendDelta extends StatelessWidget {
  const TrendDelta({
    required this.sign,
    required this.formattedAmount,
    super.key,
    this.positiveIsGood = true,
  });

  /// -1, 0 or 1.
  final int sign;
  final String formattedAmount;
  final bool positiveIsGood;

  @override
  Widget build(BuildContext context) {
    final l10n = context.dsL10n;
    if (sign == 0) {
      return FinoraBadge(label: l10n.unchanged, icon: Icons.remove_rounded);
    }
    final good = (sign > 0) == positiveIsGood;
    return FinoraBadge(
      label: sign > 0
          ? l10n.increasedBy(formattedAmount)
          : l10n.decreasedBy(formattedAmount),
      icon: sign > 0
          ? Icons.arrow_upward_rounded
          : Icons.arrow_downward_rounded,
      tone: good ? FinoraBadgeTone.success : FinoraBadgeTone.danger,
    );
  }
}
