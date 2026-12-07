import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  const redactor = SensitiveDataRedactor();

  test('redacts sensitive keys at any depth and leaves the rest', () {
    final input = {
      'email': 'a@b.com',
      'password': 'hunter2',
      'profile': {'accessToken': 'abc', 'name': 'Ada'},
      'cards': [
        {'cardNumber': '4111', 'brand': 'visa'},
      ],
    };
    expect(redactor.redact(input), {
      'email': 'a@b.com',
      'password': '[REDACTED]',
      'profile': {'accessToken': '[REDACTED]', 'name': 'Ada'},
      'cards': [
        {'cardNumber': '[REDACTED]', 'brand': 'visa'},
      ],
    });
  });

  test('does not mutate the input', () {
    final input = {'password': 'x'};
    redactor.redact(input);
    expect(input['password'], 'x');
  });

  test('redactHeaders masks Authorization and cookies case-insensitively', () {
    final headers = redactor.redactHeaders({
      'Authorization': 'Bearer t',
      'Content-Type': 'application/json',
      'Set-Cookie': 'sid=1',
    });
    expect(headers['Authorization'], '[REDACTED]');
    expect(headers['Set-Cookie'], '[REDACTED]');
    expect(headers['Content-Type'], 'application/json');
  });

  test('maskAccountNumber keeps the last four characters', () {
    expect(SensitiveDataRedactor.maskAccountNumber('12345678'), '•••• 5678');
    expect(SensitiveDataRedactor.maskAccountNumber('1234'), '1234');
    expect(
      SensitiveDataRedactor.maskAccountNumber('4111 1111 1111 1111'),
      '•••• 1111',
    );
  });

  test('maskEmail keeps the first character and the domain', () {
    expect(
      SensitiveDataRedactor.maskEmail('ada@finora.app'),
      'a•••@finora.app',
    );
    expect(SensitiveDataRedactor.maskEmail('a@x.io'), 'a@x.io');
  });
}
