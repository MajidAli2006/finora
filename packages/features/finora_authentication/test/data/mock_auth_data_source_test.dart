import 'package:finora_authentication/src/data/sources/mock_auth_data_source.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  MockAuthDataSource build() => MockAuthDataSource(
    fixtures: const MapFixtureReader({
      MockAuthDataSource.fixtureName: usersFixture,
    }),
    simulator: LatencySimulator(SimulationConfig.instant),
    ids: SequentialIdGenerator(),
  );

  Matcher status(int code) => throwsA(
    isA<HttpStatusException>().having((e) => e.statusCode, 'status', code),
  );

  test(
    'signs in the fixture account, ignoring email case and spaces',
    () async {
      final session = await build().signIn(
        email: '  Demo@Finora.app ',
        password: 'Finora123',
      );
      expect(session.user.id, 'usr-demo');
      expect(session.accessToken, startsWith('demo-access-'));
      expect(session.expiresInSeconds, 3600);
    },
  );

  test('rejects a wrong password or unknown email with 401', () async {
    final source = build();
    await expectLater(
      source.signIn(email: 'demo@finora.app', password: 'wrong'),
      status(401),
    );
    await expectLater(
      source.signIn(email: 'nobody@finora.app', password: 'Finora123'),
      status(401),
    );
  });

  test(
    'registers a new account that can then sign in, but not twice',
    () async {
      final source = build();
      final created = await source.register(
        displayName: 'Sam Lee',
        email: 'sam@example.com',
        password: 'Secret123',
      );
      expect(created.user.id, 'usr-id-1');

      final again = await source.signIn(
        email: 'sam@example.com',
        password: 'Secret123',
      );
      expect(again.user.displayName, 'Sam Lee');

      await expectLater(
        source.register(
          displayName: 'Other',
          email: 'SAM@example.com',
          password: 'Secret123',
        ),
        status(409),
      );
    },
  );

  test('currentUser resolves known ids and 401s otherwise', () async {
    final source = build();
    expect((await source.currentUser('usr-demo')).email, 'demo@finora.app');
    await expectLater(source.currentUser('usr-gone'), status(401));
  });
}
