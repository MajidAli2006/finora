# Architecture overview

Finora is a Flutter monorepo organised as a pub workspace. The application
is thin: it composes packages, owns navigation and session plumbing, and
nothing else. Business behaviour lives in feature packages that follow the
same Clean Architecture shape, and everything they share sits in a small set
of infrastructure packages underneath.

## Package map

```mermaid
flowchart TB
  subgraph apps
    app[finora_app]
    wb[finora_widgetbook]
  end

  subgraph features
    auth[finora_authentication]
    dash[finora_dashboard]
    acc[finora_accounts]
    tx[finora_transactions]
    ins[finora_spending_insights]
    goals[finora_savings_goals]
    notif[finora_notifications]
    settings[finora_settings]
  end

  subgraph infrastructure
    core[finora_core]
    net[finora_networking]
    store[finora_storage]
    sec[finora_security]
    flags[finora_feature_flags]
    ana[finora_analytics]
    testing[finora_testing]
  end

  ds[finora_design_system]

  app --> features
  app --> infrastructure
  app --> ds
  wb --> ds

  features --> ds
  features --> infrastructure

  dash --> acc
  dash --> tx
  dash --> goals
  acc --> tx
  ins --> tx

  net --> core
  store --> core
  sec --> core
  flags --> core
  flags --> store
  ana --> core
  testing --> core
  testing --> ds
```

Edges between features are the only ones allowed by
`scripts/check_architecture.dart`; every other feature pair is forbidden
and the check fails the build if one appears.

## Layers inside a feature

```mermaid
flowchart LR
  UI[Pages and widgets] --> Bloc[Cubit / Bloc]
  Bloc --> Repo[Repository contract]
  Repo -.implemented by.-> Impl[Repository implementation]
  Impl --> Mock[Mock source\nfixtures + latency]
  Impl --> Remote[Remote source\nDio]
  Impl --> Local[Local source\nHive cache]
  Bloc --> Services[Domain services]
  Services --> Entities[Entities and value types]
  Impl --> Entities
```

- **Domain** (`domain/`): entities, value types, repository contracts and
  services such as `NetWorthCalculator`, `SpendingAnalyzer`,
  `ContributionPlanner` or `TransactionGrouping`. Pure Dart, no Flutter.
- **Data** (`data/`): DTOs with explicit `fromJson`/`toJson`, one data
  source contract with mock, remote and local implementations, and the
  repository implementation that maps exceptions to `Failure`s and applies
  cache policy.
- **Presentation** (`presentation/`): a cubit or bloc per screen, pages
  built from design-system components, formatting helpers and a navigation
  contract the app implements.
- **DI** (`di/`): one `register<Feature>Module(GetIt)` function that wires
  the feature given what the composition root already registered.

## Cross-cutting packages

| Package | Responsibility |
| --- | --- |
| `finora_core` | `Result`/`Failure`, `Money`/`Currency`/`MoneyFormatter`, `AppEnvironment`, `Clock`, `Logger`, `DateRange`/`Month`, pagination, validation, `SensitiveDataRedactor`, `LatencySimulator` |
| `finora_networking` | `ApiClient` over Dio, `NetworkConfig`, auth/correlation-id/retry/logging interceptors, `TokenRefreshCoordinator`, connectivity monitor, exception mapping |
| `finora_storage` | `KeyValueStore` (Hive and in-memory), prefixed stores, `CacheStore` with `CachePolicy`, fixture reader |
| `finora_security` | `SessionManager`, `SessionPolicy`, secure stores (keychain and in-memory), biometric authenticator, `AppLockController` |
| `finora_feature_flags` | `FeatureFlag<T>`, `FinoraFlags`, layered sources, override persistence |
| `finora_analytics` | `AnalyticsTracker` contract, logging/no-op/composite/recording trackers, route observer |
| `finora_testing` | `pumpApp`, golden configuration, fake logger, mutable clock, fixture loader |
| `finora_design_system` | Tokens, themes, atoms, molecules, organisms, charts, motion, text-scale and layout helpers, localised strings |

## Application shell

`apps/finora_app` contains:

- `main_demo.dart`, `main_development.dart`, `main_production.dart`:
  entrypoints that pick an `AppEnvironment` and call `bootstrap`.
- `bootstrap.dart`: error handlers, bloc observer, optional Firebase
  initialisation, session restore, `runApp`.
- `di/composition_root.dart`: builds the object graph in a fixed order
  (core, storage, security, networking, flags, analytics, feature modules,
  app services). Tests pass in-memory stores to the same function.
- `navigation/`: `AppRoutes`, `AppRouter` (GoRouter stateful shell with the
  session guard) and `AppNavigator` (implements every feature navigation
  contract).
- `session/`: `SessionController` (restores and tracks the signed-in user)
  and `SessionTokenStore` (bridges the session manager to Dio).
- `app/`: `FinoraApp` (theme, locale and lock gate follow preferences),
  `ShellScaffold`, `SplashPage`, `NotFoundPage`, `AppLockGate`.

See [feature-anatomy.md](feature-anatomy.md) for a walk through one feature
and [runtime-flows.md](runtime-flows.md) for start-up, authentication,
session and deep-link sequences.
