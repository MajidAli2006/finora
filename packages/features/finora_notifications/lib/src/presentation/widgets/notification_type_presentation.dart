import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_notifications/l10n/generated/notifications_localizations.dart';
import 'package:finora_notifications/src/domain/entities/notification_type.dart';
import 'package:flutter/material.dart';

extension NotificationTypePresentation on NotificationType {
  IconData get icon => switch (this) {
    NotificationType.transaction => Icons.receipt_long_outlined,
    NotificationType.budget => Icons.pie_chart_outline_rounded,
    NotificationType.goal => Icons.flag_outlined,
    NotificationType.security => Icons.shield_outlined,
    NotificationType.system => Icons.notifications_none_rounded,
  };

  Color tint(FinoraColors colors) => switch (this) {
    NotificationType.transaction => colors.info,
    NotificationType.budget => colors.warning,
    NotificationType.goal => colors.income,
    NotificationType.security => colors.expense,
    NotificationType.system => colors.accent,
  };

  String label(NotificationsLocalizations l10n) => switch (this) {
    NotificationType.transaction => l10n.typeTransaction,
    NotificationType.budget => l10n.typeBudget,
    NotificationType.goal => l10n.typeGoal,
    NotificationType.security => l10n.typeSecurity,
    NotificationType.system => l10n.typeSystem,
  };
}
