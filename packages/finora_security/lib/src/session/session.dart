import 'package:equatable/equatable.dart';

/// An authenticated session. Tokens are opaque strings owned by whichever
/// auth backend produced them; the app only needs to store, send and expire
/// them.
final class Session extends Equatable {
  const Session({
    required this.userId,
    required this.accessToken,
    required this.issuedAt,
    required this.expiresAt,
    this.refreshToken,
  });

  factory Session.fromJson(Map<String, Object?> json) => Session(
    userId: json['userId']! as String,
    accessToken: json['accessToken']! as String,
    refreshToken: json['refreshToken'] as String?,
    issuedAt: DateTime.parse(json['issuedAt']! as String),
    expiresAt: DateTime.parse(json['expiresAt']! as String),
  );

  final String userId;
  final String accessToken;
  final String? refreshToken;
  final DateTime issuedAt;
  final DateTime expiresAt;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  Session copyWith({
    String? accessToken,
    String? refreshToken,
    DateTime? issuedAt,
    DateTime? expiresAt,
  }) => Session(
    userId: userId,
    accessToken: accessToken ?? this.accessToken,
    refreshToken: refreshToken ?? this.refreshToken,
    issuedAt: issuedAt ?? this.issuedAt,
    expiresAt: expiresAt ?? this.expiresAt,
  );

  Map<String, Object?> toJson() => {
    'userId': userId,
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'issuedAt': issuedAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
  };

  /// Tokens are deliberately excluded so a session never prints into a log.
  @override
  List<Object?> get props => [userId, issuedAt, expiresAt];

  @override
  String toString() => 'Session(userId: $userId, expiresAt: $expiresAt)';
}
