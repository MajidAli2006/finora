import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';

final class SignInErrors extends Equatable {
  const SignInErrors({this.email, this.password});

  final ValidationError? email;
  final ValidationError? password;

  bool get isValid => email == null && password == null;

  @override
  List<Object?> get props => [email, password];
}

final class RegistrationErrors extends Equatable {
  const RegistrationErrors({
    this.displayName,
    this.email,
    this.password,
    this.confirmPassword,
  });

  final ValidationError? displayName;
  final ValidationError? email;
  final ValidationError? password;
  final ValidationError? confirmPassword;

  bool get isValid =>
      displayName == null &&
      email == null &&
      password == null &&
      confirmPassword == null;

  @override
  List<Object?> get props => [displayName, email, password, confirmPassword];
}

/// Form rules shared by the cubits and their tests. Sign-in only checks the
/// password is present: the rules for a new password do not apply to an
/// existing one.
abstract final class AuthValidators {
  static const maxNameLength = 60;

  static SignInErrors signIn({
    required String email,
    required String password,
  }) => SignInErrors(
    email: InputValidators.email(email),
    password: InputValidators.required(password),
  );

  static RegistrationErrors registration({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) => RegistrationErrors(
    displayName: InputValidators.required(
      displayName,
      maxLength: maxNameLength,
    ),
    email: InputValidators.email(email),
    password: InputValidators.password(password),
    confirmPassword: InputValidators.confirmPassword(password, confirmPassword),
  );
}
