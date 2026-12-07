import 'package:equatable/equatable.dart';
import 'package:finora_accounts/src/domain/entities/account_type.dart';
import 'package:finora_core/finora_core.dart';

/// A linked financial account and its latest known balance.
final class Account extends Equatable {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.institution,
    required this.maskedNumber,
    required this.balance,
    required this.openingBalance,
    required this.colorIndex,
    required this.lastUpdated,
  });

  final String id;
  final String name;
  final AccountType type;
  final String institution;

  /// Last digits only; the full number never reaches the client.
  final String maskedNumber;
  final Money balance;

  /// Balance when the account was linked; the detail page shows the change.
  final Money openingBalance;

  /// Index into the design system's chart palette so an account keeps the
  /// same colour across every screen.
  final int colorIndex;
  final DateTime lastUpdated;

  Currency get currency => balance.currency;

  bool get isLiability => type.isLiability;

  Money get changeSinceOpening => balance - openingBalance;

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    institution,
    maskedNumber,
    balance,
    openingBalance,
    colorIndex,
    lastUpdated,
  ];
}
