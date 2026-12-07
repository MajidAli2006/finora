import 'package:finora_authentication/src/data/models/auth_dtos.dart';

/// Credential exchange. Implementations throw network exceptions; the
/// repository maps 401 to invalid credentials and 409 to email in use.
abstract interface class AuthDataSource {
  Future<AuthSessionDto> signIn({
    required String email,
    required String password,
  });

  Future<AuthSessionDto> register({
    required String displayName,
    required String email,
    required String password,
  });

  Future<AuthUserDto> currentUser(String userId);

  Future<void> signOut();
}
