import 'package:finora_core/finora_core.dart';
import 'package:finora_notifications/src/data/models/notification_dto.dart';

abstract interface class NotificationDataSource {
  Future<List<NotificationDto>> fetchAll({CancellationToken? cancelToken});

  Future<void> markRead(String id);

  Future<void> markAllRead();
}
