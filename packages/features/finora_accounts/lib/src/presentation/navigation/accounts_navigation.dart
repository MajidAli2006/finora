import 'package:finora_accounts/src/domain/entities/account.dart';
import 'package:finora_transactions/finora_transactions.dart';

/// Where the accounts pages can send the user. The app implements this with
/// its router so the feature never depends on routing.
abstract interface class AccountsNavigation {
  void openAccount(Account account);

  void openTransaction(Transaction transaction);

  /// The full, account-scoped transaction history.
  void openAccountTransactions(Account account);
}
