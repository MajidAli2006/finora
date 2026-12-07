import 'package:finora_accounts/src/data/models/account_dto.dart';
import 'package:finora_accounts/src/data/sources/account_data_source.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';

/// Serves the bundled fixture with simulated latency and failures.
final class MockAccountDataSource implements AccountDataSource {
  MockAccountDataSource({
    required this._fixtures,
    required this._simulator,
    required this._clock,
  });

  static const fixtureName = 'accounts.json';

  final FixtureReader _fixtures;
  final LatencySimulator _simulator;
  final Clock _clock;
  List<AccountDto>? _all;

  Future<List<AccountDto>> _load() async {
    final cached = _all;
    if (cached != null) return cached;
    final now = _clock.now();
    final raw = await _fixtures.read(fixtureName);
    if (raw is! List<Object?>) {
      throw const FormatException('accounts fixture must be a list');
    }
    return _all = raw
        .cast<Map<String, Object?>>()
        .map((row) => AccountDto.fromFixture(row, now: now))
        .toList(growable: false);
  }

  @override
  Future<List<AccountDto>> fetchAll({CancellationToken? cancelToken}) =>
      _simulator.run(_load);

  @override
  Future<AccountDto> fetchById(String id, {CancellationToken? cancelToken}) =>
      _simulator.run(() async {
        final all = await _load();
        return all.firstWhere(
          (dto) => dto.id == id,
          orElse: () =>
              throw HttpStatusException(statusCode: 404, path: '/accounts/$id'),
        );
      });
}
