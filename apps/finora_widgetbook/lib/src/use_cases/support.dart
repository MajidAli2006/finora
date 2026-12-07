import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

/// Places a use case on the app background with page padding, the way it
/// appears in the product.
Widget onPage(Widget child, {double? width}) => Builder(
  builder: (context) => ColoredBox(
    color: context.finoraColors.background,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(FinoraSpacing.xl),
        child: SizedBox(width: width, child: child),
      ),
    ),
  ),
);
