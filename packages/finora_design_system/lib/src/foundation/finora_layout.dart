import 'package:finora_design_system/src/foundation/breakpoints.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/widgets.dart';

/// Layout facts derived from the window, read with `FinoraLayout.of(context)`.
@immutable
final class FinoraLayout {
  const FinoraLayout({required this.sizeClass, required this.width});

  factory FinoraLayout.of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return FinoraLayout(
      sizeClass: WindowSizeClass.fromWidth(width),
      width: width,
    );
  }

  final WindowSizeClass sizeClass;
  final double width;

  double get gutter => switch (sizeClass) {
    WindowSizeClass.compact => FinoraSpacing.gutterCompact,
    WindowSizeClass.medium => FinoraSpacing.gutterMedium,
    WindowSizeClass.expanded => FinoraSpacing.gutterExpanded,
  };

  /// Grid columns for card layouts.
  int get columns => switch (sizeClass) {
    WindowSizeClass.compact => 1,
    WindowSizeClass.medium => 2,
    WindowSizeClass.expanded => 3,
  };

  EdgeInsets get pagePadding => EdgeInsets.symmetric(horizontal: gutter);
}

/// Constrains content to a readable width on large screens and applies the
/// breakpoint gutter.
final class ContentWidth extends StatelessWidget {
  const ContentWidth({
    required this.child,
    super.key,
    this.maxWidth = FinoraSpacing.contentMaxWidth,
  });

  final Widget child;
  final double maxWidth;

  /// Width left for [child] when `available` is on offer, so callers that
  /// must size something up front (a pinned header, say) can measure text
  /// against the width it will really get.
  static double innerWidth(
    BuildContext context,
    double available, {
    double maxWidth = FinoraSpacing.contentMaxWidth,
  }) {
    final gutter = FinoraLayout.of(context).gutter;
    final content = available < maxWidth ? available : maxWidth;
    final inner = content - gutter * 2;
    return inner < 0 ? 0 : inner;
  }

  @override
  Widget build(BuildContext context) {
    final layout = FinoraLayout.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: layout.pagePadding, child: child),
      ),
    );
  }
}
