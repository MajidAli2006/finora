#!/usr/bin/env bash
# Runs every package's tests with coverage and merges the results into one
# LCOV report at coverage/lcov.info, then prints a per-package summary.
#
#   bash scripts/coverage.sh            # all packages
#   bash scripts/coverage.sh --check    # also fail below the thresholds
#
# Generated localisation output and package barrel files are excluded from
# the figures (see coverage_summary.dart) because they contain no logic of
# their own.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# The SDK is resolved the same way Melos resolves it: an explicit
# MELOS_SDK_PATH wins (CI points it at the runner's Flutter), otherwise the
# FVM link checked into the workspace, otherwise whatever is on PATH.
SDK="${MELOS_SDK_PATH:-$ROOT/.fvm/flutter_sdk}"
if [[ -x "$SDK/bin/flutter" ]]; then
  FLUTTER="${FLUTTER:-$SDK/bin/flutter}"
  DART="${DART:-$SDK/bin/dart}"
else
  FLUTTER="${FLUTTER:-flutter}"
  DART="${DART:-dart}"
fi
OUT="$ROOT/coverage"
MERGED="$OUT/lcov.info"

mkdir -p "$OUT"
: > "$MERGED"

packages=(
  packages/finora_core
  packages/finora_networking
  packages/finora_storage
  packages/finora_security
  packages/finora_analytics
  packages/finora_feature_flags
  packages/finora_design_system
  packages/features/finora_authentication
  packages/features/finora_accounts
  packages/features/finora_transactions
  packages/features/finora_spending_insights
  packages/features/finora_savings_goals
  packages/features/finora_notifications
  packages/features/finora_settings
  packages/features/finora_dashboard
  apps/finora_app
)

for package in "${packages[@]}"; do
  echo "== $package"
  (
    cd "$ROOT/$package"
    rm -rf coverage
    # Quiet on success; the full runner output is shown when a test fails so
    # a CI failure is diagnosable from the log alone.
    log="$OUT/$(basename "$package").test.log"
    if ! "$FLUTTER" test --no-pub --coverage >"$log" 2>&1; then
      cat "$log"
      exit 1
    fi
  )
  # Paths inside a package report are package-relative; prefix them so the
  # merged file is valid from the repository root. Filtering of generated
  # files happens record by record in the summary script, never here: a
  # dropped SF line would leave its DA lines attached to the previous file.
  sed "s#^SF:lib/#SF:$package/lib/#" "$ROOT/$package/coverage/lcov.info" \
    >> "$MERGED"
done

"$DART" run "$ROOT/scripts/coverage_summary.dart" "$MERGED" "$@"
