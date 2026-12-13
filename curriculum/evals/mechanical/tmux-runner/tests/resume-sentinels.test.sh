#!/usr/bin/env bash
# --from-turn N starts a fresh sentinel dir, and the Stop hook numbers each
# reply by counting turn-*.done files. Without seeding, the first resumed reply
# lands as turn-1.done while the runner waits for turn-N.done (Mac run
# 2026-12-13, M3 resumed at turn 8: markers added by hand).
# Run: bash tests/resume-sentinels.test.sh
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/chain.sh"
set +e
pass=0 fail=0
ok(){ pass=$((pass+1)); echo "  ok   - $1"; }
bad(){ fail=$((fail+1)); echo "  FAIL - $1" >&2; }
SB="$(mktemp -d)"; trap 'rm -rf "$SB"' EXIT
mkdir -p "$SB/resume" "$SB/fresh"
seed_resume_sentinels "$SB/resume" 8
CLAUDE_RUNNER_SENTINEL_DIR="$SB/resume" bash "$HERE/../hooks/stop-sentinel.sh"
[[ -f "$SB/resume/turn-8.done" && ! -f "$SB/resume/turn-9.done" ]] && ok "first reply after --from-turn 8 lands as turn-8.done" || bad "resume: $(ls "$SB/resume" | tr '\n' ' ')"
seed_resume_sentinels "$SB/fresh" 1
CLAUDE_RUNNER_SENTINEL_DIR="$SB/fresh" bash "$HERE/../hooks/stop-sentinel.sh"
[[ "$(ls "$SB/fresh")" == "turn-1.done" ]] && ok "a fresh run seeds nothing" || bad "fresh: $(ls "$SB/fresh" | tr '\n' ' ')"
grep -q 'seed_resume_sentinels "$sentinel_dir" "$from_turn"' "$HERE/../run-a101.sh" && ok "run-a101.sh seeds before the transport opens" || bad "run-a101.sh does not seed"
echo "resume-sentinels: $pass passed, $fail failed"
[[ $fail -eq 0 ]]
