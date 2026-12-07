import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_savings_goals/src/data/models/savings_goal_dto.dart';
import 'package:finora_savings_goals/src/data/sources/savings_goal_data_source.dart';
import 'package:finora_savings_goals/src/domain/entities/new_savings_goal.dart';
import 'package:finora_storage/finora_storage.dart';

/// Demo-mode source: seeds from the bundled fixture the first time, then
/// keeps every change in local storage so goals the user creates survive a
/// restart. Latency and failures are simulated like a remote call.
final class LocalSavingsGoalDataSource implements SavingsGoalDataSource {
  LocalSavingsGoalDataSource({
    required this._fixtures,
    required this._store,
    required this._simulator,
    required this._clock,
    required this._ids,
  });

  static const fixtureName = 'savings_goals.json';
  static const storageKey = 'goals';

  final FixtureReader _fixtures;
  final KeyValueStore _store;
  final LatencySimulator _simulator;
  final Clock _clock;
  final IdGenerator _ids;
  List<SavingsGoalDto>? _goals;

  Future<List<SavingsGoalDto>> _load() async {
    final cached = _goals;
    if (cached != null) return cached;
    final stored = await _store.read(storageKey);
    if (stored is List<Object?>) {
      return _goals = stored
          .cast<Map<String, Object?>>()
          .map(SavingsGoalDto.fromJson)
          .toList();
    }
    final now = _clock.now();
    final raw = await _fixtures.read(fixtureName);
    if (raw is! List<Object?>) {
      throw const FormatException('savings goals fixture must be a list');
    }
    final seeded = raw
        .cast<Map<String, Object?>>()
        .map((row) => SavingsGoalDto.fromFixture(row, now: now))
        .toList();
    await _persist(seeded);
    return _goals = seeded;
  }

  Future<void> _persist(List<SavingsGoalDto> goals) => _store.write(
    storageKey,
    goals.map((g) => g.toJson()).toList(growable: false),
  );

  @override
  Future<List<SavingsGoalDto>> fetchAll({CancellationToken? cancelToken}) =>
      _simulator.run(() async => List.unmodifiable(await _load()));

  @override
  Future<SavingsGoalDto> create(NewSavingsGoal goal) =>
      _simulator.run(() async {
        final goals = await _load();
        final dto = SavingsGoalDto.fromNew(
          goal,
          id: 'goal-${_ids.next()}',
          createdAt: _clock.now(),
        );
        goals.add(dto);
        await _persist(goals);
        return dto;
      });

  @override
  Future<SavingsGoalDto> contribute(String goalId, int amountMinor) =>
      _simulator.run(() async {
        final goals = await _load();
        final index = _indexOf(goals, goalId);
        final updated = goals[index].withSaved(
          goals[index].savedMinor + amountMinor,
        );
        goals[index] = updated;
        await _persist(goals);
        return updated;
      });

  @override
  Future<void> delete(String goalId) => _simulator.run(() async {
    final goals = await _load();
    goals.removeAt(_indexOf(goals, goalId));
    await _persist(goals);
  });

  int _indexOf(List<SavingsGoalDto> goals, String id) {
    final index = goals.indexWhere((g) => g.id == id);
    if (index == -1) {
      throw HttpStatusException(statusCode: 404, path: '/goals/$id');
    }
    return index;
  }
}
