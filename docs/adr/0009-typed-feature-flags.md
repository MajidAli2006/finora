# ADR 0009: Typed feature flags with layered sources

**Status:** Accepted — 2026-11

## Context

Some capabilities (spending forecast, goal suggestions, the notification
digest, biometric unlock) should be switchable per environment and, later,
remotely, without string keys scattered through the code.

## Decision

`finora_feature_flags` defines `FeatureFlag<T>` with a key, default and
description, and `FinoraFlags` declares every flag as a constant. Code
reads `flags.isEnabled(FinoraFlags.spendingForecast)` or
`flags.value(FinoraFlags.transactionsPageSize)`; raw keys are not
permitted outside the package.

`FeatureFlags` resolves a value through an ordered list of sources, first
answer wins:

1. `OverrideFeatureFlagSource` — per-device overrides persisted in the
   key-value store, edited in the settings → Developer → Feature flags
   inspector (available in demo and development).
2. A remote source, once one is wired in. The intended provider is
   Firebase Remote Config behind a `FeatureFlagSource`; the dependency is
   not taken until that source exists, so nothing remote ships today.
3. `StaticFeatureFlagSource` — per-environment defaults from
   `FlagDefaults.forEnvironment`.
4. The flag's own default.

## Consequences

- Flags are discoverable (`FinoraFlags.all`) and typed; a typo is a compile
  error.
- The inspector makes QA of flag combinations possible on a device without
  a rebuild.
- Remote evaluation is optional; the app behaves identically with Firebase
  absent.
