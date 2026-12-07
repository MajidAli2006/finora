import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/widgets.dart';

/// Trailing space for a scroll view so the last item clears the floating
/// navigation dock and the home indicator.
final class SliverBottomSpacer extends StatelessWidget {
  const SliverBottomSpacer({super.key, this.extra = FinoraSpacing.huge});

  final double extra;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.only(
      bottom: extra + MediaQuery.paddingOf(context).bottom,
    ),
  );
}
