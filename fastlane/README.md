# Fastlane lanes

Lanes build from `apps/finora_app` and pick a flavour by Dart entrypoint.
Run them from the repository root with `bundle exec fastlane <platform> <lane>`.

| Platform | Lane | What it does |
| --- | --- | --- |
| android | `build_development` | Debug APK of `main_development.dart` |
| android | `build_production` | Release APK of `main_production.dart` |
| android | `distribute_development` | Build, then upload to Firebase App Distribution |
| android | `distribute_production` | Build, then upload to Firebase App Distribution |
| ios | `validate_development` | Unsigned iOS build of the development flavour |
| ios | `validate_production` | Unsigned iOS build of the production flavour |

Options and environment:

- `build_number:<n>` stamps the binary; CI passes the workflow run number.
- `FINORA_API_URL` becomes a `--dart-define` for the networking base URL.
- `FIREBASE_SERVICE_ACCOUNT_FILE`, `FIREBASE_APP_ID_ANDROID_DEV` and
  `FIREBASE_APP_ID_ANDROID_PROD` enable distribution. Without them the
  distribute lanes build and stop, which keeps local runs and forks safe.
- `FIREBASE_TESTER_GROUPS` (default `internal`) and `RELEASE_NOTES` are
  passed through to App Distribution.

See `docs/engineering/release-process.md` for the full pipeline.
