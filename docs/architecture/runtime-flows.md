# Runtime flows

## Start-up

```mermaid
sequenceDiagram
  participant M as main_<flavour>.dart
  participant B as bootstrap
  participant CR as CompositionRoot
  participant SC as SessionController
  participant R as AppRouter

  M->>B: bootstrap(Environments.<flavour>)
  B->>CR: configure(environment)
  CR-->>B: GetIt container
  B->>B: install error handlers and bloc observer
  B->>B: Firebase.initializeApp (only if enabled and options supplied)
  B->>SC: restore()
  SC->>SC: AuthRepository.restore() (coalesced)
  SC-->>B: isRestored = true
  B->>R: runApp(FinoraApp)
  R->>R: redirect: splash → home or welcome
```

The splash is shown until `SessionController.isRestored` is true, so the
app never flashes the welcome screen at a signed-in user.

## Authentication and session

```mermaid
stateDiagram-v2
  [*] --> Restoring
  Restoring --> SignedOut: no stored session
  Restoring --> SignedIn: stored session valid
  SignedOut --> SignedIn: sign in / register / explore demo
  SignedIn --> SignedOut: sign out
  SignedIn --> SignedOut: session expired (inactivity or token)
  SignedIn --> Locked: backgrounded ≥ 30 s with biometric unlock on
  Locked --> SignedIn: biometric success (or unavailable)
```

- `SessionManager` persists the session in the keychain and emits state
  changes. `restore()` is a no-op while a session is active.
- `SessionController` listens and exposes `isSignedIn`, `currentUser` and
  `isRestored` to the router through `refreshListenable`.
- `SessionTokenStore` lets the networking auth interceptor read the access
  token and request a refresh; on refresh failure the session ends and the
  router redirects to welcome.
- `AppLockGate` covers the UI when `AppLockController` decides the app was
  away long enough; the biometric prompt comes from
  `BiometricAuthenticator`.

## Navigation and deep links

```mermaid
flowchart TB
  splash["/ (splash)"]
  welcome["/welcome"] --> signin["/sign-in"]
  welcome --> register["/register"]
  subgraph shell [StatefulShellRoute]
    home["/home"] --> tx["/home/transactions"] --> txd["/home/transactions/:id"]
    home --> notif["/home/notifications"]
    home --> settings["/home/settings"] --> flagsp["/home/settings/flags"]
    accounts["/accounts"] --> accd["/accounts/:id"] --> acctx["/accounts/:id/transactions"]
    insights["/insights"]
    goals["/goals"] --> goald["/goals/:id"]
  end
  splash --> welcome
  splash --> home
```

Every path is a constant or builder in `AppRoutes`. A deep link to a
protected route while signed out is redirected to welcome; the `redirect`
runs again when the session changes.

## Data and caching

```mermaid
sequenceDiagram
  participant Cubit
  participant Repo as Repository
  participant Cache as CacheStore (Hive)
  participant Remote as Remote source (Dio)

  Cubit->>Repo: fetch()
  Repo->>Cache: read(key)
  alt fresh per CachePolicy
    Cache-->>Repo: cached DTOs
    Repo-->>Cubit: Success(entities)
  else stale or missing
    Repo->>Remote: GET /resource
    alt ok
      Remote-->>Repo: DTOs
      Repo->>Cache: write(key, DTOs)
      Repo-->>Cubit: Success(entities)
    else offline / error
      Remote-->>Repo: NetworkException
      Repo-->>Cubit: FailureResult(OfflineFailure | ServerFailure | …)
    end
  end
```

In demo and development builds the remote source is replaced by a mock
source reading JSON fixtures through a `LatencySimulator`, which adds seeded
latency and failures so every state above is exercised.

## Networking pipeline

Requests pass through interceptors in this order: correlation id → auth
(attach bearer, refresh once on 401 through `TokenRefreshCoordinator`) →
retry (exponential backoff for idempotent methods and retryable status
codes) → logging (with `SensitiveDataRedactor` applied to headers and
bodies). `NetworkExceptionMapper` converts Dio errors into typed
`NetworkException`s that repositories map to `Failure`s.
