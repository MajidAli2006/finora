import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';

final clock = FixedClock(DateTime(2026, 6, 15, 12));

const demoUser = AuthUser(
  id: 'usr-demo',
  email: 'demo@finora.app',
  displayName: 'Alex Morgan',
);

const demoCredentials = Credentials(
  email: 'demo@finora.app',
  password: 'Finora123',
);

const usersFixture = [
  {
    'id': 'usr-demo',
    'email': 'demo@finora.app',
    'displayName': 'Alex Morgan',
    'password': 'Finora123',
  },
];
