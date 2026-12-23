#!/usr/bin/env bash
# The full local gate: format, analyze, tests with coverage, and (with
# FORBIDDEN_PATTERNS set) the content check. Prints "check passed" at the end.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test --coverage
scripts/check-coverage.sh
if [[ -n "${FORBIDDEN_PATTERNS:-}" ]]; then
  scripts/check-content.sh
else
  echo "FORBIDDEN_PATTERNS is not set; content check skipped locally."
fi
echo "check passed"
