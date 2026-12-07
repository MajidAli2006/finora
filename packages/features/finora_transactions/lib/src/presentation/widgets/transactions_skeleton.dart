import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

final class TransactionsSkeleton extends StatelessWidget {
  const TransactionsSkeleton({super.key, this.rows = 8});

  final int rows;

  @override
  Widget build(BuildContext context) => SkeletonGroup(
    child: Column(
      children: [
        for (var i = 0; i < rows; i++)
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: FinoraSpacing.lg,
              vertical: FinoraSpacing.md,
            ),
            child: Row(
              spacing: FinoraSpacing.md,
              children: [
                FinoraSkeleton.circle(size: 44),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: FinoraSpacing.sm,
                    children: [
                      FinoraSkeleton(width: 150),
                      FinoraSkeleton(width: 90, height: 12),
                    ],
                  ),
                ),
                FinoraSkeleton(width: 70),
              ],
            ),
          ),
      ],
    ),
  );
}
