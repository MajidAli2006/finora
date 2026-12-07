import 'package:finora_accounts/src/domain/entities/account.dart';
import 'package:finora_core/finora_core.dart';

/// Read access to the user's linked accounts.
abstract interface class AccountRepository {
  Future<Result<List<Account>>> fetchAll({CancellationToken? cancelToken});

  Future<Result<Account>> fetchById(
    String id, {
    CancellationToken? cancelToken,
  });
}
