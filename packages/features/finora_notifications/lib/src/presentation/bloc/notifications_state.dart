import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_notifications/src/domain/entities/app_notification.dart';
import 'package:finora_notifications/src/domain/services/notification_grouping.dart';

enum NotificationsStatus { initial, loading, success, failure }

final class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.notifications = const [],
    this.isRefreshing = false,
    this.failure,
  });

  final NotificationsStatus status;
  final List<AppNotification> notifications;
  final bool isRefreshing;
  final Failure? failure;

  int get unreadCount => NotificationGrouping.unreadCount(notifications);

  bool get hasUnread => unreadCount > 0;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? notifications,
    bool? isRefreshing,
    Failure? Function()? failure,
  }) => NotificationsState(
    status: status ?? this.status,
    notifications: notifications ?? this.notifications,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, notifications, isRefreshing, failure];
}
