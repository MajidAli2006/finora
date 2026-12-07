# ADR 0005: Three environments and simulated data sources

**Status:** Accepted — 2026-11

## Context

Finora has no backend of its own. It still has to demonstrate real
networking, caching and error handling, run without credentials for anyone
who opens the repository, and be configurable for a real API later.

## Decision

`AppEnvironment` (in `finora_core`) is a value object resolved once in a
`main_<flavour>.dart` entrypoint and passed into the composition root.
Nothing reads a global.

| Flavour | Data | Firebase | Developer tools | Notes |
| --- | --- | --- | --- | --- |
| demo | mock fixtures, seeded | off | on | `main_demo.dart`; no credentials |
| development | mock by default, `FINORA_USE_MOCKS=false` for a real API | opt-in | on | 400–1200 ms simulated latency, 8% failure rate |
| production | remote API via `FINORA_API_URL` | opt-in | off | instant simulation, warning-level logs |

Each feature has a data-source contract with up to three implementations:
`Mock*DataSource` (JSON fixtures under `assets/fixtures` read through
`FixtureReader`), `Remote*DataSource` (Dio) and, where it makes sense,
`Local*DataSource` (Hive key-value store with `CachePolicy`). A
`LatencySimulator` wraps the mock sources with configurable, seeded latency
and failure injection so the demo exercises loading, retry and error states
exactly as a real API would.

Secrets never live in the repository: the API host and Firebase options
arrive through `--dart-define` and `flutterfire configure` output that is
git-ignored.

## Consequences

- The demo is reproducible (same seed, same data) and safe to show.
- Error handling is exercised constantly in development rather than only
  when a server misbehaves.
- Switching a feature to a real endpoint is a one-line change in its DI
  module; nothing in presentation knows which source is active.
