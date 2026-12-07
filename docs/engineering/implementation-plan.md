# Implementation plan

Phases are executed in order; each ends with analysis, tests and documentation
updates. All ten phases are complete; the outcome is summarised in
[engineering-report.md](engineering-report.md).

| Phase | Scope | Verification | Status |
| --- | --- | --- | --- |
| 1 Audit | Read the kit, record baseline, decide what to keep. | `docs/engineering/repository-audit.md` | Done |
| 2 Foundation | Pub workspace + Melos 8, FVM pin (3.44.3), shared lint, package skeletons with explicit public APIs, architecture check script. | `melos bootstrap`, `melos run analyze`, `melos run arch:check` | Done |
| 3 Shared infrastructure | `finora_core` (Result/Failure, Money, environment, clock, logger), `finora_networking`, `finora_storage`, `finora_security`, `finora_feature_flags`, `finora_analytics`, `finora_testing`. | Unit tests per package | Done |
| 4 Design system | Tokens, ThemeExtensions, light/dark themes, atoms, molecules, organisms, custom-painted charts, responsive + accessibility foundations, Widgetbook app. | Widget + golden tests, Widgetbook runs | Done |
| 5 Application shell | Bootstrap, composition root, environments (demo/dev/prod), GoRouter shell with auth guard, adaptive navigation, localisation wiring. | App runs in demo mode on web and iOS | Done |
| 6 Business features | authentication, transactions, accounts, savings_goals, notifications, settings, spending_insights, dashboard (dependency order). Mock + Dio + local data sources, cache policies, fixtures. | Unit + widget tests per feature | Done |
| 7 Quality | Localisation (en, ar), accessibility passes, golden suites, integration journeys, coverage, performance checks. | `melos run coverage`, integration tests on simulator | Done |
| 8 CI/CD | Fastlane adapted to `apps/finora_app`, PR / dev-release / prod-release workflows, service-account Firebase auth, caching, secrets documented. | Workflow lint, local lane dry runs | Done |
| 9 Documentation | README, ADRs, architecture diagrams, screenshots, developer setup. | Review | Done |
| 10 Final review | Architecture, security, accessibility, test and code-quality review; engineering report. | Full `melos run` suite | Done |
