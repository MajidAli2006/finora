# Anatomy of a feature: savings goals

`packages/features/finora_savings_goals` is a representative feature. The
same structure applies to every other feature package.

```
lib/
  finora_savings_goals.dart            public API: entities, repository contract,
                                       cubits, pages, navigation contract, module
  l10n/
    savings_goals_en.arb               strings (English)
    savings_goals_ar.arb               strings (Arabic)
  src/
    domain/
      entities/                        SavingsGoal, NewSavingsGoal, GoalIcon
      repositories/                    SavingsGoalRepository (contract)
      services/                        ContributionPlanner, SavingsGoalValidator
    data/
      models/                          SavingsGoalDto (JSON in/out)
      sources/                         SavingsGoalDataSource contract,
                                       Local (Hive) and Remote (Dio) implementations
      repositories/                    SavingsGoalRepositoryImpl
    presentation/
      bloc/                            SavingsGoalsCubit + state
      pages/                           list page, detail page
      sheets/                          goal form sheet, contribute sheet
      widgets/                         goal card, pace badge, formatting helpers
      navigation/                      SavingsGoalsNavigation contract
    di/
      savings_goals_module.dart        registerSavingsGoalsModule(GetIt)
test/
  domain/ data/ presentation/          mirrors lib/src
```

## Flow of one interaction: contributing to a goal

```mermaid
sequenceDiagram
  participant P as ContributeSheet
  participant C as SavingsGoalsCubit
  participant R as SavingsGoalRepositoryImpl
  participant S as SavingsGoalDataSource
  participant N as SavingsGoalsNavigation

  P->>C: contribute(goalId, Money)
  C->>C: SavingsGoalValidator.contribution(amount, goal)
  alt invalid
    C-->>P: state.validation = ValidationFailure(errors)
  else valid
    C->>R: contribute(goalId, amount)
    R->>S: contribute(goalId, amount)
    S-->>R: SavingsGoalDto or throws
    R-->>C: Result<SavingsGoal>
    C-->>P: state with updated goal (ring animates)
    P->>N: closeGoal() is left to the page; sheet pops itself
  end
```

Points worth noticing:

- The cubit validates with a domain service before touching the repository,
  so invalid input never produces a network call.
- The repository returns `Result`; the cubit folds it into state and the
  page renders a localised message for each failure type.
- Money stays `Money` end to end. The sheet parses text through
  `Money.tryParse`; the DTO serialises minor units.
- The page asks the navigation contract for outcomes; it has no idea what a
  route is.

## Tests that come with it

| Layer | What is proved |
| --- | --- |
| `ContributionPlanner` | Suggested monthly amount for a deadline, rounding, "already funded" and "no deadline" cases |
| `SavingsGoalValidator` | Name, target, deadline and contribution rules, each with the error code the UI maps |
| `SavingsGoalRepositoryImpl` | Mapping of source exceptions to failures, cache refresh behaviour |
| `SavingsGoalsCubit` | Emitted state sequences for load, create, contribute, delete and failures |
| Pages | Rendering of each state, the create flow, 300% text and RTL layouts without overflow |
