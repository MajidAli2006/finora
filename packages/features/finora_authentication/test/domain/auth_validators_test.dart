import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators.signIn', () {
    test('only requires a well-formed email and any password', () {
      expect(
        AuthValidators.signIn(email: 'a@b.co', password: 'x').isValid,
        isTrue,
      );
      final errors = AuthValidators.signIn(email: 'nope', password: '');
      expect(errors.email, ValidationError.invalidEmail);
      expect(errors.password, ValidationError.required);
    });
  });

  group('AuthValidators.registration', () {
    test('applies the new-password rules and the confirmation', () {
      final errors = AuthValidators.registration(
        displayName: '',
        email: 'a@b.co',
        password: 'short',
        confirmPassword: 'different',
      );
      expect(errors.displayName, ValidationError.required);
      expect(errors.email, isNull);
      expect(errors.password, ValidationError.passwordTooShort);
      expect(errors.confirmPassword, ValidationError.passwordsDoNotMatch);
      expect(errors.isValid, isFalse);
    });

    test('accepts a complete form', () {
      expect(
        AuthValidators.registration(
          displayName: 'Alex',
          email: 'alex@example.com',
          password: 'Finora123',
          confirmPassword: 'Finora123',
        ).isValid,
        isTrue,
      );
    });
  });

  test(
    'credentials never expose the password through toString or equality',
    () {
      const a = Credentials(email: 'a@b.co', password: 'one');
      const b = Credentials(email: 'a@b.co', password: 'two');
      expect(a, b);
      expect(a.toString(), isNot(contains('one')));
    },
  );

  test('initials take the first letter of up to two name parts', () {
    const user = AuthUser(id: 'u', email: 'e', displayName: 'alex  morgan x');
    expect(user.initials, 'AM');
  });
}
