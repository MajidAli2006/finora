import 'package:finora_core/finora_core.dart';
import 'package:finora_notifications/src/domain/entities/app_notification.dart';

abstract interface class NotificationRepository {
  Future<Result<List<AppNotification>>> fetchAll({
    CancellationToken? cancelToken,
  });

  Future<Result<void>> markRead(String id);

  Future<Result<void>> markAllRead();
}
