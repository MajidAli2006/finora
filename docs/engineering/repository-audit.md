# Repository audit

Finora started from a generic Flutter starter kit. Before the first line of
product code was written, the kit was audited to decide what carried over.

## What the kit provided

- A single application package with `lib/` folders per concern.
- GitHub Actions for CI, PR-title linting and a release pipeline with
  changelog generation.
- Fastlane with the Firebase App Distribution plugin.
- Documentation describing a layered architecture and Firebase setup.
- Editor, tooling and metadata files.
- The MIT licence.

## Decisions

| Area | Decision | Why |
| --- | --- | --- |
| Application layout | Replaced by a pub workspace with Melos and sixteen packages | Feature isolation, enforceable dependency rules, independent testing (ADR 0001, 0002) |
| CI workflow | Rewritten for the workspace: format, generated-code check, analysis, architecture check, coverage gate, three-platform build matrix | The kit's single-package workflow could not express per-package gates |
| PR-title and changelog config | Rewritten in the project's own categories | Same mechanism, project-specific wording |
| Release workflow | Rewritten: push-to-main development distribution, manual production release, service-account authentication, tagged release with APK | The kit used a token-based login and had no production path |
| Fastlane | Rewritten around `flutter build` from `apps/finora_app`; `Pluginfile` and `Gemfile.lock` kept | Flavours are Dart entrypoints; the plugin and lockfile are tool output |
| Documentation | Replaced by this `docs/` tree (ADRs, architecture, engineering) | The kit's documents described a different application |
| Tooling and metadata files | Removed | Not part of the product |
| Licence | Replaced by a proprietary notice | Finora is a portfolio application, not an open-source project |
| Lint configuration | Replaced by a shared `analysis_options.yaml` on `very_good_analysis` with strict language modes | Stricter than the kit's defaults, shared by every package |

## Baseline recorded before the rewrite

- Flutter 3.44.3 / Dart 3.12.2 pinned with FVM.
- The kit's own tests and analysis passed on that toolchain.
- No part of the kit's Dart code survives; `git diff` against the original
  commit shows every file as rewritten or deleted except the two generated
  Ruby files noted above.
