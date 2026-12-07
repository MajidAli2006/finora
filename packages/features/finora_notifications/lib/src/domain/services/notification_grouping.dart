import 'package:equatable/equatable.dart';
import 'package:finora_notifications/src/domain/entities/app_notification.dart';
import 'package:finora_notifications/src/domain/entities/notification_type.dart';

enum NotificationSection { today, thisWeek, earlier }

final class NotificationGroup extends Equatable {
  const NotificationGroup({required this.section, required this.items});

  final NotificationSection section;
  final List<AppNotification> items;

  @override
  List<Object?> get props => [section, items];
}

/// Pure list arithmetic shared by the page and the digest card.
abstract final class NotificationGrouping {
  /// Newest first, split into today, the past seven days and the rest.
  /// Empty sections are omitted.
  static List<NotificationGroup> bySection(
    Iterable<AppNotification> notifications, {
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = DateTime(now.year, now.month, now.day - 7);
    final sorted = notifications.toList()
      ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    final buckets = <NotificationSection, List<AppNotification>>{};
    for (final notification in sorted) {
      final section = !notification.receivedAt.isBefore(today)
          ? NotificationSection.today
          : !notification.receivedAt.isBefore(weekAgo)
          ? NotificationSection.thisWeek
          : NotificationSection.earlier;
      buckets.putIfAbsent(section, () => []).add(notification);
    }
    return [
      for (final section in NotificationSection.values)
        if (buckets[section] case final items?)
          NotificationGroup(section: section, items: items),
    ];
  }

  static int unreadCount(Iterable<AppNotification> notifications) =>
      notifications.where((n) => !n.isRead).length;

  /// Unread counts per type, omitting types with none; feeds the digest.
  static Map<NotificationType, int> unreadByType(
    Iterable<AppNotification> notifications,
  ) {
    final counts = <NotificationType, int>{};
    for (final n in notifications.where((n) => !n.isRead)) {
      counts.update(n.type, (c) => c + 1, ifAbsent: () => 1);
    }
    return counts;
  }
}
