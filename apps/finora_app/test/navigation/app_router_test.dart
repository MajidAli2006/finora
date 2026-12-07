import 'package:finora_app/src/app/finora_app.dart';
import 'package:finora_app/src/config/environments.dart';
import 'package:finora_app/src/di/composition_root.dart';
import 'package:finora_app/src/navigation/app_router.dart';
import 'package:finora_app/src/navigation/app_routes.dart';
import 'package:finora_app/src/session/session_controller.dart';
import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_dashboard/finora_dashboard.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  late GetIt getIt;

  setUp(() async {
    getIt = GetIt.asNewInstance();
    await CompositionRoot.configure(
      Environments.demo,
      container: getIt,
      keyValueStore: InMemoryKeyValueStore(),
      secureStore: InMemorySecureStore(),
      biometrics: const UnsupportedBiometricAuthenticator(),
    );
  });

  tearDown(() => getIt.reset());

  Future<AppRouter> pump(WidgetTester tester, {String? location}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = AppRouter(getIt: getIt, initialLocation: location);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router.router,
        theme: FinoraTheme.light(),
        localizationsDelegates: FinoraApp.localizationsDelegates,
        supportedLocales: FinoraApp.supportedLocales,
      ),
    );
    return router;
  }

  // The welcome screen's ambient backdrop animates for as long as it is on
  // screen, so pumpAndSettle would never return; pump real time instead.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  // Fixture assets load through real I/O, which the fake async zone of a
  // widget test never drives; runAsync lets those futures complete.
  Future<void> signInDemo(WidgetTester tester) => tester.runAsync(() async {
    await getIt<AuthRepository>().signIn(Environments.demoCredentials);
    await getIt<SessionController>().restore();
  });

  String location(AppRouter router) =>
      router.router.routerDelegate.currentConfiguration.uri.path;

  testWidgets('holds on the splash until the session is restored, then '
      'lands signed-out users on welcome', (tester) async {
    final router = await pump(tester, location: AppRoutes.goals);
    await tester.pump();
    expect(location(router), AppRoutes.splash);

    await getIt<SessionController>().restore();
    await settle(tester);
    expect(location(router), AppRoutes.welcome);
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('a signed-in user is sent from public routes to home', (
    tester,
  ) async {
    await signInDemo(tester);
    final router = await pump(tester, location: AppRoutes.signIn);
    await settle(tester);
    expect(location(router), AppRoutes.home);
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('deep links survive the sign-in redirect', (tester) async {
    await signInDemo(tester);
    final router = await pump(tester, location: '/goals/goal-japan');
    await settle(tester);
    expect(location(router), '/goals/goal-japan');
  });

  testWidgets('signing out returns to welcome', (tester) async {
    await signInDemo(tester);
    final router = await pump(tester);
    await settle(tester);
    expect(location(router), AppRoutes.home);

    // Sign-out goes through the mock source's simulated latency, which is
    // real time rather than the test's fake clock.
    await tester.runAsync(() => getIt<SessionController>().signOut());
    await settle(tester);
    expect(location(router), AppRoutes.welcome);
  });

  testWidgets('unknown paths show the not-found page', (tester) async {
    await signInDemo(tester);
    await pump(tester, location: '/nowhere');
    await settle(tester);
    expect(find.text('Page not found'), findsOneWidget);
  });
}
