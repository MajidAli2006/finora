# Engineering report

Finora, December 2026. This report summarises what was built, how it was
verified and what remains open. Figures are measured on Flutter 3.44.3 /
Dart 3.12.2.

## 1. Outcome

A production-grade Flutter monorepo for a personal-finance application:
eighteen workspace packages (two apps, seven infrastructure packages, one
design system, eight features), three environments, a complete design
system with light and dark themes, English and Arabic, and a CI/CD pipeline.
The demo runs on iOS, Android and web without credentials.

| Metric | Value |
| --- | --- |
| Dart source lines (lib, excluding generated) | 21,854 across 300 files |
| Test source lines | 9,261 across 97 test files plus one integration test |
| Tests | 492 passing |
| Measured line coverage | 84.7% (6,591 of 7,781 lines, generated and barrel files excluded) |
| Analysis | 0 issues with infos fatal under `very_good_analysis` and strict language modes |
| Architecture check | passes for 18 packages |
| Localised strings | 285 keys per language (English, Arabic) |
| Widgetbook use cases | 40 |

## 2. Phases

| Phase | Delivered | Verification |
| --- | --- | --- |
| 1 Audit | Starter kit assessed; CI, Fastlane and docs rewritten, Dart code replaced ([repository-audit.md](repository-audit.md)) | diff against the original commit |
| 2 Foundation | Pub workspace, Melos scripts, FVM pin, shared strict lint, architecture check script | `melos bootstrap`, `analyze`, `arch:check` |
| 3 Infrastructure | core, networking, storage, security, feature flags, analytics, testing | 214 unit tests |
| 4 Design system | tokens, themes, 30+ components, four custom-painted charts, motion, text-scale helpers, Widgetbook | 48 widget and golden tests |
| 5 Shell | bootstrap, composition root, GoRouter stateful shell with session guard, adaptive navigation, lock gate | 31 app tests |
| 6 Features | eight features with domain, data (mock/remote/local) and presentation layers | 209 feature tests |
| 7 Quality | 300% text pass across every page, RTL, dark mode, coverage merge, integration journey | simulator screenshots, `coverage.sh`, integration run |
| 8 CI/CD | CI workflow, release workflow, PR-title lint, Fastlane lanes, secrets documented | workflow syntax validated, lanes dry-run locally |
| 9 Documentation | README with gallery and demo, 11 ADRs, architecture docs, engineering docs | review |
| 10 Review | this report | — |

## 3. Architecture

- **Boundaries are mechanical.** `scripts/check_architecture.dart` reads
  every `pubspec.yaml` and import and fails on a forbidden edge, a
  cross-package `src/` import, or Flutter/Dio/Hive in a domain layer.
- **Dependency inversion everywhere it pays.** Repositories, data sources,
  clocks, stores, authenticators, trackers and navigation are interfaces;
  the composition root is the only place implementations are chosen, and
  tests pass in-memory alternatives to the same function.
- **One way to fail.** `Result<T>` with a sealed `Failure` hierarchy; the
  compiler enforces exhaustive handling in presentation.
- **Money is exact.** Integer minor units with allocation that preserves
  totals; formatting is the only conversion to a double.
- **Features do not know about each other's routes.** Eight navigation
  contracts, one adapter.

## 4. UI and accessibility

- Atomic design system with tokens for colour, spacing, radii, shadows,
  typography and motion; themes expose app roles through a
  `ThemeExtension`.
- Motion: staggered entrances, press feedback, animated counts, shimmer
  skeletons, animated theme change; every duration resolves through the
  reduced-motion preference; controllers are owned and disposed by the
  widgets that create them.
- Text scaling: `TextOverflow.ellipsis` does not appear in production
  code. Layouts switch to stacked variants at 1.5× and above, figures scale
  to fit, display titles clamp at 2×, segmented controls stack, sticky day
  headers measure their text. Every page has a 300% test asserting no
  overflow; the pass found and fixed eleven overflows.
- RTL: Arabic layouts verified on device; directional alignment is used
  throughout (`AlignmentDirectional`, `EdgeInsetsDirectional`).
- Semantics labels on icon buttons, charts and progress indicators;
  44 explicit `Semantics` nodes in the design system and features.

## 5. Security

- Keychain-backed session store with inactivity expiry and a renew-before
  window; `restore()` is idempotent.
- Token attach and refresh in a Dio interceptor coordinated so concurrent
  401s trigger one refresh.
- Biometric app lock with a 30-second background threshold, a scripted
  authenticator for tests and a safe fallback when biometrics are
  unavailable.
- Redaction of credentials, tokens, account identifiers and card numbers
  in network logs; no analytics in production until a tracker is
  configured.
- No secrets committed; Firebase and API configuration via `--dart-define`
  and git-ignored generated files.

## 6. Testing

Tests are placed at the layer where the behaviour lives and named after
the rule they prove. The suite includes:

- Pure unit tests for money, date ranges, spending analysis, forecasting,
  contribution planning, grouping, validators, flags and session policy.
- Repository tests with mocked sources for each failure mapping and cache
  path.
- Cubit/bloc state-sequence tests including debounce and cancellation.
- Widget tests per page at default and 300% text, RTL and dark where
  layout differs.
- Golden tests for the custom charts and core components.
- Router, composition-root, session and lock-gate tests on the real demo
  graph with in-memory stores.
- A hermetic integration journey on the iOS simulator.

Coverage per package is listed in the README; every package is above its
gate and `melos run coverage -- --check` is a CI step.

### A bug found by the tests

The router test suite exposed a feedback loop: restoring a session
re-emitted `ActiveSession`, which the session controller treated as a new
session and restored again, indefinitely under fake time and as a burst of
repeated keychain reads on a device. The fix made `SessionManager.restore`
a no-op while a session is active and coalesced in-flight restores in the
controller; both are covered by regression tests.

## 7. Delivery

- CI gates: format, localisation completeness, analysis, architecture,
  coverage thresholds; build matrix for Android, web and iOS.
- Release: automatic development distribution on `main`, manual production
  release with tag, generated notes and APK. iOS is validated unsigned until
  an Apple Developer team is attached.

## 8. Known limitations and next steps

- There is no real backend; remote data sources are implemented and
  unit-tested against Dio but have not been exercised against a live API.
- The integration journey runs locally on a simulator; CI does not yet
  boot a simulator for it.
- Golden tests cover the design system, not every feature page.
- Biometrics are unsupported on web by design; the lock gate is bypassed
  there.
- iOS signing, App Store Connect upload and Android Play upload are not
  configured.
- Remote feature-flag evaluation is wired as an optional source but not
  connected to a Firebase project.
