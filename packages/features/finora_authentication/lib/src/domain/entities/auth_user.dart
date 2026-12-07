import 'package:equatable/equatable.dart';

/// The signed-in person. Tokens live in the session, never here.
final class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
  });

  final String id;
  final String email;
  final String displayName;

  /// Up to two initials for avatars.
  String get initials => displayName
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

  @override
  List<Object?> get props => [id, email, displayName];
}
