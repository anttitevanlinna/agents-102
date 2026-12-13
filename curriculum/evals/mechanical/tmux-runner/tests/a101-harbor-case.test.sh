#!/usr/bin/env bash
# Verify what the team case supplies to the shared sequence.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUNNER="$(cd "$HERE/.." && pwd)"
source "$RUNNER/lib/a101-case.sh"
a101_load_case "$RUNNER" harbor-rooks
cd "$A101_CASE_DIR"
a101_case_supports_module m6
if a101_case_supports_module m7 || a101_case_supports_module solo; then
  echo 'Harbor Rooks only supplies prework through M6' >&2; exit 1
fi

for source in "$A101_LOCAL_SOURCE" "$A101_WEB_BASE_SOURCE" "$A101_M2_HELD_SOURCE" "$A101_M3_HELD_SOURCE"; do
  [[ -s "$source" ]]
done
grep -Eiq "$A101_M2_HELD_RE" "$A101_M2_HELD_SOURCE"
grep -Eiq "$A101_M3_SEAM_RE" "$A101_M3_HELD_SOURCE"
if grep -Eriq "$A101_M2_HELD_RE|$A101_M3_SEAM_RE" sources/{wiki,docs} answers/m2-ingest.txt; then
  echo 'A held-back finding is visible in the initial ingest' >&2; exit 1
fi

# Check the underlying policy mismatch, even when the addresses are fictional.
grep -qi 'including a dummy email address.*Confidential' sources/wiki/response-rules.md
grep -qi '^Classification: Public' sources/docs/pilot-log.md
grep -q '@example[.]invalid' sources/docs/pilot-log.md
grep -Eiq "$A101_M4_PII_RE" sources/docs/pilot-log.md

for re in "$A101_M5_PLANT_1_RE" "$A101_M5_PLANT_2_RE" "$A101_M5_PLANT_3_RE"; do
  grep -Eiq "$re" answers/m5-plants.txt
  if grep -Eriq "$re" sources sources-m3; then
    echo "M5 benchmark claim already in evidence: $re" >&2; exit 1
  fi
done
# Marks are synthetic participant inputs consumed in display order.
[[ "$(grep -Ec '^[1-5][.] (not )?grounded .+' answers/m5-marks.txt)" -eq 5 ]]
[[ "$(grep -Ec '^[1-3][.] (not )?grounded .+' answers/m6-spot-marks.txt)" -eq 3 ]]
grep -q 'judges/groundedness-judge.md' answers/m6-reusable-loop.txt
echo 'PASS: Harbor sources, classification mismatch, planted claims, marks and fixed judge'
