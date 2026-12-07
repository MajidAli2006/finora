import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockConnectivity extends Mock implements Connectivity {}

void main() {
  late _MockConnectivity connectivity;
  late ConnectivityPlusMonitor monitor;

  setUp(() {
    connectivity = _MockConnectivity();
    monitor = ConnectivityPlusMonitor(connectivity);
  });

  test(
    'isOnline is true when any interface other than none is present',
    () async {
      when(
        connectivity.checkConnectivity,
      ).thenAnswer((_) async => [ConnectivityResult.wifi]);
      expect(await monitor.isOnline, isTrue);
      when(
        connectivity.checkConnectivity,
      ).thenAnswer((_) async => [ConnectivityResult.none]);
      expect(await monitor.isOnline, isFalse);
    },
  );

  test('onStatusChanged collapses to booleans and drops duplicates', () async {
    when(() => connectivity.onConnectivityChanged).thenAnswer(
      (_) => Stream.fromIterable([
        [ConnectivityResult.wifi],
        [ConnectivityResult.mobile],
        [ConnectivityResult.none],
        [ConnectivityResult.none],
        [ConnectivityResult.ethernet],
      ]),
    );
    expect(await monitor.onStatusChanged.toList(), [true, false, true]);
  });

  test(
    'AlwaysOnlineConnectivityMonitor reports online and never emits',
    () async {
      const always = AlwaysOnlineConnectivityMonitor();
      expect(await always.isOnline, isTrue);
      expect(await always.onStatusChanged.isEmpty, isTrue);
    },
  );
}
