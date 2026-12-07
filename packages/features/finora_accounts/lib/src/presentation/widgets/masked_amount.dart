import 'package:finora_accounts/src/presentation/widgets/account_formatting.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

/// An amount that cross-fades to a mask in privacy mode.
///
/// The mask is announced to screen readers as "balances hidden" rather than
/// as a string of bullets.
final class MaskedAmount extends StatelessWidget {
  const MaskedAmount({
    required this.text,
    required this.hidden,
    required this.style,
    super.key,
    this.textAlign,
  });

  final String text;
  final bool hidden;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final l10n = AccountFormatting.of(context).l10n;
    final duration = MotionPreferences.resolve(context, FinoraMotion.medium);
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: FinoraMotion.enter,
      switchOutCurve: FinoraMotion.exit,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: Text(
        hidden ? AccountFormatting.mask : text,
        key: ValueKey(hidden),
        style: FinoraTypography.numeric(style),
        textAlign: textAlign,
        semanticsLabel: hidden ? l10n.balancesHidden : text,
      ),
    );
  }
}
