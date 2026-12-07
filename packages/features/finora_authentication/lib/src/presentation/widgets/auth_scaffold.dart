import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

/// Shared chrome for the sign-in and registration forms: a brand mark, a
/// title block and a constrained column that stays readable on wide
/// screens.
final class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.title,
    required this.subtitle,
    required this.children,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: FinoraSpacing.xl,
            vertical: FinoraSpacing.lg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: StaggeredColumn(
                  spacing: FinoraSpacing.lg,
                  children: [
                    Column(
                      key: const ValueKey('title'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.textTheme.headlineMedium),
                        const SizedBox(height: FinoraSpacing.xs),
                        Text(
                          subtitle,
                          style: context.textTheme.bodyLarge?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline, animated error banner under a form.
final class FailureBanner extends StatelessWidget {
  const FailureBanner({required this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return AnimatedSize(
      duration: MotionPreferences.resolve(context, FinoraMotion.medium),
      curve: FinoraMotion.standard,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.expenseSoft,
                  borderRadius: FinoraRadii.control,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(FinoraSpacing.md),
                  child: Row(
                    spacing: FinoraSpacing.sm,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: colors.expense,
                        size: 20,
                      ),
                      Expanded(
                        child: Text(
                          message!,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colors.expense,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
