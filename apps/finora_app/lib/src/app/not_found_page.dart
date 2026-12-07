import 'package:finora_app/l10n/generated/app_localizations.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

final class NotFoundPage extends StatelessWidget {
  const NotFoundPage({required this.onHome, super.key});

  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: EmptyState(
        icon: Icons.explore_off_outlined,
        title: l10n.notFoundTitle,
        message: l10n.notFoundBody,
        actionLabel: l10n.goHome,
        onAction: onHome,
      ),
    );
  }
}
