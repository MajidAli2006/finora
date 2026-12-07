import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_savings_goals/src/data/models/savings_goal_dto.dart';
import 'package:finora_savings_goals/src/data/sources/savings_goal_data_source.dart';
import 'package:finora_savings_goals/src/domain/entities/new_savings_goal.dart';

/// REST-backed source for the development and production flavours.
final class RemoteSavingsGoalDataSource implements SavingsGoalDataSource {
  const RemoteSavingsGoalDataSource(this._client);

  final ApiClient _client;

  @override
  Future<List<SavingsGoalDto>> fetchAll({
    CancellationToken? cancelToken,
  }) async {
    final rows = await _client.getList('/goals', cancelToken: cancelToken);
    return rows.map(SavingsGoalDto.fromJson).toList(growable: false);
  }

  @override
  Future<SavingsGoalDto> create(NewSavingsGoal goal) async =>
      SavingsGoalDto.fromJson(
        await _client.post(
          '/goals',
          body: {
            'name': goal.name,
            'icon': goal.icon.key,
            'targetMinor': goal.target.minorUnits,
            'currency': goal.target.currency.code,
            'colorIndex': goal.colorIndex,
            'deadline': goal.deadline?.toIso8601String(),
          },
        ),
      );

  @override
  Future<SavingsGoalDto> contribute(String goalId, int amountMinor) async =>
      SavingsGoalDto.fromJson(
        await _client.post(
          '/goals/$goalId/contributions',
          body: {'amountMinor': amountMinor},
        ),
      );

  @override
  Future<void> delete(String goalId) => _client.delete('/goals/$goalId');
}
