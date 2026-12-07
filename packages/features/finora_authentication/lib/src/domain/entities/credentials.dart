import 'package:equatable/equatable.dart';

/// Sign-in input. Deliberately not `toString`-friendly: the password is
/// excluded from equality props and from the string form.
final class Credentials extends Equatable {
  const Credentials({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email];

  @override
  bool get stringify => true;
}

/// Registration input; the same password rules apply.
final class RegistrationDetails extends Equatable {
  const RegistrationDetails({
    required this.displayName,
    required this.email,
    required this.password,
  });

  final String displayName;
  final String email;
  final String password;

  @override
  List<Object?> get props => [displayName, email];

  @override
  bool get stringify => true;
}
