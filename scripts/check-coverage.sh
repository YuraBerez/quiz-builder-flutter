#!/usr/bin/env bash
# Line-coverage gate over coverage/lcov.info: fails under the minimum.
# Usage: scripts/check-coverage.sh [minimum-percent]   (default 85)
set -euo pipefail

minimum="${1:-85}"
lcov="coverage/lcov.info"
[[ -f "$lcov" ]] || { echo "::error::$lcov not found; run flutter test --coverage first."; exit 1; }

read -r covered total < <(awk -F: '/^LF/{lf+=$2}/^LH/{lh+=$2}END{print lh, lf}' "$lcov")
[[ "$total" -gt 0 ]] || { echo "::error::$lcov lists no lines."; exit 1; }

percent=$(awk -v c="$covered" -v t="$total" 'BEGIN{printf "%.2f", 100*c/t}')
echo "Line coverage: $percent% ($covered/$total), minimum $minimum%."
awk -v p="$percent" -v m="$minimum" 'BEGIN{exit !(p+0 >= m+0)}' || {
  echo "::error::Coverage $percent% is under the minimum $minimum%."
  exit 1
}
