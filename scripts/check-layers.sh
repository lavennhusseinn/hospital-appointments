#!/usr/bin/env bash
# scripts/check-layers.sh : fails when an import breaks the Permitted-Dependency Matrix
# Usage: bash scripts/check-layers.sh [root]   (default root: src/main/java/hospital)
set -u
ROOT="${1:-src/main/java/hospital}"
[ -d "$ROOT" ] || { echo "check-layers: no source yet (design-only), skipped"; exit 0; }
declare -A FORBID=(
  [ui]="hospital.infrastructure hospital.domain.port hospital.domain.policy"
  [application]="hospital.ui hospital.infrastructure"
  [domain]="hospital.ui hospital.application hospital.infrastructure"
  [infrastructure]="hospital.ui hospital.application"
)
fail=0
for layer in ui application domain infrastructure; do
  for bad in ${FORBID[$layer]}; do
    while IFS= read -r hit; do
      echo "FORBIDDEN  $layer -> ${bad#hospital.}   $hit"; fail=$((fail+1))
    done < <(grep -rnE "^import (static )?${bad//./\\.}\." "$ROOT/$layer" 2>/dev/null)
  done
done
echo "check-layers: $fail forbidden import(s)"
[ "$fail" -eq 0 ]
