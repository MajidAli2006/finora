# ADR 0004: `Result` and typed `Failure`s across layer boundaries

**Status:** Accepted — 2026-11

## Context

Network calls fail, caches miss, sessions expire and input is invalid.
Letting exceptions cross from data sources into blocs makes every call site
a guess about what might be thrown and leaves the UI with a stack trace
rather than a message it can localise.

## Decision

Repositories return `Future<Result<T>>`, a sealed type with two cases,
`Success(value)` and `FailureResult(failure)`. `Failure` is a sealed
hierarchy (`OfflineFailure`, `NetworkFailure`, `ServerFailure`,
`UnauthorizedFailure`, `NotFoundFailure`, `ValidationFailure`,
`CacheFailure`, `CancelledFailure`, `UnexpectedFailure`) that carries a
message for logs and an optional cause that never reaches the UI.

- Data sources throw; repositories catch at the boundary and map to a
  `Failure` (`NetworkExceptionMapper` for Dio).
- `Result` offers `map`, `flatMap`, `flatMapAsync`, `fold` and `getOrElse`
  so call sites compose without nested `try` blocks.
- Presentation switches exhaustively on the failure type to pick a
  localised message; the compiler flags a new failure that is not handled.
- Equality ignores `cause`, so tests compare failures by meaning.

## Consequences

- Every error path is a value that tests can assert on.
- A little ceremony at call sites (`switch` or `fold`) is accepted in
  exchange for the UI never seeing an unhandled exception from the data
  layer.
