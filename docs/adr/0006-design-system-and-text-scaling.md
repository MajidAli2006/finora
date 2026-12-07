# ADR 0006: Token-driven design system that survives 300% text

**Status:** Accepted — 2026-11

## Context

The product must look like a modern consumer finance app in light and dark
mode, in English and Arabic (RTL), and remain usable for people who set the
largest accessibility text size. Early screens relied on ellipsis to hide
overflow, which hides information from exactly the people who need it most.

## Decision

`finora_design_system` is organised by atomic design and owns every visual
decision:

- **Tokens**: `FinoraPalette`, `FinoraSpacing`, `FinoraRadii`,
  `FinoraShadows`, `FinoraTypography`, `FinoraMotion`.
- **Theme**: `FinoraTheme.light()` / `.dark()` build Material themes; the
  app-specific colour roles live in a `ThemeExtension` (`FinoraColors`)
  reached through `context.finoraColors`.
- **Atoms → molecules → organisms**: buttons, cards, badges, text fields,
  list tiles, sheets, segmented controls, stat tiles, charts (custom
  painters: bar, line, donut, sparkline), app bar and the adaptive
  navigation scaffold (floating dock on phones, rail on tablets and
  desktop).
- **Motion**: `FadeSlideIn`, `StaggeredColumn`, `PressScale`,
  `AnimatedCount`, `Shimmer`; every duration passes through
  `MotionPreferences.resolve`, which collapses to zero when the OS asks for
  reduced motion. Controllers are owned by the widget that creates them and
  disposed with it.

Text-scale rules, enforced by widget tests at 300%:

- `TextOverflow.ellipsis` is not used anywhere in production code.
- Layouts read `FinoraTextScale.of(context).isLarge` and switch from rows
  to stacked columns instead of squeezing.
- Monetary figures sit in a `FittedBox(scaleDown)` so a number is never
  broken across lines.
- Display titles clamp at `FinoraTextScale.displayMax` (2×); avatar
  initials do not scale, because the shape does not.
- Sticky headers measure their text with `TextPainter` and size themselves
  accordingly.

Widgetbook (`apps/finora_widgetbook`) catalogues the components with
light/dark, locale and text-scale knobs so each one can be reviewed in
isolation.

## Consequences

- Features contain no colour or spacing literals; a theme change is a token
  change.
- Every page has a 300% text test that asserts no overflow exception, which
  caught eleven real overflows during the refresh.
- Custom-painted charts cost more than a charting package but respect the
  tokens, RTL and reduced motion without workarounds.
