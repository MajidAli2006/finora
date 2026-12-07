# ADR 0011: CI gates and a Fastlane release flow

**Status:** Accepted — 2026-12

## Context

Every change should be proven before it merges, and shipping a build to
testers should be one command that works identically on a laptop and in
GitHub Actions.

## Decision

**CI (`.github/workflows/ci.yml`)** runs on pull requests and pushes to
`main`:

1. `verify` — bootstrap, format check, localisation completeness check,
   analysis with infos fatal, architecture check, tests with coverage
   thresholds; golden failures and the coverage report are uploaded as
   artefacts.
2. `build` matrix — Android development APK, web demo bundle (uploaded as
   an artefact) and an unsigned iOS build on macOS.

Pull-request titles must follow conventional commits
(`.github/workflows/pr-title.yml`) because the release notes are generated
from them.

**Release (`.github/workflows/release.yml`)**: a push to `main` distributes
the development flavour to internal testers through Firebase App
Distribution; a manual dispatch chooses development or production.
Production tags `v<version>` from the app's pubspec, generates a changelog
from merged pull requests and attaches the APK. iOS is validated as an
unsigned build until an Apple Developer team is attached.

**Fastlane (`fastlane/Fastfile`)** has four Android lanes
(`build_development`, `build_production`, `distribute_development`,
`distribute_production`) and two iOS validation lanes. Lanes shell out to
`flutter build` from `apps/finora_app`, because flavours are Dart
entrypoints. Firebase authenticates with a service account written to a
temporary file from a secret; without it the lane builds and skips upload,
so forks and dry runs are safe.

## Consequences

- Nothing secret is in the repository; `docs/engineering/release-process.md`
  lists the secrets a maintainer must add.
- Build numbers come from the workflow run number, so every distributed
  binary is distinguishable while the version in `pubspec.yaml` remains a
  deliberate decision.
