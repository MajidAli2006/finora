# ADR 0002: Clean Architecture per feature with explicit feature edges

**Status:** Accepted — 2026-11

## Context

Personal-finance screens share data (a goal shows transactions, the
dashboard summarises accounts) which makes it tempting to let features
reach into each other. Without a rule the package graph becomes a web and
nothing can be tested or replaced in isolation.

## Decision

Every feature package has the same shape:

```
lib/src/
  domain/        entities, repository contracts, domain services   (pure Dart)
  data/          DTOs, data sources (mock / remote / local), repository implementations
  presentation/  blocs or cubits, pages, widgets, navigation contract
  di/            register<Feature>Module(GetIt)
```

Dependency direction is enforced by `scripts/check_architecture.dart`,
which runs in CI as `melos run arch:check`:

- Infrastructure packages depend only on `finora_core` (feature flags may
  also use storage).
- The design system depends on no workspace package.
- Features depend on infrastructure, the design system and an explicit
  allow-list of other features: accounts → transactions,
  spending_insights → transactions, dashboard → accounts, transactions and
  savings_goals. Anything else fails the build.
- Domain code may not import Flutter, Dio or Hive; presentation code may not
  import Dio or Hive.
- No package imports another package's `src/`.

Features never navigate directly. Each declares a small navigation
interface (for example `SavingsGoalsNavigation.openGoal(goal)`) and the
application implements all of them in one adapter (ADR 0008).

Use cases exist only where they add behaviour (validation, orchestration,
calculation). A method that would only forward a repository call is not
wrapped; presentation calls the repository directly.

## Consequences

- A feature can be built, tested and reviewed on its own; its tests mock
  only its repository contracts.
- The allowed feature edges are visible in one place and changing them is a
  deliberate, reviewed act.
- Some duplication is accepted in formatting helpers rather than creating a
  shared "utils" package that would become a dumping ground.
