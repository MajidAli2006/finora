import 'package:equatable/equatable.dart';
import 'package:finora_notifications/src/domain/entities/notification_type.dart';

/// One inbox item. [referenceId] points at the account, goal or transaction
/// the notice concerns; the app resolves it to a destination.
final class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.receivedAt,
    required this.isRead,
    this.referenceId,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime receivedAt;
  final bool isRead;
  final String? referenceId;

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    receivedAt: receivedAt,
    isRead: isRead ?? this.isRead,
    referenceId: referenceId,
  );

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    body,
    receivedAt,
    isRead,
    referenceId,
  ];
}
