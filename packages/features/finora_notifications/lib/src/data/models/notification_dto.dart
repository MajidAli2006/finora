import 'package:finora_notifications/src/domain/entities/app_notification.dart';
import 'package:finora_notifications/src/domain/entities/notification_type.dart';

/// Wire/storage form; the fixture carries `hoursAgo` instead of a date.
final class NotificationDto {
  const NotificationDto({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.receivedAt,
    required this.read,
    this.referenceId,
  });

  factory NotificationDto.fromJson(Map<String, Object?> json) =>
      NotificationDto(
        id: json['id']! as String,
        type: json['type']! as String,
        title: json['title']! as String,
        body: json['body']! as String,
        receivedAt: DateTime.parse(json['receivedAt']! as String),
        read: json['read'] == true,
        referenceId: json['referenceId'] as String?,
      );

  factory NotificationDto.fromFixture(
    Map<String, Object?> json, {
    required DateTime now,
  }) => NotificationDto(
    id: json['id']! as String,
    type: json['type']! as String,
    title: json['title']! as String,
    body: json['body']! as String,
    receivedAt: now.subtract(
      Duration(hours: (json['hoursAgo']! as num).toInt()),
    ),
    read: json['read'] == true,
    referenceId: json['referenceId'] as String?,
  );

  factory NotificationDto.fromEntity(AppNotification n) => NotificationDto(
    id: n.id,
    type: n.type.key,
    title: n.title,
    body: n.body,
    receivedAt: n.receivedAt,
    read: n.isRead,
    referenceId: n.referenceId,
  );

  final String id;
  final String type;
  final String title;
  final String body;
  final DateTime receivedAt;
  final bool read;
  final String? referenceId;

  NotificationDto asRead() => NotificationDto(
    id: id,
    type: type,
    title: title,
    body: body,
    receivedAt: receivedAt,
    read: true,
    referenceId: referenceId,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    'title': title,
    'body': body,
    'receivedAt': receivedAt.toIso8601String(),
    'read': read,
    'referenceId': referenceId,
  };

  AppNotification toEntity() => AppNotification(
    id: id,
    type: NotificationType.fromKey(type),
    title: title,
    body: body,
    receivedAt: receivedAt,
    isRead: read,
    referenceId: referenceId,
  );
}
