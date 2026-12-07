import 'package:finora_authentication/src/data/models/auth_dtos.dart';
import 'package:finora_authentication/src/data/sources/auth_data_source.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';

/// Demo-mode identity provider backed by the bundled users fixture.
///
/// Accounts created through [register] live in memory for the current
/// process only: a demo build has no business persisting passwords on the
/// device, even sample ones. The fixture account always works.
final class MockAuthDataSource implements AuthDataSource {
  MockAuthDataSource({
    required this._fixtures,
    required this._simulator,
    required this._ids,
  });

  static const fixtureName = 'users.json';
  static const sessionLifetime = Duration(hours: 1);

  final FixtureReader _fixtures;
  final LatencySimulator _simulator;
  final IdGenerator _ids;
  List<_DemoUser>? _users;

  Future<List<_DemoUser>> _load() async {
    final cached = _users;
    if (cached != null) return cached;
    final raw = await _fixtures.read(fixtureName);
    if (raw is! List<Object?>) {
      throw const FormatException('users fixture must be a list');
    }
    return _users = raw
        .cast<Map<String, Object?>>()
        .map(
          (row) => _DemoUser(
            dto: AuthUserDto.fromJson(row),
            password: row['password']! as String,
          ),
        )
        .toList();
  }

  @override
  Future<AuthSessionDto> signIn({
    required String email,
    required String password,
  }) => _simulator.run(() async {
    final users = await _load();
    final match = users
        .where((u) => _sameEmail(u.dto.email, email) && u.password == password)
        .firstOrNull;
    if (match == null) {
      throw const HttpStatusException(statusCode: 401, path: '/auth/sign-in');
    }
    return _issue(match.dto);
  });

  @override
  Future<AuthSessionDto> register({
    required String displayName,
    required String email,
    required String password,
  }) => _simulator.run(() async {
    final users = await _load();
    if (users.any((u) => _sameEmail(u.dto.email, email))) {
      throw const HttpStatusException(statusCode: 409, path: '/auth/register');
    }
    final user = AuthUserDto(
      id: 'usr-${_ids.next()}',
      email: email.trim(),
      displayName: displayName.trim(),
    );
    users.add(_DemoUser(dto: user, password: password));
    return _issue(user);
  });

  @override
  Future<AuthUserDto> currentUser(String userId) => _simulator.run(() async {
    final users = await _load();
    final match = users.where((u) => u.dto.id == userId).firstOrNull;
    if (match == null) {
      throw const HttpStatusException(statusCode: 401, path: '/auth/me');
    }
    return match.dto;
  });

  @override
  Future<void> signOut() => _simulator.run(() async {});

  AuthSessionDto _issue(AuthUserDto user) => AuthSessionDto(
    user: user,
    accessToken: 'demo-access-${_ids.next()}',
    refreshToken: 'demo-refresh-${_ids.next()}',
    expiresInSeconds: sessionLifetime.inSeconds,
  );

  static bool _sameEmail(String a, String b) =>
      a.trim().toLowerCase() == b.trim().toLowerCase();
}

final class _DemoUser {
  const _DemoUser({required this.dto, required this.password});

  final AuthUserDto dto;
  final String password;
}
