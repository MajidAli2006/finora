# ADR 0008: GoRouter shell with feature navigation contracts

**Status:** Accepted — 2026-11

## Context

Deep links, an auth guard, four persistent tabs with their own stacks, and
features that must not know about each other's routes.

## Decision

- `AppRoutes` lists every path once; detail paths are built by functions
  (`AppRoutes.goal(id)`), so tests, deep links and the adapter agree.
- `AppRouter` builds a `GoRouter` with a `StatefulShellRoute.indexedStack`
  of four branches (home, accounts, insights, goals). Each branch keeps its
  own navigation stack and scroll state.
- The router's `refreshListenable` is the `SessionController`; a single
  `redirect` holds users on the splash until the session is restored,
  sends signed-out users to welcome and signed-in users away from public
  routes. Public paths are the set in `AppRoutes.public`.
- Every feature declares a navigation interface describing outcomes
  (`openGoal`, `openCategoryTransactions(category, range)`). `AppNavigator`
  implements all of them and is the only class that knows URLs. Entities
  travel as `extra` so a detail page renders immediately and refetches in
  the background.
- The adaptive scaffold from the design system renders the dock or rail and
  calls `goBranch`, so tab switching never pushes history.
- A `GoRouterRefresh` helper turns streams into listenables; an unknown
  route renders `NotFoundPage`.

## Consequences

- Deep links such as `/goals/<id>` or `/home/transactions?category=dining`
  resolve through the same routes as in-app navigation.
- Router behaviour (guard, restore, sign-out) is covered by widget tests
  that drive a real `GoRouter` with the demo composition root.
