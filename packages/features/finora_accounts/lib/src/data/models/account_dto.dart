import 'package:finora_accounts/src/domain/entities/account.dart';
import 'package:finora_accounts/src/domain/entities/account_type.dart';
import 'package:finora_core/finora_core.dart';

/// Wire/cache representation of an account. The fixture form carries a
/// relative `lastUpdatedHoursAgo` so demo data always looks fresh.
final class AccountDto {
  const AccountDto({
    required this.id,
    required this.name,
    required this.type,
    required this.institution,
    required this.maskedNumber,
    required this.currency,
    required this.openingBalanceMinor,
    required this.balanceMinor,
    required this.colorIndex,
    required this.lastUpdated,
  });

  factory AccountDto.fromJson(Map<String, Object?> json) => AccountDto(
    id: json['id']! as String,
    name: json['name']! as String,
    type: json['type']! as String,
    institution: json['institution']! as String,
    maskedNumber: json['maskedNumber']! as String,
    currency: json['currency']! as String,
    openingBalanceMinor: (json['openingBalanceMinor']! as num).toInt(),
    balanceMinor: (json['balanceMinor']! as num).toInt(),
    colorIndex: (json['colorIndex']! as num).toInt(),
    lastUpdated: DateTime.parse(json['lastUpdated']! as String),
  );

  factory AccountDto.fromFixture(
    Map<String, Object?> json, {
    required DateTime now,
  }) {
    final hoursAgo = (json['lastUpdatedHoursAgo']! as num).toInt();
    return AccountDto(
      id: json['id']! as String,
      name: json['name']! as String,
      type: json['type']! as String,
      institution: json['institution']! as String,
      maskedNumber: json['maskedNumber']! as String,
      currency: json['currency']! as String,
      openingBalanceMinor: (json['openingBalanceMinor']! as num).toInt(),
      balanceMinor: (json['balanceMinor']! as num).toInt(),
      colorIndex: (json['colorIndex']! as num).toInt(),
      lastUpdated: now.subtract(Duration(hours: hoursAgo)),
    );
  }

  factory AccountDto.fromEntity(Account account) => AccountDto(
    id: account.id,
    name: account.name,
    type: account.type.key,
    institution: account.institution,
    maskedNumber: account.maskedNumber,
    currency: account.currency.code,
    openingBalanceMinor: account.openingBalance.minorUnits,
    balanceMinor: account.balance.minorUnits,
    colorIndex: account.colorIndex,
    lastUpdated: account.lastUpdated,
  );

  final String id;
  final String name;
  final String type;
  final String institution;
  final String maskedNumber;
  final String currency;
  final int openingBalanceMinor;
  final int balanceMinor;
  final int colorIndex;
  final DateTime lastUpdated;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'institution': institution,
    'maskedNumber': maskedNumber,
    'currency': currency,
    'openingBalanceMinor': openingBalanceMinor,
    'balanceMinor': balanceMinor,
    'colorIndex': colorIndex,
    'lastUpdated': lastUpdated.toIso8601String(),
  };

  Account toEntity() {
    final resolvedCurrency = Currency.parse(currency);
    return Account(
      id: id,
      name: name,
      type: AccountType.fromKey(type),
      institution: institution,
      maskedNumber: maskedNumber,
      balance: Money(minorUnits: balanceMinor, currency: resolvedCurrency),
      openingBalance: Money(
        minorUnits: openingBalanceMinor,
        currency: resolvedCurrency,
      ),
      colorIndex: colorIndex,
      lastUpdated: lastUpdated,
    );
  }
}
