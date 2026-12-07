import 'package:finora_dashboard/l10n/generated/dashboard_localizations.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

/// A titled block with a "see all" action and three states: content,
/// an inline retry, or a quiet empty line. Keeps every section consistent.
final class DashboardSectionCard extends StatelessWidget {
  const DashboardSectionCard({
    required this.title,
    required this.onSeeAll,
    required this.failed,
    required this.retrying,
    required this.onRetry,
    required this.isEmpty,
    required this.emptyMessage,
    required this.child,
    super.key,
  });

  final String title;
  final VoidCallback onSeeAll;
  final bool failed;
  final bool retrying;
  final VoidCallback onRetry;
  final bool isEmpty;
  final String emptyMessage;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = DashboardLocalizations.of(context);
    final colors = context.finoraColors;
    final Widget body;
    if (failed) {
      body = ErrorState(
        key: const ValueKey('error'),
        message: l10n.sectionError,
        onRetry: retrying ? null : onRetry,
        compact: true,
      );
    } else if (isEmpty) {
      body = Padding(
        key: const ValueKey('empty'),
        padding: const EdgeInsets.symmetric(vertical: FinoraSpacing.md),
        child: Text(
          emptyMessage,
          style: context.textTheme.bodyMedium?.copyWith(
            color: colors.textSecondary,
          ),
        ),
      );
    } else {
      body = KeyedSubtree(key: const ValueKey('content'), child: child);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: title,
          actionLabel: l10n.seeAll,
          onAction: onSeeAll,
        ),
        AnimatedSwitcher(
          duration: MotionPreferences.resolve(context, FinoraMotion.medium),
          switchInCurve: FinoraMotion.enter,
          switchOutCurve: FinoraMotion.exit,
          child: body,
        ),
      ],
    );
  }
}
