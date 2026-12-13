#!/usr/bin/env bash
# M3 T7 looked for Rumelt's labels (diagnos|guiding|coherent action) in crux.md.
# The prompt asks for the call, the why in plain language and 3-5 steps, so a
# plan that did exactly that failed the chain on the Mac 2026-12-13. The check
# now reads the ## Project plan section for the call, the why and >=3 steps.
# Run: bash tests/m3-plan-kernel.test.sh
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/assertions.sh"
set +e
pass=0 fail=0
check(){ if [[ "$2" == "$3" ]]; then pass=$((pass+1)); echo "  ok   - $1"; else fail=$((fail+1)); echo "  FAIL - $1 (want [$3] got [$2])" >&2; fi; }
SB="$(mktemp -d)"; trap 'rm -rf "$SB"' EXIT
head='# Crux

## Crux
Pricing for volatile SMB.

## Question
Keep usage-based pricing?
'
printf '%s\n## Project plan\n\n**The call:** keep them in scope for one replay.\n\n**Why:** only monthly averages, nothing replayed.\n\n**Steps**\n\n1. **By 20 December: get the facts.**\n2. **Write the drop rule.**\n3. **Hold the sales line now.**\n4. **Replay and decide.**\n' "$head" > "$SB/live.md"
check "live Mac plan (plain words, no Rumelt labels) passes" "$(a101_plan_kernel_missing "$SB/live.md")" ""
printf '%s\n## Project plan\n\nWe recommend a replay because the data is thin.\n\n- get the facts\n- write the drop rule\n- replay\n\n## Later\n1. x\n' "$head" > "$SB/bullets.md"
check "bulleted steps, recommend + because" "$(a101_plan_kernel_missing "$SB/bullets.md")" ""
printf '%s\n## Project plan\n\nThe call: replay first. Why: thin data.\n\n1. get the facts\n2. replay\n\n## Later\n1. a\n2. b\n3. c\n' "$head" > "$SB/two.md"
check "two steps fail; a later section's list does not count" "$(a101_plan_kernel_missing "$SB/two.md")" "steps"
printf '%s\n## Project plan\n\nSome thoughts on pricing.\n\n1. a\n2. b\n3. c\n' "$head" > "$SB/nocall.md"
check "no call, no why" "$(a101_plan_kernel_missing "$SB/nocall.md")" "call why"
printf '%s' "$head" > "$SB/nosec.md"
check "no section" "$(a101_plan_kernel_missing "$SB/nosec.md")" "section"
check "missing file" "$(a101_plan_kernel_missing "$SB/none.md")" "file"
echo "m3-plan-kernel: $pass passed, $fail failed"
[[ $fail -eq 0 ]]
