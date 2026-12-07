# Firebase (optional)

Finora runs without Firebase. Today it is used for App Distribution of
tester builds; `firebase_core` is initialised so that a Remote Config
source for feature flags can be added behind the existing
`FeatureFlagSource` seam. Authentication does not go through Firebase: the
remote source in `finora_authentication` talks to Finora's own API.
Nothing Firebase-specific is committed.

## Local setup

1. Create a Firebase project with two Android apps (`com.finora.app` for
   development and production, or two projects if you prefer strict
   separation) and one iOS app.
2. Run `flutterfire configure` inside `apps/finora_app`. It writes
   `lib/firebase_options.dart`, `android/app/google-services.json` and
   `ios/Runner/GoogleService-Info.plist`; all three are git-ignored.
3. Pass the generated options to `bootstrap` in `main_production.dart`
   (and `main_development.dart` if desired):

   ```dart
   void main() => bootstrap(
     Environments.production,
     firebaseOptions: DefaultFirebaseOptions.currentPlatform,
   );
   ```

4. Build with `--dart-define=FINORA_FIREBASE=true`. Without the define, or
   without options, `bootstrap` logs a warning and continues without
   Firebase.

## What uses it

| Capability | Package | Behaviour when Firebase is off |
| --- | --- | --- |
| Remote feature flags | `finora_feature_flags`, once a Remote Config source is added | per-environment static defaults and device overrides only |
| App Distribution | `fastlane/Fastfile` | development lanes build and skip the upload; production lanes fail |

## CI

The release workflow writes the `FIREBASE_SERVICE_ACCOUNT` secret to a
temporary file and exports `FIREBASE_SERVICE_ACCOUNT_FILE`; Fastlane
authenticates with that file and passes `--dart-define=FINORA_FIREBASE=true`
only when the file exists. A development run without the secret builds and
skips the upload; a production run without it, or without the matching
`FIREBASE_APP_ID_ANDROID_PROD`, fails so a tagged release can never
silently reach nobody. See [release-process.md](release-process.md) for
the full list of secrets.
