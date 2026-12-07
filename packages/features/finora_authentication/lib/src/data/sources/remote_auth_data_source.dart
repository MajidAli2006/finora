import 'package:finora_authentication/src/data/models/auth_dtos.dart';
import 'package:finora_authentication/src/data/sources/auth_data_source.dart';
import 'package:finora_networking/finora_networking.dart';

final class RemoteAuthDataSource implements AuthDataSource {
  const RemoteAuthDataSource(this._client);

  final ApiClient _client;

  @override
  Future<AuthSessionDto> signIn({
    required String email,
    required String password,
  }) async => AuthSessionDto.fromJson(
    await _client.post(
      '/auth/sign-in',
      body: {'email': email, 'password': password},
    ),
  );

  @override
  Future<AuthSessionDto> register({
    required String displayName,
    required String email,
    required String password,
  }) async => AuthSessionDto.fromJson(
    await _client.post(
      '/auth/register',
      body: {'displayName': displayName, 'email': email, 'password': password},
    ),
  );

  @override
  Future<AuthUserDto> currentUser(String userId) async =>
      AuthUserDto.fromJson(await _client.getObject('/auth/me'));

  @override
  Future<void> signOut() => _client.post('/auth/sign-out');
}
