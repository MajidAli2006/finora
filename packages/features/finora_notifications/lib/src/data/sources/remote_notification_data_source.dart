import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_notifications/src/data/models/notification_dto.dart';
import 'package:finora_notifications/src/data/sources/notification_data_source.dart';

final class RemoteNotificationDataSource implements NotificationDataSource {
  const RemoteNotificationDataSource(this._client);

  final ApiClient _client;

  @override
  Future<List<NotificationDto>> fetchAll({
    CancellationToken? cancelToken,
  }) async {
    final rows = await _client.getList(
      '/notifications',
      cancelToken: cancelToken,
    );
    return rows.map(NotificationDto.fromJson).toList(growable: false);
  }

  @override
  Future<void> markRead(String id) => _client.post('/notifications/$id/read');

  @override
  Future<void> markAllRead() => _client.post('/notifications/read-all');
}
