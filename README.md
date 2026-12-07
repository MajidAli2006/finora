<p align="center">
  <img src="docs/media/demo.gif" alt="Finora demo: dashboard, transactions, accounts, insights, goals and dark mode" width="300">
</p>

<h1 align="center">Finora</h1>

<p align="center">
  Every account, one clear picture.<br>
  A personal-finance app for iOS, Android and web, built as a production-grade Flutter monorepo.
</p>

<p align="center">
  <a href="docs/media/demo.mp4">Watch the demo (MP4)</a> ·
  <a href="#screenshots">Screenshots</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#getting-started">Getting started</a> ·
  <a href="#quality">Quality</a> ·
  <a href="docs/adr/README.md">Decision records</a>
</p>

---

Finora tracks balances across current, savings, credit and investment
accounts, groups spending by day, merchant and category, forecasts the end
of the month and keeps savings goals on pace. It ships with a seeded demo
that needs no account, so anyone can open the app and explore it.

The codebase is the point. It is organised as a Dart pub workspace of
eighteen packages with Clean Architecture inside every feature, a
token-driven design system that survives 300% text and right-to-left
layouts, typed feature flags, secure session handling, a tested
integer-based money type, and a CI/CD pipeline with Fastlane and GitHub
Actions.

## Highlights

- **Monorepo with enforced boundaries.** Pub workspace + Melos; a script
  verifies dependency direction and feature isolation on every build.
- **Clean Architecture per feature.** Domain, data and presentation layers;
  mock, remote and local data sources; repositories return typed `Result`s.
- **Money is never a double.** `Money` works in integer minor units with
  exact arithmetic, allocation and locale-aware formatting.
- **A design system, not a theme file.** Tokens, `ThemeExtension`s, light
  and dark modes, custom-painted charts, motion that respects reduced
  motion, and a Widgetbook catalogue.
- **Accessible by construction.** No ellipsis anywhere; every page has a
  300% text test; Arabic RTL; semantics on interactive elements.
- **Secure sessions.** Keychain-backed session store, inactivity expiry,
  token refresh through the network layer, biometric app lock, redacted
  logs.
- **Three environments.** Demo (seeded, offline), development (simulated
  latency and failures) and production, chosen by entrypoint, configured by
  `--dart-define`.
- **Proven, not promised.** 535 tests across 17 packages, 85.4% measured
  line coverage with per-package gates, strict analysis, a hermetic
  integration journey on the simulator.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-welcome.png" width="220"><br><sub>Welcome</sub></td>
    <td align="center"><img src="docs/screenshots/02-sign-in.png" width="220"><br><sub>Sign in</sub></td>
    <td align="center"><img src="docs/screenshots/03-dashboard.png" width="220"><br><sub>Dashboard</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04-accounts.png" width="220"><br><sub>Accounts</sub></td>
    <td align="center"><img src="docs/screenshots/09-transactions.png" width="220"><br><sub>Transactions</sub></td>
    <td align="center"><img src="docs/screenshots/05-insights.png" width="220"><br><sub>Spending insights</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/06-goals.png" width="220"><br><sub>Savings goals</sub></td>
    <td align="center"><img src="docs/screenshots/08-notifications.png" width="220"><br><sub>Notifications</sub></td>
    <td align="center"><img src="docs/screenshots/07-settings.png" width="220"><br><sub>Settings</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/10-dashboard-dark.png" width="220"><br><sub>Dashboard, dark</sub></td>
    <td align="center"><img src="docs/screenshots/12-insights-dark.png" width="220"><br><sub>Insights, dark</sub></td>
    <td align="center"><img src="docs/screenshots/13-goals-dark.png" width="220"><br><sub>Goals, dark</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/14-dashboard-arabic.png" width="220"><br><sub>Arabic, RTL</sub></td>
    <td align="center"><img src="docs/screenshots/16-dashboard-text-300.png" width="220"><br><sub>Dashboard at 300% text</sub></td>
    <td align="center"><img src="docs/screenshots/17-accounts-text-300.png" width="220"><br><sub>Accounts at 300% text</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/11-accounts-dark.png" width="220"><br><sub>Accounts, dark</sub></td>
    <td align="center"><img src="docs/screenshots/15-settings-arabic.png" width="220"><br><sub>Settings, Arabic</sub></td>
    <td align="center"><img src="docs/screenshots/18-settings-text-300.png" width="220"><br><sub>Settings at 300% text</sub></td>
  </tr>
</table>

## Architecture

```mermaid
flowchart TB
  subgraph Application
    app[finora_app<br/>entrypoints · composition root · router · session]
    wb[finora_widgetbook]
  end

  subgraph Features
    auth[authentication]
    dash[dashboard]
    acc[accounts]
    tx[transactions]
    ins[spending_insights]
    goals[savings_goals]
    notif[notifications]
    settings[settings]
  end

  subgraph Infrastructure
    core[core]
    net[networking]
    store[storage]
    sec[security]
    flags[feature_flags]
    ana[analytics]
    testing[testing]
  end

  ds[design_system]

  app --> Features
  app --> Infrastructure
  app --> ds
  wb --> ds
  Features --> ds
  Features --> Infrastructure
  dash --> acc & tx & goals
  acc --> tx
  ins --> tx
  net & store & sec & flags & ana --> core
```

Each feature package has the same shape:

```mermaid
flowchart LR
  P[Pages & widgets] --> B[Cubit / Bloc]
  B --> RC[Repository contract]
  RC -.-> RI[Repository impl]
  RI --> M[Mock source<br/>fixtures + latency]
  RI --> R[Remote source<br/>Dio]
  RI --> L[Local source<br/>Hive cache]
  B --> S[Domain services]
  S --> E[Entities · Money · Result]
```

How a sign-in reaches the screen:

```mermaid
sequenceDiagram
  participant UI as SignInPage
  participant C as SignInCubit
  participant R as AuthRepository
  participant S as SessionManager
  participant Router as GoRouter

  UI->>C: submit(email, password)
  C->>C: validate credentials
  C->>R: signIn(credentials)
  R->>S: start(session) (keychain)
  R-->>C: Result<AuthUser>
  S-->>Router: session changed (refreshListenable)
  Router->>Router: redirect /sign-in → /home
```

Key rules, all enforced by `melos run arch:check`:

- Infrastructure packages depend only on `finora_core`.
- The design system depends on no other workspace package.
- Features may depend on infrastructure, the design system and an explicit
  allow-list of features (dashboard → accounts, transactions, goals;
  accounts → transactions; insights → transactions). Nothing else.
- Domain code never imports Flutter, Dio or Hive.
- Features navigate through small interfaces that the app implements in one
  adapter; only `AppNavigator` knows URLs.

Read more in [`docs/architecture`](docs/architecture/overview.md) and the
[decision records](docs/adr/README.md).

### Repository layout

```
apps/
  finora_app/            the application (demo, development, production entrypoints)
  finora_widgetbook/     component catalogue
packages/
  finora_core/           Result, Failure, Money, environment, clock, logging, validation
  finora_networking/     Dio client, interceptors, retry, token refresh, connectivity
  finora_storage/        key-value store, cache with policies, fixtures
  finora_security/       sessions, secure store, biometrics, app lock
  finora_feature_flags/  typed flags with layered sources
  finora_analytics/      tracker contract and implementations
  finora_testing/        pumpApp, goldens, fakes
  finora_design_system/  tokens, themes, atoms, molecules, organisms, charts, motion
  features/
    finora_authentication  finora_dashboard  finora_accounts  finora_transactions
    finora_spending_insights  finora_savings_goals  finora_notifications  finora_settings
scripts/                 architecture check, coverage merge and summary, fixture generator
fastlane/                Android build and distribution lanes, iOS validation
.github/workflows/       ci, release, pr-title
docs/                    adr, architecture, engineering, screenshots, media
```

## Getting started

Requirements: [FVM](https://fvm.app) (the repository pins Flutter 3.44.3),
Xcode or Android Studio for a device target, Ruby 3.3+ only if you run
Fastlane.

Melos is a dev dependency of the workspace, so it runs through the pinned
SDK with `fvm dart run melos`; a globally activated `melos` would use
whichever Dart is on your `PATH`. Every `melos …` command in this document
assumes the alias on the first line.

```bash
alias melos='fvm dart run melos'
fvm install
melos bootstrap            # resolves the workspace and generates localisations
melos run analyze          # strict analysis, infos are fatal
melos run arch:check       # dependency rules
melos run test             # every package
melos run run:demo         # run the demo on the connected device or simulator
```

Open the demo and tap **Explore the demo**, or sign in with the bundled
account `demo@finora.app` / `Finora123`.

### Environments

| Flavour | Entrypoint | Data | Latency & failures | Developer tools |
| --- | --- | --- | --- | --- |
| demo | `main_demo.dart` | seeded fixtures | instant | on |
| development | `main_development.dart` | fixtures, or a real API with `FINORA_USE_MOCKS=false` | 400–1200 ms, 8% failures | on |
| production | `main_production.dart` | `FINORA_API_URL` | none | off |

Firebase is optional and off by default; see
[`docs/engineering/firebase.md`](docs/engineering/firebase.md).

### Useful scripts

| Command | What it does |
| --- | --- |
| `melos run format:check` | formatting gate used by CI |
| `melos run l10n:check` | fails if any translation is missing a key or an ICU argument |
| `melos run coverage` | runs every suite with coverage and prints the per-package table (`--check` enforces thresholds) |
| `melos run test:golden:update` | regenerates design-system goldens |
| `melos run integration` | runs the demo journey on the first connected device |
| `melos run widgetbook` | opens the component catalogue in Chrome |
| `melos run build:web` | builds the demo for the web |
| `bundle exec fastlane lanes` | lists Android and iOS lanes |

## Quality

| Check | Result |
| --- | --- |
| Tests | 492 passing across 17 packages (unit, widget, golden, integration) |
| Line coverage | 85.4% measured; gates per package, see below |
| Analysis | `very_good_analysis` with strict casts, inference and raw types; infos fatal; zero issues |
| Architecture | `scripts/check_architecture.dart` passes for 18 packages |
| Integration | demo journey (explore → accounts → goals → settings → sign out) passes on the iOS simulator |

Measured coverage by package (`melos run coverage`):

| Package | Coverage | Gate |
| --- | ---: | ---: |
| finora_security | 96.0% | 85% |
| finora_spending_insights | 94.8% | 75% |
| finora_core | 91.7% | 85% |
| finora_dashboard | 90.1% | 75% |
| finora_feature_flags | 90.1% | 85% |
| finora_savings_goals | 88.0% | 75% |
| finora_notifications | 87.8% | 75% |
| finora_accounts | 87.7% | 75% |
| finora_networking | 87.2% | 85% |
| finora_settings | 87.1% | 75% |
| finora_analytics | 86.8% | 80% |
| finora_authentication | 86.3% | 75% |
| finora_design_system | 82.1% | 70% |
| finora_transactions | 77.3% | 75% |
| finora_storage | 75.8% | 75% |
| finora_app | 67.3% | 55% |

Generated localisations and barrel files are excluded. The remaining
uncovered lines in the application package are platform bootstrap and
widget plumbing that the integration test exercises on a device instead.

Tests are written to prove a rule rather than to touch a line: money
arithmetic is exact, allocation sums to the whole, sessions expire on the
policy, the lock engages after thirty seconds in the background, every page
renders at 300% text without overflow, the router guards protected routes
and restores a session before deciding. See
[ADR 0010](docs/adr/0010-testing-strategy.md).

## Accessibility and localisation

- WCAG 2.2 AA colour contrast in both themes; focus and pressed states on
  every control; semantics labels on icon buttons, charts and progress.
- Text scaling to 300% without ellipsis: layouts restack, numbers scale to
  fit, display titles clamp, sticky headers measure their text.
- Reduced motion collapses every animation to zero duration.
- English and Arabic with full right-to-left layout; money and dates are
  formatted per locale; strings live in ARB files per package.

## Security

- Sessions are stored in the platform keychain and expire on inactivity.
- Tokens are attached and refreshed by a network interceptor; the UI never
  sees them.
- Biometric app lock after thirty seconds in the background, with a safe
  fallback when biometrics are unavailable.
- Logs and analytics pass through a redactor that masks tokens,
  credentials, account numbers and card numbers.
- No secrets in the repository: API hosts and Firebase options arrive
  through `--dart-define` and git-ignored generated files.

## Delivery

- **CI** (`.github/workflows/ci.yml`): format, localisation check,
  analysis, architecture check, tests with coverage gates, then Android,
  web and iOS builds.
- **Release** (`.github/workflows/release.yml`): development builds go to
  internal testers on every push to `main`; production is a manual
  dispatch that tags a release with generated notes and the APK.
- **Fastlane**: `build_*` and `distribute_*` lanes for Android, validation
  lanes for iOS. Details in
  [`docs/engineering/release-process.md`](docs/engineering/release-process.md).

## Documentation

- [Architecture overview](docs/architecture/overview.md),
  [anatomy of a feature](docs/architecture/feature-anatomy.md),
  [runtime flows](docs/architecture/runtime-flows.md)
- [Architecture decision records](docs/adr/README.md)
- [Engineering report](docs/engineering/engineering-report.md),
  [implementation plan](docs/engineering/implementation-plan.md),
  [repository audit](docs/engineering/repository-audit.md)
- [Release process](docs/engineering/release-process.md),
  [Firebase](docs/engineering/firebase.md)

## Author

Designed and built by **Majid Ali**.

## Licence

Finora is proprietary software published as a portfolio demonstration. See
[LICENSE](LICENSE).
