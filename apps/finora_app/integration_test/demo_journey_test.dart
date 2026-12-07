// The demo journey a reviewer takes on first launch, run against the real
// composition root on a device or simulator:
//
//   cd apps/finora_app && flutter test integration_test -d <device>
//
// Storage is in-memory so the run starts signed out every time and leaves
// nothing behind on the device.
import 'package:finora_app/src/app/finora_app.dart';
import 'package:finora_app/src/config/environments.dart';
import 'package:finora_app/src/di/composition_root.dart';
import 'package:finora_app/src/session/session_controller.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<GetIt> launch(WidgetTester tester) async {
    final getIt = await CompositionRoot.configure(
      Environments.demo,
      container: GetIt.asNewInstance(),
      keyValueStore: InMemoryKeyValueStore(),
      secureStore: InMemorySecureStore(),
      biometrics: const UnsupportedBiometricAuthenticator(),
    );
    await getIt<SessionController>().restore();
    await tester.pumpWidget(FinoraApp(getIt: getIt));
    return getIt;
  }

  // Ambient animations never settle, so wait for a finder instead.
  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
      if (finder.evaluate().isNotEmpty) return;
    }
    throw TestFailure('Timed out waiting for $finder');
  }

  testWidgets('a visitor explores the demo, browses and signs out', (
    tester,
  ) async {
    final getIt = await launch(tester);
    addTearDown(getIt.reset);

    // Signed out: the welcome screen offers the demo.
    await waitFor(tester, find.text('Explore the demo'));
    await tester.tap(find.text('Explore the demo'));

    // The demo account lands on the dashboard with real fixture data.
    await waitFor(tester, find.text('NET WORTH'));
    expect(find.textContaining('Good'), findsOneWidget);

    // Accounts tab, then into an account.
    await tester.tap(find.text('Accounts').last);
    await waitFor(tester, find.text('Everyday Current'));
    await tester.tap(find.text('Everyday Current').first);
    await waitFor(tester, find.text('Balance'));
    await tester.pageBack();

    // Goals tab shows the seeded goals.
    await waitFor(tester, find.text('Goals'));
    await tester.tap(find.text('Goals').last);
    await waitFor(tester, find.text('Savings goals'));
    expect(find.text('New goal'), findsOneWidget);

    // Home, settings, sign out: back to the welcome screen.
    await tester.tap(find.text('Home').last);
    await waitFor(tester, find.text('NET WORTH'));
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await waitFor(tester, find.byKey(const ValueKey('sign-out')));
    await tester.ensureVisible(find.byKey(const ValueKey('sign-out')));
    await tester.tap(find.byKey(const ValueKey('sign-out')));
    await waitFor(tester, find.text('Sign out of Finora?'));
    await tester.tap(find.text('Sign out').last);
    await waitFor(tester, find.text('Explore the demo'));
  });
}
