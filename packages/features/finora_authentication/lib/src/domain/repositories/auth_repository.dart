import 'package:finora_authentication/src/domain/entities/auth_user.dart';
import 'package:finora_authentication/src/domain/entities/credentials.dart';
import 'package:finora_core/finora_core.dart';

/// Signing in, up and out. Successful sign-in and registration start a
/// session; sign-out ends it. Session state itself is observed through the
/// security package's session manager, not through this repository.
abstract interface class AuthRepository {
  Future<Result<AuthUser>> signIn(Credentials credentials);

  Future<Result<AuthUser>> register(RegistrationDetails details);

  Future<Result<void>> signOut();

  /// Restores a stored session and loads its user. Success with null means
  /// nobody is signed in.
  Future<Result<AuthUser?>> restore();
}
