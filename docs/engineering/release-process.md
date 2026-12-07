# Release process

## Flavours

| Flavour | Entrypoint | Bundle id | Who gets it |
| --- | --- | --- | --- |
| demo | `lib/main_demo.dart` | com.finora.app | anyone; web demo artefact from CI, simulator builds |
| development | `lib/main_development.dart` | com.finora.app | internal testers via Firebase App Distribution |
| production | `lib/main_production.dart` | com.finora.app | tagged GitHub release with the APK attached |

Flavours are Dart entrypoints, so every lane simply chooses a target file.
Values that differ per build arrive through `--dart-define`:

| Define | Used by | Purpose |
| --- | --- | --- |
| `FINORA_API_URL` | development, production | API base URL |
| `FINORA_USE_MOCKS` | development | `false` to hit the real API |
| `FINORA_FIREBASE` | development, production | `true` to initialise Firebase |
| `FINORA_VERSION` | all | version shown in settings; the lanes derive it from `pubspec.yaml` and append the build number when one is supplied (`1.0.0+42`) |

## Versioning

`apps/finora_app/pubspec.yaml` carries the semantic version
(`version: 1.0.0+1`). Bump it in a pull request titled `chore: bump version
to x.y.z`. The build number is supplied per build by CI (the workflow run
number) so testers can tell two builds of the same version apart.

## Automatic development distribution

`.github/workflows/release.yml` runs when the CI workflow completes
successfully on `main` (`workflow_run`), checks out the commit CI tested and
runs `bundle exec fastlane android distribute_development`. CI is the only
gate: a commit that failed analysis, the architecture check or the tests
never reaches testers, and the checks are not run a second time. If the
Firebase secrets are absent the lane builds the APK and reports that
distribution was skipped.

A manual run (Actions → Release → Run workflow → `development`) has no CI
run attached, so the workflow first requires that CI has already succeeded
for the exact commit; for a branch without a pull request, open one so CI
runs.

## Production release

1. Merge the version bump and wait for CI to pass on `main`.
2. In GitHub → Actions → Release → Run workflow, choose `main` and
   `production`.
3. The `prepare` job refuses to continue when the branch is not `main`,
   when CI has not succeeded for the commit, or when `v<version>` is
   already tagged (bump the version first). It also records the previous
   `v*` tag so release notes cover exactly the range since the last
   release (the root commit for the first one).
4. The `android` job writes the release keystore from secrets, builds the
   release APK (the lane fails if `key.properties` or `FINORA_API_URL` is
   missing, so a production APK is never debug-signed or pointed at the
   placeholder API), distributes it to the production tester group (a
   missing Firebase app id or service account fails the job rather than
   skipping) and uploads the APK as a workflow artefact.
5. The `publish` job, the only one with write access to the repository,
   tags `v<version>` at the released commit, writes release notes from
   merged pull requests (grouped by conventional-commit type) and attaches
   the APK to the GitHub release.
6. The `ios` job validates that the production entrypoint compiles for
   iOS. Signing and App Store Connect upload are added once an Apple
   Developer team is attached (see below).

One release per flavour runs at a time (`concurrency` without
cancellation), so a second dispatch waits instead of interrupting.

## Secrets

Add these in the repository settings before the first distribution:

| Secret | Value |
| --- | --- |
| `FIREBASE_SERVICE_ACCOUNT` | JSON of a service account with the *Firebase App Distribution Admin* role |
| `FIREBASE_APP_ID_ANDROID_DEV` | Android app id of the development Firebase app |
| `FIREBASE_APP_ID_ANDROID_PROD` | Android app id of the production Firebase app |
| `FINORA_API_URL` | Base URL of the API (optional for development, required for production) |
| `ANDROID_KEYSTORE_BASE64` | Release keystore (`.jks`), base64-encoded: `base64 -i finora-release.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | Password of that keystore |
| `ANDROID_KEY_ALIAS` | Alias of the signing key inside it |
| `ANDROID_KEY_PASSWORD` | Password of that key |

An unset secret reaches the job as an empty string; the lanes treat empty
as absent, so a development build simply omits the matching define, while
a production build fails with a message naming the variable.

Optional environment variables for Fastlane: `FIREBASE_TESTER_GROUPS`
(default `internal`), `RELEASE_NOTES`.

### Release keystore

Create it once and keep it outside the repository (the file and
`key.properties` are git-ignored; losing the keystore means losing the
ability to update the app):

```bash
keytool -genkey -v -keystore finora-release.jks -storetype JKS \
  -keyalg RSA -keysize 2048 -validity 10000 -alias finora
```

The release workflow decodes `ANDROID_KEYSTORE_BASE64` into the runner's
temporary directory and writes `apps/finora_app/android/key.properties`
(`storeFile`, `storePassword`, `keyAlias`, `keyPassword`), which
`build.gradle.kts` reads to define the `release` signing config. Without
that file Gradle falls back to the debug key so `flutter run --release`
works locally, and the `build_production` lane refuses to build.

## Running lanes locally

```bash
bundle install
bundle exec fastlane lanes
bundle exec fastlane android build_development
FIREBASE_SERVICE_ACCOUNT_FILE=~/keys/finora-sa.json \
FIREBASE_APP_ID_ANDROID_DEV=1:123:android:abc \
bundle exec fastlane android distribute_development build_number:42
```

A local production build needs `apps/finora_app/android/key.properties`
pointing at your keystore and `FINORA_API_URL` exported:

```bash
FINORA_API_URL=https://api.example.com/v1 \
bundle exec fastlane android build_production build_number:42
```

## Adding iOS signing later

1. Create the bundle id and provisioning profiles in the Apple Developer
   portal, or adopt `fastlane match`.
2. Add `App Store Connect` API key secrets.
3. Replace the `validate_production` lane with `build_app` + `upload_to_
   testflight` and extend the `ios` job in the release workflow.
