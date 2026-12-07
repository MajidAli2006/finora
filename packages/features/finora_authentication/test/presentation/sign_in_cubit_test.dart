import 'package:bloc_test/bloc_test.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements AuthRepository {}

void main() {
  late _MockRepository repository;
  late RecordingAnalyticsTracker analytics;

  setUpAll(() {
    registerFallbackValue(demoCredentials);
    registerFallbackValue(
      const RegistrationDetails(displayName: '', email: '', password: ''),
    );
  });

  setUp(() {
    repository = _MockRepository();
    analytics = RecordingAnalyticsTracker();
  });

  group('SignInCubit', () {
    SignInCubit build() =>
        SignInCubit(repository: repository, analytics: analytics);

    blocTest<SignInCubit, SignInState>(
      'submit with an invalid form shows errors and does not call the API',
      build: build,
      act: (cubit) async {
        cubit.emailChanged('nope');
        await cubit.submit();
      },
      expect: () => [
        const SignInState(email: 'nope'),
        const SignInState(
          email: 'nope',
          errors: SignInErrors(
            email: ValidationError.invalidEmail,
            password: ValidationError.required,
          ),
        ),
      ],
      verify: (_) => verifyNever(() => repository.signIn(any())),
    );

    blocTest<SignInCubit, SignInState>(
      'errors follow edits once shown',
      build: build,
      seed: () => const SignInState(
        email: 'nope',
        errors: SignInErrors(email: ValidationError.invalidEmail),
      ),
      act: (cubit) => cubit.emailChanged('demo@finora.app'),
      expect: () => [
        const SignInState(
          email: 'demo@finora.app',
          errors: SignInErrors(password: ValidationError.required),
        ),
      ],
    );

    blocTest<SignInCubit, SignInState>(
      'a valid submit signs in and is tracked',
      build: build,
      setUp: () => when(
        () => repository.signIn(any()),
      ).thenAnswer((_) async => const Result.success(demoUser)),
      seed: () => const SignInState(
        email: 'demo@finora.app',
        password: 'Finora123',
      ),
      act: (cubit) => cubit.submit(),
      expect: () => [
        const SignInState(
          email: 'demo@finora.app',
          password: 'Finora123',
          errors: SignInErrors(),
        ),
        const SignInState(
          email: 'demo@finora.app',
          password: 'Finora123',
          errors: SignInErrors(),
          isSubmitting: true,
        ),
        const SignInState(
          email: 'demo@finora.app',
          password: 'Finora123',
          errors: SignInErrors(),
          isSignedIn: true,
        ),
      ],
      verify: (_) {
        expect(analytics.events.single.name, 'sign_in_succeeded');
        expect(analytics.events.single.parameters, {'method': 'password'});
      },
    );

    blocTest<SignInCubit, SignInState>(
      'a rejected sign-in surfaces the failure and clears it on edit',
      build: build,
      setUp: () => when(() => repository.signIn(any())).thenAnswer(
        (_) async => const Result.failure(UnauthorizedFailure()),
      ),
      act: (cubit) async {
        await cubit.signInWithDemo(demoCredentials);
        cubit.passwordChanged('x');
      },
      expect: () => [
        const SignInState(isSubmitting: true),
        const SignInState(failure: UnauthorizedFailure()),
        const SignInState(password: 'x'),
      ],
      verify: (_) => expect(analytics.events.single.name, 'sign_in_failed'),
    );
  });

  group('RegisterCubit', () {
    RegisterCubit build() =>
        RegisterCubit(repository: repository, analytics: analytics);

    blocTest<RegisterCubit, RegisterState>(
      'validates every field before calling the API',
      build: build,
      act: (cubit) => cubit.submit(),
      expect: () => [
        isA<RegisterState>().having(
          (s) => s.errors?.isValid,
          'valid',
          isFalse,
        ),
      ],
      verify: (_) => verifyNever(() => repository.register(any())),
    );

    blocTest<RegisterCubit, RegisterState>(
      'registers and maps a duplicate email to a failure',
      build: build,
      setUp: () => when(() => repository.register(any())).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 409, message: 'conflict'),
        ),
      ),
      seed: () => const RegisterState(
        displayName: 'Sam',
        email: 'sam@example.com',
        password: 'Secret123',
        confirmPassword: 'Secret123',
      ),
      act: (cubit) => cubit.submit(),
      skip: 2,
      expect: () => [
        isA<RegisterState>()
            .having((s) => s.isSubmitting, 'submitting', false)
            .having((s) => s.failure, 'failure', isA<ServerFailure>()),
      ],
    );
  });
}
