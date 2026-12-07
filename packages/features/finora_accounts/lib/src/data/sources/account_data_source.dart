import 'package:finora_accounts/src/data/models/account_dto.dart';
import 'package:finora_core/finora_core.dart';

/// Where accounts come from. Implementations throw `NetworkException` or
/// `SimulatedFailureException`; the repository maps them to failures.
abstract interface class AccountDataSource {
  Future<List<AccountDto>> fetchAll({CancellationToken? cancelToken});

  Future<AccountDto> fetchById(String id, {CancellationToken? cancelToken});
}
