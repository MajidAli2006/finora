import 'package:finora_app/src/bootstrap.dart';
import 'package:finora_app/src/config/environments.dart';

/// Production. Firebase options are generated per project with
/// `flutterfire configure` into `lib/firebase_options.dart` (ignored by
/// git) and passed here; without them the app runs with Firebase off.
void main() => bootstrap(Environments.production);
