import 'package:finora_design_system/src/foundation/breakpoints.dart';
import 'package:finora_design_system/src/foundation/finora_layout.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

/// Presents [builder] as a bottom sheet on compact screens and a centred
/// dialog on larger ones, so one call site adapts to the device.
Future<T?> showFinoraSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  bool isDismissible = true,
}) {
  final layout = FinoraLayout.of(context);
  if (layout.sizeClass == WindowSizeClass.compact) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: isDismissible,
      builder: (context) => _SheetBody(title: title, child: builder(context)),
    );
  }
  return showDialog<T>(
    context: context,
    barrierDismissible: isDismissible,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(FinoraSpacing.xxl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: _SheetBody(title: title, child: builder(context)),
      ),
    ),
  );
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.child, this.title});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      left: FinoraSpacing.xl,
      right: FinoraSpacing.xl,
      top: FinoraSpacing.md,
      bottom: FinoraSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FinoraSpacing.lg,
      children: [
        if (title != null)
          Semantics(
            header: true,
            child: Text(title!, style: context.textTheme.headlineSmall),
          ),
        child,
      ],
    ),
  );
}
