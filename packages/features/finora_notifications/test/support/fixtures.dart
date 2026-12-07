import 'package:finora_core/finora_core.dart';
import 'package:finora_notifications/finora_notifications.dart';

final clock = FixedClock(DateTime(2026, 6, 15, 12));

AppNotification notification({
  required String id,
  required int hoursAgo,
  NotificationType type = NotificationType.transaction,
  String title = 'Large payment',
  String body = 'Riverside Lettings charged £1,425.00.',
  bool isRead = false,
  String? referenceId,
}) => AppNotification(
  id: id,
  type: type,
  title: title,
  body: body,
  receivedAt: clock.now().subtract(Duration(hours: hoursAgo)),
  isRead: isRead,
  referenceId: referenceId,
);

Map<String, Object?> fixtureRow({
  required String id,
  required int hoursAgo,
  String type = 'transaction',
  bool read = false,
}) => {
  'id': id,
  'type': type,
  'title': 'Title $id',
  'body': 'Body $id',
  'hoursAgo': hoursAgo,
  'read': read,
  'referenceId': null,
};
