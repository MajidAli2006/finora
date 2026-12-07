import 'package:finora_app/src/bootstrap.dart';
import 'package:finora_app/src/config/environments.dart';

/// Development talks to a local API when `FINORA_USE_MOCKS=false` is passed
/// with `--dart-define`; otherwise it runs on fixtures with harsher latency
/// and failure simulation than the demo.
void main() => bootstrap(Environments.development);
