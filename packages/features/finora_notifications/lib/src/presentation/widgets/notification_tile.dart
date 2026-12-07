import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_notifications/l10n/generated/notifications_localizations.dart';
import 'package:finora_notifications/src/domain/entities/app_notification.dart';
import 'package:finora_notifications/src/presentation/widgets/notification_type_presentation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// One inbox row. Unread rows carry a dot and a heavier title; the dot
/// fades out when the row is read.
final class NotificationTile extends StatelessWidget {
  const NotificationTile({
    required this.notification,
    required this.now,
    super.key,
    this.onTap,
  });

  final AppNotification notification;
  final DateTime now;
  final VoidCallback? onTap;

  String _time(String locale) {
    final at = notification.receivedAt;
    final sameDay =
        at.year == now.year && at.month == now.month && at.day == now.day;
    return sameDay
        ? DateFormat.jm(locale).format(at)
        : DateFormat.MMMd(locale).format(at);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final l10n = NotificationsLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final tint = notification.type.tint(colors);
    final time = _time(locale);
    final unread = !notification.isRead;

    return Semantics(
      label: l10n.notificationSemantics(
        unread ? l10n.unread : l10n.read,
        notification.title,
        notification.body,
        time,
      ),
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FinoraSpacing.lg,
            vertical: FinoraSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: FinoraSpacing.md,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.14),
                  borderRadius: FinoraRadii.tile,
                ),
                child: SizedBox.square(
                  dimension: 42,
                  child: Icon(notification.type.icon, color: tint, size: 20),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: FinoraSpacing.xxs,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: FinoraSpacing.sm,
                      children: [
                        Text(
                          notification.title,
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: unread
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        Text(
                          time,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      notification.body,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: unread ? 1 : 0,
                duration: MotionPreferences.resolve(
                  context,
                  FinoraMotion.medium,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: FinoraSpacing.xs),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
