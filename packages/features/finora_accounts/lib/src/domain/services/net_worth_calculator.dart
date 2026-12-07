import 'package:equatable/equatable.dart';
import 'package:finora_accounts/src/domain/entities/account.dart';
import 'package:finora_core/finora_core.dart';

/// Totals across every account in one currency.
final class NetWorthSummary extends Equatable {
  const NetWorthSummary({
    required this.total,
    required this.assets,
    required this.liabilities,
  });

  NetWorthSummary.empty(Currency currency)
    : this(
        total: Money.zero(currency),
        assets: Money.zero(currency),
        liabilities: Money.zero(currency),
      );

  /// Assets minus liabilities.
  final Money total;

  /// Sum of every positive balance.
  final Money assets;

  /// Sum of every negative balance, expressed as a positive magnitude.
  final Money liabilities;

  Currency get currency => total.currency;

  @override
  List<Object?> get props => [total, assets, liabilities];
}

/// Pure arithmetic over account balances.
abstract final class NetWorthCalculator {
  /// Sums the accounts held in [currency]. Accounts in another currency are
  /// excluded rather than converted: Finora has no exchange-rate source and
  /// a silently converted figure would be a guess presented as a fact.
  ///
  /// A positive balance counts as an asset and a negative one as a
  /// liability, whatever the account type, so an overdrawn current account
  /// is reported as money owed.
  static NetWorthSummary summarise(
    Iterable<Account> accounts, {
    required Currency currency,
  }) {
    var assets = Money.zero(currency);
    var liabilities = Money.zero(currency);
    for (final account in accounts) {
      if (account.currency != currency) continue;
      if (account.balance.isNegative) {
        liabilities += account.balance.abs;
      } else {
        assets += account.balance;
      }
    }
    return NetWorthSummary(
      total: assets - liabilities,
      assets: assets,
      liabilities: liabilities,
    );
  }
}
