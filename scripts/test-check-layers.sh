#!/usr/bin/env bash
# scripts/test-check-layers.sh : proves that check-layers.sh passes and fails as intended (LC-01 to LC-08)
set -u
F=scripts/fixtures
failures=0
expect() { # expect <exit-code> <test-id> <root or "">
  if [ -n "$3" ]; then out=$(bash scripts/check-layers.sh "$3"); code=$?
  else out=$(cd "$(mktemp -d)" && bash "$OLDPWD/scripts/check-layers.sh"); code=$?; fi
  if [ "$code" = "$1" ]; then echo "PASS $2 (exit $code)"; else echo "FAIL $2: expected exit $1, got $code"; echo "$out"; failures=$((failures+1)); fi
}
expect 0 "LC-01 no source folder"                      ""
expect 1 "LC-02 domain imports infrastructure"          "$F/lc-02/hospital"
expect 1 "LC-03 application imports ui"                 "$F/lc-03/hospital"
expect 0 "LC-04 infrastructure imports a domain port"   "$F/lc-04/hospital"
expect 0 "LC-05 ui imports a domain result value"       "$F/lc-05/hospital"
expect 1 "LC-06 two forbidden imports"                  "$F/lc-06/hospital"
expect 1 "LC-07 ui imports a domain port"                "$F/lc-07/hospital"
expect 1 "LC-08 application imports the legacy report"   "$F/lc-08/hospital"
n=$(bash scripts/check-layers.sh "$F/lc-06/hospital" | grep -c '^FORBIDDEN')
if [ "$n" = 2 ]; then echo "PASS LC-06 reports both breaks"; else echo "FAIL LC-06: reported $n, expected 2"; failures=$((failures+1)); fi
echo "test-check-layers: $failures failure(s)"
[ "$failures" -eq 0 ]
