import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_notifications/src/data/models/notification_dto.dart';
import 'package:finora_notifications/src/data/sources/notification_data_source.dart';
import 'package:finora_storage/finora_storage.dart';

/// Demo-mode inbox: seeded from the fixture once, then read state persists
/// locally so a notice the user opened stays read after a restart.
final class LocalNotificationDataSource implements NotificationDataSource {
  LocalNotificationDataSource({
    required this._fixtures,
    required this._store,
    required this._simulator,
    required this._clock,
  });

  static const fixtureName = 'notifications.json';
  static const storageKey = 'inbox';

  final FixtureReader _fixtures;
  final KeyValueStore _store;
  final LatencySimulator _simulator;
  final Clock _clock;
  List<NotificationDto>? _items;

  Future<List<NotificationDto>> _load() async {
    final cached = _items;
    if (cached != null) return cached;
    final stored = await _store.read(storageKey);
    if (stored is List<Object?>) {
      return _items = stored
          .cast<Map<String, Object?>>()
          .map(NotificationDto.fromJson)
          .toList();
    }
    final raw = await _fixtures.read(fixtureName);
    if (raw is! List<Object?>) {
      throw const FormatException('notifications fixture must be a list');
    }
    final now = _clock.now();
    final seeded = raw
        .cast<Map<String, Object?>>()
        .map((row) => NotificationDto.fromFixture(row, now: now))
        .toList();
    await _persist(seeded);
    return _items = seeded;
  }

  Future<void> _persist(List<NotificationDto> items) => _store.write(
    storageKey,
    items.map((n) => n.toJson()).toList(growable: false),
  );

  @override
  Future<List<NotificationDto>> fetchAll({CancellationToken? cancelToken}) =>
      _simulator.run(() async => List.unmodifiable(await _load()));

  @override
  Future<void> markRead(String id) => _simulator.run(() async {
    final items = await _load();
    final index = items.indexWhere((n) => n.id == id);
    if (index == -1) {
      throw HttpStatusException(statusCode: 404, path: '/notifications/$id');
    }
    items[index] = items[index].asRead();
    await _persist(items);
  });

  @override
  Future<void> markAllRead() => _simulator.run(() async {
    final items = await _load();
    for (var i = 0; i < items.length; i++) {
      items[i] = items[i].asRead();
    }
    await _persist(items);
  });
}
