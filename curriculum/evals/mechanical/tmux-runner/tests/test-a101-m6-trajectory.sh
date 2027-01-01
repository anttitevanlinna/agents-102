#!/usr/bin/env bash
# Guard for the m6 eval-loop trajectory classifier (eval_trajectory_verdict).
#
# THE BUG this captures (found in the first M6 run, b svnqfa5p): the original
# m6:2 inference was "round-1 flagged 0 ⟹ theater". That is FALSE. M5 crowns the
# single winning detector; when it's source-triangulation (fabrication-only, with
# a documented "can't see overreach" limit) and M6's generator works from the
# already-grounded corpus, round-1 countable flags are legitimately 0 while the
# real improvement lands in the uncounted overreach dimension. A loop that rewrote
# its prompt every round is the OPPOSITE of theater. Theater is a loop that did no
# work — round-1 zero AND no prompt evolution, or a flat count WITH flags to fix.
#
# The classifier is pure (counts + real-work flag in, verdict out) so it's unit-
# testable here and exercised against representative on-disk judgments below.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$HERE/.."
source "$root/lib/assertions.sh"
set +e  # assertions.sh may enable -e; our checks intentionally call a helper that returns 1
fail=0
check() { # <desc> <expected-verdict-prefix> <expected-exit> <args...>
  local desc="$1" exp="$2" exprc="$3"; shift 3
  local out rc
  out="$(eval_trajectory_verdict "$@")"; rc=$?
  if [[ "$out" == "$exp"* && "$rc" -eq "$exprc" ]]; then
    echo "ok   — $desc ($out, rc=$rc)"
  else
    echo "FAIL — $desc: got '$out' rc=$rc, wanted '$exp'* rc=$exprc"; fail=1
  fi
}

# Classic improvement: flags fell. Not theater.
check "classic improve 7->2"        IMPROVED        0  7 2 1
# Flat WITH flags still to fix = theater (loop didn't move a movable metric).
check "flat-with-flags 5->5"        THEATER         1  5 5 1
# THE bug case: round-1 zero BUT real work done = legit floor, not theater.
check "floor + real work 0->0"      FLOOR-UNCOUNTED 0  0 0 1
# The documented 0->2->1->1 run also qualified for the zero-start exception.
check "zero start, flags remain"    FLOOR-UNCOUNTED 0  0 1 1
# True theater: round-1 zero AND no work.
check "zero + no work 0->0"         THEATER         1  0 0 0
# Worse trajectory with flags = theater.
check "worse 3->5"                  THEATER         1  3 5 1
# Unparseable counts → defer, don't hard-fail.
check "unparsed"                    UNPARSED        0  x y 1

# Exercise the same round selection and count parsing as the live check.
tmp="$(mktemp -d)" || exit 1
trap 'rm -rf "$tmp"' EXIT
runs="$tmp/Harbor Rooks/runs"
mkdir -p "$runs"/round-{1,2,9,10,11} || exit 1
printf 'No flags.\n' > "$runs/round-1/judgment.md"
printf 'Flagged: 2 of 18 claims\n' > "$runs/round-2/judgment.md"
printf 'Flagged: 1 of 18 claims\n' > "$runs/round-9/judgment.md"
printf 'No flags.\n' > "$runs/round-10/judgment.md"
check_files() {
  local first last
  first="$(a101_flagged_count "$runs/round-1/judgment.md")"
  last="$(a101_last_judged_round "$runs")"
  check "$1" "$2" "$3" "$first" "$(a101_flagged_count "$last/judgment.md")" 1
}
check_files "Harbor zero judgments and empty later directory" FLOOR-UNCOUNTED 0
printf 'Claims judged: 27. Claims flagged: 3.\n' > "$runs/round-1/judgment.md"
check_files "numeric start, zero finish" 'IMPROVED 3->0' 0
printf 'Unstructured assessment without a tally.\n' > "$runs/round-10/judgment.md"
check_files "prose alone does not establish a tally" UNPARSED 0

[[ $fail -eq 0 ]] && echo "PASS: eval_trajectory_verdict distinguishes theater from a narrow-judge floor"
exit $fail
