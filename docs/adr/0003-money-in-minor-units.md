# ADR 0003: Money as integer minor units, never doubles

**Status:** Accepted — 2026-11

## Context

Balances, transaction amounts, goal targets and forecasts are added,
subtracted, allocated and compared throughout the app. Binary floating
point cannot represent most decimal amounts (`0.1 + 0.2 != 0.3`), and a
balance that is a penny out is a bug a user notices.

## Decision

`finora_core` provides `Money(minorUnits: int, currency: Currency)`.

- Arithmetic (`+`, `-`, unary `-`, `* num`) operates on integers; scaling
  rounds half away from zero.
- Mixing currencies throws `CurrencyMismatchException`; there is no implicit
  conversion.
- `allocate(parts)` distributes remainders so the parts always sum to the
  whole, the classic bill-splitting rule.
- `ratioOf(total)` is the only operation that returns a double, and only for
  progress rings and charts.
- `MoneyFormatter` is the single place a value becomes a `double`, after all
  arithmetic is finished, and it formats through `intl` per locale so Arabic
  users see Arabic-Indic digits and correct symbol placement.
- JSON carries `minorUnits` and `currency`; DTOs never parse decimals.

Localisation strings take pre-formatted text, never raw numbers, so the
ARB files contain no numeric formatting logic.

## Consequences

- Money tests prove exactness (`0.10 + 0.20 == 0.30`) and the allocation
  invariant rather than hoping.
- Developers must reach for `Money.fromMajor` deliberately when building
  fixtures, which keeps rounding decisions explicit.
