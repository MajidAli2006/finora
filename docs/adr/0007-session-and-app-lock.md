# ADR 0007: Session manager, token store and biometric app lock

**Status:** Accepted — 2026-11

## Context

A finance app must keep a person signed in across launches, expire the
session on inactivity, refresh tokens without the UI noticing, and cover
balances when the app returns from the background. These rules must be
testable without a device.

## Decision

`finora_security` owns the policy, free of Flutter widgets:

- `SessionManager` holds a `SessionState` (`NoSession` /
  `ActiveSession`), persists sessions through a `SessionStore` backed by the
  platform keychain (`FlutterSecureStore`, with an in-memory store for tests
  and web), enforces `SessionPolicy` (inactivity timeout, renew-before
  window) and emits changes on a broadcast stream. `restore()` is
  idempotent: it returns immediately when a session is already active.
- `AppLockController` decides whether to lock after `AppLockPolicy.
  lockAfterBackground` (30 s) using an injected `Clock`.
- `BiometricAuthenticator` abstracts `local_auth`; an unsupported
  implementation keeps web and tests honest.

The application layer adapts these to the UI:

- `SessionController` (a `ChangeNotifier` the router listens to) restores
  the session at start-up, learns the signed-in user and coalesces
  concurrent restores so a session that becomes active mid-restore joins the
  in-flight call rather than starting another one.
- `SessionTokenStore` implements the networking layer's `AuthTokenStore`
  and `TokenRefresher` so Dio can attach and refresh tokens without knowing
  the session manager.
- `AppLockGate` observes lifecycle events and paints the lock screen; the
  policy stays in the controller.

Logs and analytics pass through `SensitiveDataRedactor`, which masks
tokens, credentials, account identifiers and card numbers.

## Consequences

- The session rules have unit tests with a fixed clock; the restore
  feedback loop found during integration testing is covered by regression
  tests in both the manager and the controller.
- Biometric behaviour is fully testable with a scripted authenticator.
- Token refresh against a real API is a single injected function; the demo
  simply lets sessions expire.
