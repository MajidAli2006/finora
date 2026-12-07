/// Kinds of account Finora tracks. A credit card is a liability: its
/// balance is what is owed and is stored as a negative amount.
enum AccountType {
  current('current'),
  savings('savings'),
  credit('credit'),
  investment('investment');

  const AccountType(this.key);

  /// Stable wire/fixture identifier, independent of the Dart name.
  final String key;

  bool get isLiability => this == AccountType.credit;

  static AccountType fromKey(String key) => values.firstWhere(
    (type) => type.key == key,
    orElse: () => throw FormatException('Unknown account type "$key"'),
  );
}
