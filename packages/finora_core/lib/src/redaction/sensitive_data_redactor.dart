/// Masks values that must never reach logs or analytics: credentials, tokens,
/// account identifiers and card numbers. Used by the network logger and by
/// the UI when showing partially hidden account numbers.
final class SensitiveDataRedactor {
  const SensitiveDataRedactor({
    this.sensitiveKeys = defaultSensitiveKeys,
    this.mask = '[REDACTED]',
  });

  /// Lower-cased substrings; any key containing one of them is redacted.
  static const Set<String> defaultSensitiveKeys = {
    'password',
    'secret',
    'token',
    'authorization',
    'cookie',
    'set-cookie',
    'apikey',
    'api_key',
    'accountnumber',
    'account_number',
    'iban',
    'sortcode',
    'sort_code',
    'cardnumber',
    'card_number',
    'cvv',
    'pin',
    'ssn',
  };

  final Set<String> sensitiveKeys;
  final String mask;

  bool isSensitiveKey(String key) {
    final lower = key.toLowerCase();
    return sensitiveKeys.any(lower.contains);
  }

  /// Returns a deep copy of [value] with sensitive map entries masked. Lists
  /// and nested maps are walked; everything else is returned unchanged.
  Object? redact(Object? value) {
    if (value is Map) {
      return <String, Object?>{
        for (final entry in value.entries)
          entry.key.toString(): isSensitiveKey(entry.key.toString())
              ? mask
              : redact(entry.value),
      };
    }
    if (value is List) return value.map(redact).toList(growable: false);
    return value;
  }

  /// Masks headers by key, keeping the map shape for log readability.
  Map<String, String> redactHeaders(Map<String, Object?> headers) {
    return <String, String>{
      for (final entry in headers.entries)
        entry.key: isSensitiveKey(entry.key) ? mask : '${entry.value}',
    };
  }

  /// `•••• 1234` style masking that keeps the last [visible] characters.
  static String maskAccountNumber(String number, {int visible = 4}) {
    final digits = number.replaceAll(RegExp(r'\s'), '');
    if (digits.length <= visible) return digits;
    return '•••• ${digits.substring(digits.length - visible)}';
  }

  /// `a•••@example.com`: keeps the first character and the domain.
  static String maskEmail(String email) {
    final at = email.indexOf('@');
    if (at <= 1) return email;
    return '${email[0]}•••${email.substring(at)}';
  }
}
