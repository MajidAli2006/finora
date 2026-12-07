# Architecture decision records

Each record captures one decision that shaped Finora, the options that were
weighed and the consequences accepted. Records are numbered in the order the
decisions were made and are never edited after acceptance; a change of mind
gets a new record that supersedes the old one.

| # | Decision | Status |
| --- | --- | --- |
| [0001](0001-pub-workspace-monorepo.md) | Pub workspace monorepo driven by Melos | Accepted |
| [0002](0002-clean-architecture-per-feature.md) | Clean Architecture per feature with explicit feature edges | Accepted |
| [0003](0003-money-in-minor-units.md) | Money as integer minor units, never doubles | Accepted |
| [0004](0004-result-over-exceptions.md) | `Result` and typed `Failure`s across layer boundaries | Accepted |
| [0005](0005-environments-and-mock-sources.md) | Three environments and simulated data sources | Accepted |
| [0006](0006-design-system-and-text-scaling.md) | Token-driven design system that survives 300% text | Accepted |
| [0007](0007-session-and-app-lock.md) | Session manager, token store and biometric app lock | Accepted |
| [0008](0008-navigation-contracts.md) | GoRouter shell with feature navigation contracts | Accepted |
| [0009](0009-typed-feature-flags.md) | Typed feature flags with layered sources | Accepted |
| [0010](0010-testing-strategy.md) | Testing strategy and coverage thresholds | Accepted |
| [0011](0011-ci-and-release.md) | CI gates and a Fastlane release flow | Accepted |
