# ADR 0010: Testing strategy and coverage thresholds

**Status:** Accepted — 2026-11

## Context

A coverage number on its own says nothing about whether the tests would
catch a regression. The goal is tests that document behaviour and fail for
the right reason.

## Decision

Tests are written at the layer where the behaviour lives:

- **Domain services and value types** (money, date ranges, spending
  analysis, contribution planning, grouping): pure unit tests with explicit
  inputs and expected outputs. Names state the rule being proved.
- **Repositories**: unit tests with mocked data sources covering the
  success path, each failure mapping and cache behaviour.
- **Blocs and cubits**: `bloc_test` style sequences asserting emitted
  states, including debounce and cancellation.
- **Pages and widgets**: widget tests through `pumpApp`, which installs the
  theme, localisations and window size; every page has a 300% text variant
  asserting no overflow, plus RTL and dark-mode checks where layout differs.
- **Design system**: widget tests per atom/molecule and deterministic
  goldens for the custom charts.
- **Application**: composition-root, router-guard, session and app-lock
  tests that use the real demo graph with in-memory stores.
- **Integration**: a hermetic journey test on a simulator that explores the
  demo, browses accounts and goals and signs out.

Coverage is measured per package (`melos run coverage`) and gated in CI
with thresholds set from what the package is: 85% for core, networking,
security and feature flags; 75% for storage and every feature; 70% for the
design system; 55% for the application shell, whose remaining lines are
platform bootstrap and widget plumbing exercised by the integration test
instead. Generated localisations and barrel files are excluded.

Mock sources use a `LatencySimulator`, so widget tests that touch real
fixtures run inside `tester.runAsync`; everything else runs under the fake
async zone.

## Consequences

- Thresholds are honest ceilings on regression, not targets to game; they
  may only be raised, and a drop fails the pipeline.
- The engineering report publishes the measured numbers rather than the
  thresholds.
