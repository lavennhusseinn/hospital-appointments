#!/usr/bin/env bash
# Milestone 1 repository gate: verifies that every required deliverable file and
# heading exists, that Mermaid diagrams are present, and that no {{placeholder}} remains.
# Exit status 0 = pass, non-zero = fail. Run from the repository root:  bash scripts/check.sh
set -euo pipefail

cd "$(dirname "$0")/.."
DOCS="docs/milestone-1"
failures=0

fail() { echo "FAIL: $1"; failures=$((failures + 1)); }
pass() { echo "ok:   $1"; }

require_file() {
  if [[ -f "$1" ]]; then pass "file $1"; else fail "missing file $1"; fi
}

require_heading() {   # $1 = file, $2 = exact heading text (fixed string, line start)
  if [[ -f "$1" ]] && grep -qF -- "$2" "$1"; then
    pass "$1 has '$2'"
  else
    fail "$1 is missing heading '$2'"
  fi
}

require_count() {     # $1 = file, $2 = fixed string, $3 = minimum occurrences
  local n=0
  [[ -f "$1" ]] && n=$(grep -cF -- "$2" "$1" || true)
  if (( n >= $3 )); then pass "$1 has >= $3 x '$2' ($n)"; else fail "$1 has $n x '$2', needs >= $3"; fi
}

echo "== Required files =="
for f in README.md \
         "$DOCS/01-vision-and-scope.md" \
         "$DOCS/02-initial-domain-model.md" \
         "$DOCS/03-backlog-and-acceptance.md" \
         "$DOCS/04-wireframes-and-plan.md" \
         "$DOCS/05-team-agreements-and-dod.md" \
         .github/workflows/ci.yml \
         .github/pull_request_template.md; do
  require_file "$f"
done

echo "== Deliverable 1.1: vision and scope =="
f="$DOCS/01-vision-and-scope.md"
require_heading "$f" "## 1. Vision Statement"
require_heading "$f" "## 2. Scope Boundary Table"
require_heading "$f" "## 3. Fixed Technical Constraints vs. Temporary Assumptions"
require_heading "$f" "## 4. Decision Notes"
require_count   "$f" "**Revisit trigger**" 2

echo "== Deliverable 1.2: domain model =="
f="$DOCS/02-initial-domain-model.md"
require_heading "$f" "## 2. Encapsulation & Invariants Diagnosis"
require_heading "$f" "## 3. UML Class Diagram"
require_heading "$f" "## 4. Scenario Responsibility Walkthrough"
require_count   "$f" '```mermaid' 1
require_count   "$f" "classDiagram" 1

echo "== Deliverable 1.3: backlog and acceptance =="
f="$DOCS/03-backlog-and-acceptance.md"
require_heading "$f" "## 2. Ordered Product Backlog"
require_heading "$f" "### 2.2 INVEST check"
for h in "## Actor and value" "## Scope" "## Rules and assumptions" "## Estimate"; do
  require_heading "$f" "$h"
done
for id in AQ-01 AQ-02 AQ-03 AQ-04 AQ-05; do
  require_heading "$f" "# $id:"
done
for h in "## Given" "## When" "## Then" "## State afterwards"; do
  require_count "$f" "$h" 5
done
require_count "$f" "**EN-01**" 1

echo "== Deliverable 1.4: wireframes and plan =="
f="$DOCS/04-wireframes-and-plan.md"
require_heading "$f" "### View A"
require_heading "$f" "### View B"
require_heading "$f" "### View C"
for h in "## Iteration goal" "## Capacity" "## Forecast work" "## When to replan"; do
  require_heading "$f" "$h"
done
require_heading "$f" "Unallocated uncertainty buffer"

echo "== Deliverable 1.5: team agreements =="
f="$DOCS/05-team-agreements-and-dod.md"
require_heading "$f" "## 1. Definition of Done"
require_heading "$f" "## 2. Team Agreement"
require_heading "$f" "**WIP limit:**"
require_heading "$f" "## 3. Pull Request Review Evidence"

echo "== Milestone 2 deliverables =="
D2="docs/milestone-2"
for f in "$D2/01-smells-and-solid-model.md" "$D2/02-interfaces-and-dip.md" \
         "$D2/03-tdd-and-test-doubles.md" "$D2/04-sprint-1-retrospective.md"; do
  require_file "$f"
done
require_heading "$D2/01-smells-and-solid-model.md" "## 2.1 Change-pressure analysis"
require_heading "$D2/01-smells-and-solid-model.md" "Responsibility Allocation Table"
require_heading "$D2/01-smells-and-solid-model.md" "## 2.5 Behavioural contract"
require_heading "$D2/02-interfaces-and-dip.md" "## 3.2 The fat interface we rejected"
require_heading "$D2/02-interfaces-and-dip.md" "## 3.4 Failure policy"
require_heading "$D2/02-interfaces-and-dip.md" "## 3.5 Composition Root"
require_heading "$D2/03-tdd-and-test-doubles.md" "## 4.2 Episode 1"
require_heading "$D2/03-tdd-and-test-doubles.md" "## 4.3 Episode 2"
require_count   "$D2/03-tdd-and-test-doubles.md" "TC-" 10
require_heading "$D2/03-tdd-and-test-doubles.md" "## 4.5 Test doubles"
require_heading "$D2/04-sprint-1-retrospective.md" "Pull request review records"
require_heading "$D2/04-sprint-1-retrospective.md" "retrospective"
for img in $(grep -rhoE 'images/[a-z0-9-]+\.png' "$D2" | sort -u); do
  [[ -f "$D2/$img" ]] || fail "missing picture $D2/$img"
done
left2=$(grep -rnE 'Team to fill|\[Fill\]|Team to confirm' "$D2" || true)
if [[ -n "$left2" ]]; then echo "$left2"; fail "Milestone 2 still has team fields to fill"; else pass "no unfilled Milestone 2 fields"; fi

echo "== Milestone 3 deliverables =="
D3="docs/milestone-3"
ADR="docs/ADR-001-layered-architecture.md"
for f in "$D3/01-adapter-and-creational-patterns.md" "$D3/02-strategy-and-state-models.md" \
         "$D3/03-layered-package-architecture.md" "$D3/04-sprint-2-retrospective.md" "$ADR" \
         scripts/check-layers.sh scripts/test-check-layers.sh; do
  require_file "$f"
done
require_heading "$D3/01-adapter-and-creational-patterns.md" "## 2.3 Adapter Translation & Failure Contract Table"
require_heading "$D3/01-adapter-and-creational-patterns.md" "## 2.5 Declined patterns"
require_heading "$D3/02-strategy-and-state-models.md" "## 3.1 Variation pressure analysis"
require_heading "$D3/02-strategy-and-state-models.md" "## 3.3 Complete State Transition Table"
require_count   "$D3/02-strategy-and-state-models.md" "ST-" 10
require_heading "$D3/02-strategy-and-state-models.md" "## 3.6 Observer and Command"
require_heading "$D3/03-layered-package-architecture.md" "## 4.2 Permitted-Dependency Matrix"
require_heading "$D3/03-layered-package-architecture.md" "## 4.3 Package principles"
require_heading "$D3/03-layered-package-architecture.md" "## 4.6 Entities, value objects and the Repository contract"
for h in "## 5.1 Context" "## 5.2 Decision" "## 5.3 Alternatives considered" "## 5.4 Consequences" "## 5.5 Verification"; do
  require_heading "$ADR" "$h"
done
require_heading "$D3/04-sprint-2-retrospective.md" "## 6.3 Pull request review records"
require_heading "$D3/04-sprint-2-retrospective.md" "## 6.4 Sprint 2 retrospective"
for img in $(grep -rhoE 'images/[a-z0-9-]+\.png' "$D3" | sort -u); do
  [[ -f "$D3/$img" ]] || fail "missing picture $D3/$img"
done
for img in $(grep -hoE 'milestone-3/images/[a-z0-9-]+\.png' "$ADR" | sort -u); do
  [[ -f "docs/$img" ]] || fail "missing picture docs/$img"
done
left3=$(grep -rniE 'team to fill|\[fill\]|done / not done' "$D3" "$ADR" || true)
if [[ -n "$left3" ]]; then echo "$left3"; fail "Milestone 3 still has team fields to fill"; else pass "no unfilled Milestone 3 fields"; fi

echo "== Milestone 4 deliverables =="
D4="docs/milestone-4"
ADR2="docs/ADR-002-injected-change-and-flag.md"
for f in "$D4/00-sprint-3-overview.md" "$D4/01-legacy-characterisation-and-seam.md" \
         "$D4/02-flow-metrics-and-change-impact.md" "$D4/03-boundary-tests-flag-and-cicd.md" \
         "$D4/04-sprint-3-retrospective.md" "$D4/05-ui-ux-design.md" "$ADR2" \
         scripts/fixtures/lc-08/hospital/application/BookingCoordinator.java; do
  require_file "$f"
done
require_heading "$D4/01-legacy-characterisation-and-seam.md" "## 2.4 Characterisation test table"
require_count   "$D4/01-legacy-characterisation-and-seam.md" "CH-" 6
require_heading "$D4/01-legacy-characterisation-and-seam.md" "## 2.5 Suspected Defect log"
require_heading "$D4/01-legacy-characterisation-and-seam.md" "## 2.3 Seam design"
require_heading "$D4/01-legacy-characterisation-and-seam.md" "## 2.6 Step-by-step refactoring sequence"
require_heading "$D4/02-flow-metrics-and-change-impact.md" "## 3.1 Measurement contract"
require_heading "$D4/02-flow-metrics-and-change-impact.md" "## 3.3 How velocity and commit counts can be misused"
require_heading "$D4/02-flow-metrics-and-change-impact.md" "## 3.6 Change footprint of CR-01"
require_heading "$D4/03-boundary-tests-flag-and-cicd.md" "## 4.3 Boundary contract test suite"
require_count   "$D4/03-boundary-tests-flag-and-cicd.md" "| BT-" 8
require_heading "$D4/03-boundary-tests-flag-and-cicd.md" "## 4.5 End-to-end journeys and the feature flag"
require_heading "$D4/03-boundary-tests-flag-and-cicd.md" "## 4.6 Five-stage CI/CD pipeline"
for h in "## 5.1 Context" "## 5.2 Decision" "## 5.3 Alternatives considered" "## 5.4 Consequences"; do
  require_heading "$ADR2" "$h"
done
require_heading "$D4/04-sprint-3-retrospective.md" "## 6.3 Pull request review records"
require_heading "$D4/04-sprint-3-retrospective.md" "## 6.4 Sprint 3 retrospective"
for img in $(grep -rhoE 'images/[a-z0-9-]+\.png' "$D4" | sort -u); do
  [[ -f "$D4/$img" ]] || fail "missing picture $D4/$img"
done
for img in $(grep -hoE 'milestone-4/images/[a-z0-9-]+\.png' "$ADR2" | sort -u); do
  [[ -f "docs/$img" ]] || fail "missing picture docs/$img"
done
left4=$(grep -rniE 'team to fill|team to confirm|\[fill\]|done / not done' "$D4" "$ADR2" || true)
if [[ -n "$left4" ]]; then echo "$left4"; fail "Milestone 4 still has team fields to fill"; else pass "no unfilled Milestone 4 fields"; fi
hidden=$(LC_ALL=C grep -rlF $'\xe2\x80\x8b' "$D4" "$ADR2" || true)
if [[ -n "$hidden" ]]; then echo "$hidden"; fail "hidden zero-width characters (copied from Word)"; else pass "no hidden zero-width characters"; fi

echo "== No unfilled placeholders (Appendix C.1) =="
# The literal phrase {{placeholder}} is allowed where the docs talk about the rule itself.
left=$(grep -rnE '\{\{[^}]*\}\}' README.md "$DOCS" | grep -vF '{{placeholder}}' || true)
if [[ -n "$left" ]]; then
  echo "$left"
  fail "unfilled {{...}} placeholders remain (replace them with real team data)"
else
  pass "no unfilled placeholders"
fi

echo
if (( failures > 0 )); then
  echo "Repository checks FAILED: $failures problem(s)."
  exit 1
fi
echo "All repository checks passed."
