import 'package:finora_design_system/src/atoms/finora_icon_button.dart';
import 'package:finora_design_system/src/foundation/text_scale.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:finora_design_system/src/tokens/finora_typography.dart';
import 'package:flutter/material.dart';

/// Page header: an eyebrow caption, a large title and trailing actions.
/// Used inside scroll views so the title scrolls with content.
///
/// Like [AppBar], it shows a back button when the enclosing route can be
/// dismissed and no [leading] widget was given, so pushed pages that use
/// this header instead of an app bar stay navigable. The title is never
/// broken to make room: when the actions do not fit beside it on one line,
/// or at large text sizes, they move onto their own row above it.
final class FinoraPageHeader extends StatelessWidget {
  const FinoraPageHeader({
    required this.title,
    super.key,
    this.subtitle,
    this.actions = const [],
    this.leading,
    this.automaticallyImplyLeading = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final leading = this.leading ?? _impliedLeading(context);
    final stacked = FinoraTextScale.of(context).isLarge;

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: FinoraSpacing.xs,
      children: [
        if (subtitle != null)
          Text(
            subtitle!.toUpperCase(),
            style: FinoraTypography.eyebrow(
              context.textTheme.labelSmall!.copyWith(color: colors.accent),
            ),
          ),
        Semantics(
          header: true,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: FinoraTextScale.displayMax,
            child: Text(title, style: context.textTheme.headlineLarge),
          ),
        ),
      ],
    );

    final chrome = [?leading, ...actions];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FinoraSpacing.lg),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: FinoraSpacing.sm,
              children: [
                if (chrome.isNotEmpty)
                  Wrap(
                    spacing: FinoraSpacing.sm,
                    runSpacing: FinoraSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: chrome,
                  ),
                titleBlock,
              ],
            )
          : OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              spacing: FinoraSpacing.md,
              overflowSpacing: FinoraSpacing.sm,
              // Laid out bottom-up on overflow so the actions row lands
              // above the title, matching the large-text layout.
              overflowDirection: VerticalDirection.up,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: FinoraSpacing.md,
                  children: [
                    ?leading,
                    Flexible(child: titleBlock),
                  ],
                ),
                if (actions.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: FinoraSpacing.sm,
                    children: actions,
                  ),
              ],
            ),
    );
  }

  Widget? _impliedLeading(BuildContext context) {
    if (!automaticallyImplyLeading) return null;
    final route = ModalRoute.of(context);
    if (route == null || !route.impliesAppBarDismissal) return null;
    return FinoraIconButton(
      icon: Icons.arrow_back_ios_new_rounded,
      semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
      filled: true,
      onPressed: () => Navigator.maybePop(context),
    );
  }
}
