import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements AuthRepository {}

class _FakeNavigation implements AuthNavigation {
  int signIns = 0;
  int registers = 0;

  @override
  void openSignIn() => signIns++;

  @override
  void openRegister() => registers++;
}

void main() {
  late _MockRepository repository;
  late _FakeNavigation navigation;

  setUpAll(() {
    registerFallbackValue(demoCredentials);
    registerFallbackValue(
      const RegistrationDetails(displayName: '', email: '', password: ''),
    );
  });

  setUp(() {
    repository = _MockRepository();
    navigation = _FakeNavigation();
  });

  SignInCubit createSignIn(BuildContext _) => SignInCubit(
    repository: repository,
    analytics: const NoOpAnalyticsTracker(),
  );

  testWidgets('welcome offers sign in, register and the demo', (tester) async {
    when(
      () => repository.signIn(demoCredentials),
    ).thenAnswer((_) async => const Result.success(demoUser));
    await tester.pumpApp(
      WelcomePage(
        createSignInCubit: createSignIn,
        navigation: navigation,
        demoCredentials: demoCredentials,
      ),
      localizationsDelegates:
          AuthenticationLocalizations.localizationsDelegates,
      reduceMotion: true,
    );
    await tester.pumpAndSettle();
    expect(find.text('Finora'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.tap(find.text('Create account'));
    expect(navigation.signIns, 1);
    expect(navigation.registers, 1);

    await tester.tap(find.text('Explore the demo'));
    await tester.pumpAndSettle();
    verify(() => repository.signIn(demoCredentials)).called(1);
  });

  testWidgets('sign-in validates, shows the server failure, then succeeds', (
    tester,
  ) async {
    when(() => repository.signIn(any())).thenAnswer(
      (_) async => const Result.failure(UnauthorizedFailure()),
    );
    await tester.pumpApp(
      SignInPage(createCubit: createSignIn, navigation: navigation),
      localizationsDelegates:
          AuthenticationLocalizations.localizationsDelegates,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FinoraButton, 'Sign in'));
    await tester.pumpAndSettle();
    // Both fields are empty, so both report the "required" rule.
    expect(find.text('This field is required'), findsNWidgets(2));
    verifyNever(() => repository.signIn(any()));

    await tester.enterText(
      find.byKey(const ValueKey('email')),
      'demo@finora.app',
    );
    await tester.enterText(find.byKey(const ValueKey('password')), 'wrong');
    await tester.tap(find.widgetWithText(FinoraButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.text("That email and password don't match our records."),
      findsOneWidget,
    );

    when(
      () => repository.signIn(any()),
    ).thenAnswer((_) async => const Result.success(demoUser));
    await tester.enterText(find.byKey(const ValueKey('password')), 'Finora123');
    await tester.pumpAndSettle();
    expect(find.byType(FailureBanner), findsOneWidget);
    expect(
      find.text("That email and password don't match our records."),
      findsNothing,
    );

    await tester.tap(find.text('Create account'));
    expect(navigation.registers, 1);
  });

  testWidgets('register submits a complete form', (tester) async {
    when(
      () => repository.register(any()),
    ).thenAnswer((_) async => const Result.success(demoUser));
    await tester.pumpApp(
      RegisterPage(
        createCubit: (_) => RegisterCubit(
          repository: repository,
          analytics: const NoOpAnalyticsTracker(),
        ),
        navigation: navigation,
      ),
      localizationsDelegates:
          AuthenticationLocalizations.localizationsDelegates,
      height: 1200,
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('name')), 'Sam Lee');
    await tester.enterText(
      find.byKey(const ValueKey('email')),
      'sam@example.com',
    );
    await tester.enterText(find.byKey(const ValueKey('password')), 'Secret123');
    await tester.enterText(find.byKey(const ValueKey('confirm')), 'Secret123');
    await tester.tap(find.widgetWithText(FinoraButton, 'Create account'));
    await tester.pumpAndSettle();

    final details =
        verify(() => repository.register(captureAny())).captured.single
            as RegistrationDetails;
    expect(details.email, 'sam@example.com');
    expect(details.displayName, 'Sam Lee');
  });

  // The reveal toggles are focusable, so without an explicit hand-off the
  // keyboard's "next" would land on the password field's eye button and
  // dismiss the keyboard instead of moving to the confirm field.
  testWidgets('register hands focus to the next field on "next"', (
    tester,
  ) async {
    await tester.pumpApp(
      RegisterPage(
        createCubit: (_) => RegisterCubit(
          repository: repository,
          analytics: const NoOpAnalyticsTracker(),
        ),
        navigation: navigation,
      ),
      localizationsDelegates:
          AuthenticationLocalizations.localizationsDelegates,
      height: 1200,
    );
    await tester.pumpAndSettle();

    bool hasFocus(String key) => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(EditableText),
          ),
        )
        .focusNode
        .hasFocus;

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('name')),
        matching: find.byType(TextField),
      ),
    );
    await tester.pump();
    expect(hasFocus('name'), isTrue);

    for (final next in ['email', 'password', 'confirm']) {
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(hasFocus(next), isTrue, reason: '"next" should focus $next');
    }
  });
  // 300% is the largest iOS accessibility size; the page must still lay
  // out with no clipped or overflowing text.
  testWidgets('welcome and sign-in lay out at 300% text', (tester) async {
    await tester.pumpApp(
      WelcomePage(
        createSignInCubit: createSignIn,
        navigation: navigation,
        demoCredentials: demoCredentials,
      ),
      localizationsDelegates:
          AuthenticationLocalizations.localizationsDelegates,
      reduceMotion: true,
      textScale: 3,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Explore the demo'), findsOneWidget);

    await tester.pumpApp(
      SignInPage(createCubit: createSignIn, navigation: navigation),
      localizationsDelegates:
          AuthenticationLocalizations.localizationsDelegates,
      textScale: 3,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('submit')), findsOneWidget);
  });
}
