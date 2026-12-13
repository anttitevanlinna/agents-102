#!/usr/bin/env bash
# chain-agents-101.sh — arrange, then drive an Agents 101 case through its
# requested module in one growing training dir (fresh session per module).
#
# PURPOSE (read this): the assertions are the floor, not the point. This chain
# exists to surface SUBTLE AND LARGE PROBLEMS in the prompts and the student
# experience — surprises, mismatches, and broken prompt PROGRESSIONS (where one
# prompt's output doesn't cleanly feed the next, or a prompt assumes state the
# prior turn never produced). Every per-turn prompt + transcript is kept under
# out/. After a green-or-red run, read the transcripts against the prompt
# sequence and log findings in a101-runner-findings.md.
#
# The Nordveil case covers all eight modules, including a synthetic M7
# recipient and a held-back M8 peer room. Other cases may deliberately stop
# earlier. The chain runs LIVE end to end so each module builds on real on-disk
# output — no entry-state seeding, because the cross-module handoff seams are
# exactly what this runner exists to catch. Default --to stays m2 (the validated
# floor); pass --to m3, m4a, m4b, m5, m6, m7, or m8 to extend the live run.
#
# Resume: a --from past prework reads the prior module's state from the chain
# that ran it (--chain-dir) and checks it was THIS training dir; it never
# arranges, because arranging moves the dir's prior modules to a backup.
#
# Usage: chain-agents-101.sh [--case nordveil|finnish-psychologist|harbor-rooks]
#          [--from prework|m1|m2|m3|m4a|m4b|m5|m6|m7|m8|solo] [--to ...]
#          [--runtime cli|codex-cli|copilot-cli] [--chain-dir DIR]
#          [--no-arrange | --arrange] [--cwd DIR] [--material DIR]
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/lib/a101-case.sh"

sut_cwd="$HOME/Documents/agents-101-runner"
material_dir="$HOME/Documents/agents-101-runner-material"
from="prework"; to="m2"; do_arrange=""; runtime="cli"
chain_dir_arg=""
case_name="nordveil"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --from) from="$2"; shift 2 ;;
    --chain-dir) chain_dir_arg="$2"; shift 2 ;;
    --to) to="$2"; shift 2 ;;
    --no-arrange) do_arrange=0; shift ;;
    --arrange) do_arrange=1; shift ;;
    --cwd) sut_cwd="$2"; shift 2 ;;
    --material) material_dir="$2"; shift 2 ;;
    --runtime) runtime="$2"; shift 2 ;;
    --case) case_name="$2"; shift 2 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done
[[ "$from" == solo ]] && to=solo        # solo is the open edition's last module
a101_load_case "$HERE" "$case_name"
case "$runtime" in
  cli|codex-cli|copilot-cli) ;;
  *) echo "unknown Agents 101 runner runtime: $runtime (expected cli, codex-cli, or copilot-cli)" >&2; exit 2 ;;
esac
a101_case_supports_module "$to" || {
  echo "Agents 101 case '$A101_CASE' supports through $A101_MAX_MODULE, not $to" >&2
  exit 2
}

# Two editions share prework..m6. The team edition adds m7 and m8; the open
# (self-study) edition ends on the solo module instead.
modules=(prework m1 m2 m3 m4a m4b m5 m6 m7 m8)
if [[ "$from" == solo || "$to" == solo ]]; then
  [[ "$from" == m7 || "$from" == m8 || "$to" == m7 || "$to" == m8 ]] && {
    echo "[chain] solo is the open edition's last module; m7/m8 are the team edition — pick one edition" >&2; exit 2; }
  modules=(prework m1 m2 m3 m4a m4b m5 m6 solo)
fi
in_range=0
selected=()
for m in "${modules[@]}"; do
  [[ "$m" == "$from" ]] && in_range=1
  [[ $in_range -eq 1 ]] && selected+=("$m")
  [[ "$m" == "$to" ]] && break
done
[[ ${#selected[@]} -gt 0 ]] || { echo "empty module range ($from..$to)" >&2; exit 2; }

prior=""                                # the module $from builds on
for m in "${modules[@]}"; do [[ "$m" == "$from" ]] && break; prior="$m"; done
if [[ -z "$do_arrange" ]]; then [[ -z "$prior" ]] && do_arrange=1 || do_arrange=0; fi
if [[ -n "$prior" && $do_arrange -eq 1 ]]; then
  echo "[chain] --arrange with --from $from would move $prior's work out of $sut_cwd — start at prework to arrange" >&2; exit 2
fi

source "$HERE/lib/chain.sh"
chain_init "$HERE/out" "$chain_dir_arg" >/dev/null || exit 2
echo "[chain] chain dir: $CLAUDE_RUNNER_CHAIN_DIR  (resume with --chain-dir this)"

if [[ -n "$prior" ]]; then               # declared prior state, or stop
  st="$(chain_require_prior "a101-$prior" "$from" "$sut_cwd" "$HERE/out")" || exit 1
  echo "[chain] resuming on $prior state: $st"
fi
if [[ "$runtime" == cli ]]; then
  source "$HERE/lib/tmux.sh"
  claude_cli_preflight "${CLAUDE_CMD:-claude --model sonnet --permission-mode auto}" || exit 2
fi
if [[ $do_arrange -eq 1 ]]; then
  echo "[chain] arranging…"
  "$HERE/arrange-agents-101.sh" --case "$A101_CASE" --cwd "$sut_cwd" --material "$material_dir"
fi

for m in "${selected[@]}"; do
  echo "==================== [chain] module $m ===================="
  if ! "$HERE/run-a101.sh" --case "$A101_CASE" --module "$m" --runtime "$runtime" --cwd "$sut_cwd" --material "$material_dir"; then
    echo "[chain] STOP: module $m failed. Training dir left as-is for inspection: $sut_cwd" >&2
    exit 1
  fi
done

echo "[chain] PASS slice: ${selected[*]} — training dir: $sut_cwd"
echo "[chain] now read transcripts under out/ for prompt/progression findings → a101-runner-findings.md"
