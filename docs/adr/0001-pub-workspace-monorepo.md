# ADR 0001: Pub workspace monorepo driven by Melos

**Status:** Accepted — 2026-11

## Context

Finora is split into an application, a component catalogue, seven
infrastructure packages, a design system and eight feature packages. Every
package needs one Dart SDK, one dependency resolution and one lint
configuration, and a developer must be able to run, analyse and test any
subset without ceremony.

Three layouts were considered:

1. A single application package with folders per feature.
2. Independent packages resolved separately with path dependencies.
3. A pub workspace (Dart 3.5+) with Melos for task running.

## Decision

Option 3. The root `pubspec.yaml` lists every member under `workspace:`;
each member declares `resolution: workspace`. One lockfile at the root
guarantees identical versions everywhere. Melos reads the same list, so
there is no `melos.yaml` to drift out of sync, and its scripts
(`analyze`, `test`, `coverage`, `arch:check`, `gen`, the `build:*` and
`run:*` helpers) are the only entry points CI and developers use.

Package boundaries are real: a feature can only import what its own
`pubspec.yaml` depends on, which is what makes the dependency rules in
ADR 0002 enforceable.

## Consequences

- One `melos bootstrap` resolves the whole tree in a few seconds; there is
  no per-package `pubspec.lock` (they are ignored).
- The Flutter version is pinned with FVM (`.fvmrc`) and Melos is pointed at
  that SDK, so every contributor and CI job compiles with the same toolchain.
- Analysis runs over explicit source roots rather than `.` because an iOS
  build leaves Swift package checkouts with their own pubspecs under
  `build/`, which would otherwise be analysed.
- Member packages are `publish_to: none`; nothing here is meant for pub.dev.
