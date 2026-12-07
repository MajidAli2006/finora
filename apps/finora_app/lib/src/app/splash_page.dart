import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

/// Shown only while the stored session is being checked, so there is no
/// flash of the welcome screen for someone who is already signed in.
final class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return Scaffold(
      body: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: colors.brandGradient,
            borderRadius: FinoraRadii.card,
          ),
          child: const SizedBox.square(
            dimension: 72,
            child: Icon(
              Icons.auto_graph_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }
}
