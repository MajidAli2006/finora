import 'package:finora_notifications/src/domain/entities/app_notification.dart';

/// The app decides where a notification leads from its type and reference.
abstract interface class NotificationsNavigation {
  void openNotification(AppNotification notification);
}
