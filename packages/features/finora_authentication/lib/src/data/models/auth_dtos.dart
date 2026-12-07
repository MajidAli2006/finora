import 'package:finora_authentication/src/domain/entities/auth_user.dart';

final class AuthUserDto {
  const AuthUserDto({
    required this.id,
    required this.email,
    required this.displayName,
  });

  factory AuthUserDto.fromJson(Map<String, Object?> json) => AuthUserDto(
    id: json['id']! as String,
    email: json['email']! as String,
    displayName: json['displayName']! as String,
  );

  final String id;
  final String email;
  final String displayName;

  Map<String, Object?> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
  };

  AuthUser toEntity() =>
      AuthUser(id: id, email: email, displayName: displayName);
}

/// What the API returns after sign-in or registration.
final class AuthSessionDto {
  const AuthSessionDto({
    required this.user,
    required this.accessToken,
    required this.expiresInSeconds,
    this.refreshToken,
  });

  factory AuthSessionDto.fromJson(Map<String, Object?> json) => AuthSessionDto(
    user: AuthUserDto.fromJson(json['user']! as Map<String, Object?>),
    accessToken: json['accessToken']! as String,
    refreshToken: json['refreshToken'] as String?,
    expiresInSeconds: (json['expiresIn']! as num).toInt(),
  );

  final AuthUserDto user;
  final String accessToken;
  final String? refreshToken;
  final int expiresInSeconds;
}
