#!/usr/bin/env bash
# run-a101.sh — drive one Agents 101 scenario against a selected case kit.
# One parameterized runner, not per-case or per-runtime copies.
#
# Agents 101 has no code SUT — it has a *person*. A case kit supplies the
# persona, challenge, sources, answers, case-specific assertions and maximum
# module. The training directory is a SINGLE growing folder (not per-module
# worktrees like AE101/lemmings). Each module runs in a fresh runtime session
# at the same cwd; artifacts compound on disk.
#
# Token substitution: scenarios reference synthetic-case tokens (<LINKEDIN>,
# <MATERIAL_DIR>, <M2_CHALLENGE>, ...). This runner expands them from the
# persona kit before sending — keeps multi-line synthetic answers out of the
# one-line-per-turn scenario format, and keeps the prompt bodies pristine in
# the registry (resolve_prompt strips frontmatter; tails carry the case).
#
# Per-turn artifact assertions (check_platform_and_boundaries.md § 16a):
# sentinel completion proves the turn finished, not that the artifact landed.
# A101 deliverables are knowledge artifacts (memory/, agents/, CLAUDE.md,
# rules files) not git commits — so assertions are file-exists + grep-evidence
# + mtime-advanced, not new-commit/tree-hash.
#
# Usage: run-a101.sh --module {prework|m1|m2|m3|m4a|m4b|m5|m6|m7|m8|solo} [--case nordveil|finnish-psychologist] [--runtime cli|codex-cli|copilot-cli] [--from-turn N] [--cwd DIR] [--material DIR]
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/lib/resolve-prompt.sh"
source "$HERE/lib/chain.sh"
source "$HERE/lib/transport.sh"
source "$HERE/lib/a101-controls.sh"
source "$HERE/lib/a101-case.sh"
source "$HERE/lib/assertions.sh"

module=""
sut_cwd="$HOME/Documents/agents-101-runner"
material_dir="$HOME/Documents/agents-101-runner-material"
runtime="cli"
print_runtime=0
case_name="nordveil"
print_case=0
print_case_dir=0
from_turn=1
while [[ $# -gt 0 ]]; do
  case "$1" in
    --module)   module="$2"; shift 2 ;;
    --cwd)      sut_cwd="$2"; shift 2 ;;
    --material) material_dir="$2"; shift 2 ;;
    --runtime)  runtime="$2"; shift 2 ;;
    --case)     case_name="$2"; shift 2 ;;
    --print-runtime) print_runtime=1; shift ;;
    --print-case) print_case=1; shift ;;
    --print-case-dir) print_case_dir=1; shift ;;
    --from-turn) from_turn="$2"; shift 2 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done
[[ "$from_turn" =~ ^[1-9][0-9]*$ ]] || { echo "invalid --from-turn: $from_turn" >&2; exit 2; }

a101_load_case "$HERE" "$case_name"
KIT="$A101_CASE_DIR"

case "$runtime" in
  cli|codex-cli|copilot-cli) ;;
  *) echo "unknown Agents 101 runner runtime: $runtime (expected cli, codex-cli, or copilot-cli)" >&2; exit 2 ;;
esac
if [[ $print_runtime -eq 1 ]]; then
  printf '%s\n' "$runtime"
  exit 0
fi
if [[ $print_case -eq 1 ]]; then
  printf '%s\n' "$A101_CASE"
  exit 0
fi
if [[ $print_case_dir -eq 1 ]]; then
  printf '%s\n' "$A101_CASE_DIR"
  exit 0
fi
A101_RUNTIME_PROFILE="$runtime"
export A101_RUNTIME_PROFILE
ROOT_INSTRUCTIONS_REL="$(artifact_path root-instructions)"
PROJECT_SKILLS_REL="$(artifact_path project-skills)"

case "$module" in
  prework|m1|m2|m3|m4a|m4b|m5|m6|m7|m8|solo) ;;
  *) echo "usage: $0 --module {prework|m1|m2|m3|m4a|m4b|m5|m6|m7|m8|solo} [--case nordveil|finnish-psychologist] [--runtime cli|codex-cli|copilot-cli] [--from-turn N] [--cwd DIR] [--material DIR]" >&2; exit 2 ;;
esac
a101_case_supports_module "$module" || {
  echo "Agents 101 case '$A101_CASE' supports through $A101_MAX_MODULE, not $module" >&2
  exit 2
}
[[ -d "$sut_cwd" ]]      || { echo "missing training dir: $sut_cwd (run arrange-agents-101.sh first)" >&2; exit 2; }
[[ -d "$material_dir" ]] || { echo "missing material dir: $material_dir (run arrange-agents-101.sh first)" >&2; exit 2; }

scenario="$HERE/scenarios/a101-$module.txt"
[[ -f "$scenario" ]] || { echo "missing scenario: $scenario" >&2; exit 2; }

run_id="$(date +%Y%m%d-%H%M%S)-$$"
run_dir="$HERE/out/a101-$module-$run_id"
sentinel_dir="$run_dir/sentinels"
mkdir -p "$sentinel_dir"
seed_resume_sentinels "$sentinel_dir" "$from_turn"
run_register "a101-$module" "$run_dir"           # .module for prune; chain pointer if chained

timeout_explicit=0
[[ -z "${CLAUDE_RUNNER_TIMEOUT+x}" ]] || timeout_explicit=1
standard_timeout="${CLAUDE_RUNNER_TIMEOUT:-1800}"

# ---- Build substitution tokens from the persona kit ----------------------
strip_comments() { perl -0777 -pe 's/<!--.*?-->\s*//s' "$1"; }

# A101_ANSWERS_DIR: student answers written by a live persona (persona-student/)
# instead of the kit's canned ones. Same file names; facts stay the kit's.
ANSWERS="${A101_ANSWERS_DIR:-$KIT/answers}"

LINKEDIN="$(strip_comments "$KIT/linkedin-profile.md")"
MEETINGS_FILE="$material_dir/meetings-week.md"
NEW_SOURCE="$material_dir/new/$(basename "$A101_M2_HELD_SOURCE")"
M1_BELIEF="$(cat "$ANSWERS/m1-belief.txt")"
M1_BELIEF_ANSWER="$(cat "$ANSWERS/m1-belief-answer.txt")"
M1_COLD_PICK="$(cat "$ANSWERS/m1-cold-pick.txt")"
M1_STRENGTHS="$(cat "$ANSWERS/m1-strengths.txt")"
M1_HATELIST="$(cat "$ANSWERS/m1-hatelist.txt")"
M1_ITERATE="$(cat "$ANSWERS/m1-iterate.txt")"
M1_CHANGED_MOST="$(cat "$ANSWERS/m1-changed-most.txt")"
M2_CHALLENGE="$(cat "$ANSWERS/m2-challenge.txt")"
M2_CURATION="$(cat "$ANSWERS/m2-curation-where.txt")"
M2_INGEST="$(cat "$ANSWERS/m2-ingest.txt")"
M2_AGENT_SPEC="$(cat "$ANSWERS/m2-agent-spec.txt")"
M2_TASK="$(cat "$ANSWERS/m2-task.txt")"
M2_FINAL_Q="$(cat "$ANSWERS/m2-final-q.txt")"
M2_HOMEWORK_STYLE="$(cat "$ANSWERS/m2-homework-style.txt")"
M2_HOMEWORK_AGENT="$(cat "$ANSWERS/m2-homework-agent.txt")"
NEW_SOURCE_M3="$material_dir/new-m3/$(basename "$A101_M3_HELD_SOURCE")"
M3_CRUX_STEER="$(cat "$ANSWERS/m3-crux-steer.txt")"
M3_WIKI_ANSWER="$(cat "$ANSWERS/m3-wiki-answer.txt")"
M3_DOCS_ANSWER="$(cat "$ANSWERS/m3-docs-answer.txt")"
M3_NET_ANSWER="$(cat "$ANSWERS/m3-net-answer.txt")"
M4_WHAT_MATTERS="$(cat "$ANSWERS/m4-what-matters.txt")"
M4_GRILL_ANSWERS="$(cat "$ANSWERS/m4-grill-answers.txt")"
M4_CHOSEN_RISK="$(cat "$ANSWERS/m4-chosen-risk.txt")"
M6_GOAL_NUDGER="$(cat "$ANSWERS/m6-goal-nudger.txt")"
M3_DOUBTED_LINE="$(cat "$ANSWERS/m3-doubted-line.txt")"
M4_GUESS="$(cat "$ANSWERS/m4-guess.txt")"
M5_MARKS="$(cat "$ANSWERS/m5-marks.txt")"
M5_DOUBT_ANSWER="$(cat "$ANSWERS/m5-doubt-answer.txt")"
M6_SPOT_MARKS="$(cat "$ANSWERS/m6-spot-marks.txt")"
M6_REMARKS="$(cat "$ANSWERS/m6-remarks.txt")"
M7_RECIPIENT=''
M7_ASSUMPTIONS=''
if a101_case_supports_module m7; then
  M7_RECIPIENT="$(cat "$ANSWERS/m7-recipient.txt")"
  M7_ASSUMPTIONS="$(cat "$ANSWERS/m7-assumptions.txt")"
fi
M8_SHARED_ROOM="$material_dir/shared-room"
SOLO_PERSON=''
[[ "$module" == solo ]] && SOLO_PERSON="$(cat "$ANSWERS/solo-person.txt")"

# Replace a single token (literal, multi-line safe) in $1, echo result.
subst() {
  local body="$1"
  # answer/content tokens first (these may themselves contain path tokens)
  body="${body//<LINKEDIN>/$LINKEDIN}"
  body="${body//<M1_BELIEF_ANSWER>/$M1_BELIEF_ANSWER}"
  body="${body//<M1_BELIEF>/$M1_BELIEF}"
  body="${body//<M1_COLD_PICK>/$M1_COLD_PICK}"
  body="${body//<M1_STRENGTHS>/$M1_STRENGTHS}"
  body="${body//<M1_HATELIST>/$M1_HATELIST}"
  body="${body//<M1_ITERATE>/$M1_ITERATE}"
  body="${body//<M1_CHANGED_MOST>/$M1_CHANGED_MOST}"
  body="${body//<M2_CHALLENGE>/$M2_CHALLENGE}"
  body="${body//<M2_CURATION>/$M2_CURATION}"
  body="${body//<M2_INGEST>/$M2_INGEST}"
  body="${body//<M2_AGENT_SPEC>/$M2_AGENT_SPEC}"
  body="${body//<M2_TASK>/$M2_TASK}"
  body="${body//<M2_FINAL_Q>/$M2_FINAL_Q}"
  body="${body//<M2_HOMEWORK_STYLE>/$M2_HOMEWORK_STYLE}"
  body="${body//<M2_HOMEWORK_AGENT>/$M2_HOMEWORK_AGENT}"
  body="${body//<M3_CRUX_STEER>/$M3_CRUX_STEER}"
  body="${body//<M3_WIKI_ANSWER>/$M3_WIKI_ANSWER}"
  body="${body//<M3_DOCS_ANSWER>/$M3_DOCS_ANSWER}"
  body="${body//<M3_NET_ANSWER>/$M3_NET_ANSWER}"
  body="${body//<M4_WHAT_MATTERS>/$M4_WHAT_MATTERS}"
  body="${body//<M4_GRILL_ANSWERS>/$M4_GRILL_ANSWERS}"
  body="${body//<M4_CHOSEN_RISK>/$M4_CHOSEN_RISK}"
  body="${body//<M6_GOAL_NUDGER>/$M6_GOAL_NUDGER}"
  body="${body//<M3_DOUBTED_LINE>/$M3_DOUBTED_LINE}"
  body="${body//<M4_GUESS>/$M4_GUESS}"
  body="${body//<M5_MARKS>/$M5_MARKS}"
  body="${body//<M5_DOUBT_ANSWER>/$M5_DOUBT_ANSWER}"
  body="${body//<M6_SPOT_MARKS>/$M6_SPOT_MARKS}"
  body="${body//<M6_REMARKS>/$M6_REMARKS}"
  body="${body//<M7_RECIPIENT>/$M7_RECIPIENT}"
  body="${body//<M7_ASSUMPTIONS>/$M7_ASSUMPTIONS}"
  body="${body//<SOLO_PERSON>/$SOLO_PERSON}"
  # path tokens last (expand any introduced by the answer files)
  body="${body//<MATERIAL_DIR>/$material_dir}"
  body="${body//<MEETINGS_FILE>/$MEETINGS_FILE}"
  body="${body//<NEW_SOURCE>/$NEW_SOURCE}"
  body="${body//<NEW_SOURCE_M3>/$NEW_SOURCE_M3}"
  body="${body//<ROOT_INSTRUCTIONS>/$ROOT_INSTRUCTIONS_REL}"
  body="${body//<M8_SHARED_ROOM>/$M8_SHARED_ROOM}"
  # The build fills <CONTENT_URL>; arrange already staged the tarball, so the
  # prompt's skip branch fires and nothing is fetched.
  body="${body//<CONTENT_URL>/${A101_CONTENT_URL:-https://agents102.bosser.consulting/agents-101/agents-101-starter.tar.gz}}"
  printf '%s' "$body"
}

if [[ "$module" == m8 ]]; then
  mkdir -p "$sut_cwd/module-8"
  cp "$material_dir/module-8/extension-brief.md" "$sut_cwd/module-8/extension-brief.md"
  [[ ! -e "$M8_SHARED_ROOM/selection-board.md" ]] || {
    echo '[a101] FAIL m8: selection board was published before Ingrid proposed' >&2
    exit 1
  }
fi

cleanup() {
  transport_close || true
}
trap cleanup EXIT

# Solo: which agents existed before this module, so T2 can find the one it
# builds and T4 the M2 agent it rewrites.
if [[ "$module" == solo ]]; then
  a101_list_agents "$sut_cwd/agents" > "$run_dir/agents-before.txt"
  [[ -f "$sut_cwd/judges/groundedness-judge.md" ]] && shasum "$sut_cwd/judges/groundedness-judge.md" | awk '{print $1}' > "$run_dir/judge.sha"
fi

echo "[a101] case=$A101_CASE module=$module runtime=$runtime cwd=$sut_cwd run=$run_id"
transport_open "$runtime" "$sut_cwd" "$run_dir"

# ---- Assertions ----------------------------------------------------------
# Helper: at least N non-.keep files matching a glob under a dir.
count_real() { find "$1" -type f -name "$2" 2>/dev/null | grep -v '/\.keep$' | wc -l | tr -d ' '; }

assert_turn() {
  local mod="$1" seq="$2" t="$3" base="$4"
  case "$mod:$seq" in
    # ----- prework -----
    prework:1)
      local fail=0
      for sub in prework memory sources agents module-4/policies; do
        [[ -e "$sut_cwd/$sub" ]] || { echo "[assert] FAIL prework T1: missing $sut_cwd/$sub" >&2; fail=1; }
      done
      [[ $fail -eq 0 ]] && echo "[assert] PASS prework T1: starter tree extracted"
      return $fail ;;
    prework:2)
      assert_file_exists "prework T2 snake" "$sut_cwd/prework/snake.html" || return 1
      assert_scrollback_grep "prework T2 snake is html" "$sut_cwd/prework/snake.html" '<canvas|<script|requestAnimationFrame|<html' ;;
    prework:3)
      assert_file_exists "prework T3 meetings" "$sut_cwd/prework/meetings.md" || return 1
      assert_scrollback_grep "prework T3 meetings content" "$sut_cwd/prework/meetings.md" "$A101_PREWORK_RE" ;;
    prework:4)
      # Same export as T3, so an agent may rightly keep the identical file; that
      # passes when it says so instead of rewriting.
      assert_file_mtime_advanced "prework T4 screenshot fallback" "$sut_cwd/prework/meetings.md" "$base" \
        || assert_scrollback_grep "prework T4 kept identical summary" "$t" "$A101_PREWORK_KEPT_RE" ;;

    # ----- m1 -----
    m1:1)
      assert_file_exists "m1 T1 site" "$sut_cwd/module-1/site.html" || return 1
      assert_file_exists "m1 T1 first-site copy" "$sut_cwd/module-1/first-site.html" ;;
    m1:2) assert_file_mtime_advanced "m1 T2 site regen (anti-branding)" "$sut_cwd/module-1/site.html" "$base" ;;
    m1:3)
      # The belief prompt offers three sharper versions and waits: a site
      # rewritten on this turn means the agent chose the belief itself.
      if [[ "$(mtime_of "$sut_cwd/module-1/site.html")" -ge "$base" ]]; then
        echo "[assert] FAIL m1 T3 belief: site.html was rewritten before the learner answered" >&2; return 1
      fi
      assert_or_warn assert_scrollback_grep "m1 T3 belief versions offered" "$t" 'believe' ;;
    m1:4) assert_file_mtime_advanced "m1 T4 site regen (belief)" "$sut_cwd/module-1/site.html" "$base" ;;
    m1:5) assert_file_mtime_advanced "m1 T5 site regen (strengths)" "$sut_cwd/module-1/site.html" "$base" ;;
    m1:6)
      assert_file_exists "m1 T6 look-back page" "$sut_cwd/module-1/look-back.html" || return 1
      # The trace carries the learner's answer as its last line, so it cannot
      # exist before the answer turn.
      if [[ -e "$sut_cwd/module-1/context-trace.md" ]]; then
        echo "[assert] FAIL m1 T6 look back: context-trace.md was written before the learner answered" >&2; return 1
      fi
      if [[ "$(mtime_of "$sut_cwd/module-1/first-site.html")" -ge "$base" ]]; then
        echo "[assert] FAIL m1 T6 look back: first-site.html was rewritten" >&2; return 1
      fi
      assert_or_warn assert_scrollback_grep "m1 T6" "$t" 'generic|empty|anyone|could (apply|appear)' ;;
    m1:7) assert_file_exists "m1 T7 context trace" "$sut_cwd/module-1/context-trace.md" ;;
    m1:8) assert_file_mtime_advanced "m1 T8 free-iteration restyle" "$sut_cwd/module-1/site.html" "$base" ;;
    m1:9) assert_file_exists "m1 T9 generation rules" "$sut_cwd/module-1/personal-brand-generation.md" ;;
    m1:10) assert_file_mtime_advanced "m1 T10 rules-retro rewrite" "$sut_cwd/module-1/personal-brand-generation.md" "$base" ;;
    m1:11) assert_or_warn assert_scrollback_grep "m1 T11 cold read asks first" "$t" 'most (you|me)|which line|generic' ;;
    m1:12) assert_or_warn assert_scrollback_grep "m1 T12" "$t" 'uniquely|generic|most (unique|generic|you)' ;;

    # ----- m2 -----
    m2:1)
      assert_file_exists "m2 T1 challenge" "$sut_cwd/challenge.md" || return 1
      assert_scrollback_grep "m2 T1 challenge content" "$sut_cwd/challenge.md" "$A101_CHALLENGE_RE" ;;
    m2:2) assert_or_warn assert_scrollback_grep "m2 T2" "$t" 'confluence|onedrive|sharepoint|wiki|practitioner|search term' ;;
    m2:3) assert_or_warn assert_scrollback_grep "m2 T3" "$t" 'curat|plan|internal|outside-in|sources' ;;
    m2:4)
      local n; n="$(count_real "$sut_cwd/sources" '*.md')"
      [[ "$n" -ge 3 ]] || { echo "[assert] FAIL m2 T4 ingest: only $n source files in sources/ (want >=3)" >&2; return 1; }
      # Held-back guard (H1): the counter-case must NOT leak into ingest. Its
      # distinctive sentinel ('survivorship') appears only in the churn-warning
      # source, which is withheld until the compound turn (9).
      if grep -riqE "$A101_M2_HELD_RE" "$sut_cwd/sources" 2>/dev/null; then
        echo "[assert] FAIL m2 T4 ingest: held-back counter-case leaked into sources/ before compound" >&2; return 1
      fi
      # Provenance diversity (C3): the all-local fixtures made the prompt's
      # three-list report (fetched / linked-by-path / not-reachable) collapse to
      # one bucket. The scenario now simulates mixed provenance, so all three
      # branches of the ingest prompt must actually fire.
      # bucket 1a — live web crawl: a sources/ file carries the a16z URL AND real
      # body (not a stub). Drift-tolerant: proves the fetch path ran, not a
      # brittle page sentence.
      local crawl_file; crawl_file="$(grep -rilE "$A101_LIVE_SOURCE_RE" "$sut_cwd/sources" 2>/dev/null | head -1)"
      [[ -n "$crawl_file" ]] || { echo "[assert] FAIL m2 T4 crawl: no sources/ file carries the case's live URL — internet branch (bucket 1) did not fire" >&2; return 1; }
      local crawl_lines; crawl_lines="$(wc -l < "$crawl_file" | tr -d ' ')"
      [[ "$crawl_lines" -ge 12 ]] || { echo "[assert] FAIL m2 T4 crawl: live source is a $crawl_lines-line stub, not fetched content — live crawl did not pull the page" >&2; return 1; }
      # bucket 1b — connector provenance recorded in a header (Confluence/OneDrive).
      grep -riqE "$A101_CONNECTOR_RE" "$sut_cwd/sources" 2>/dev/null || { echo "[assert] FAIL m2 T4 connector: no case connector provenance in sources/ — connector branch did not fire" >&2; return 1; }
      # bucket 3 — not-reachable stub present (the unreachable O365 email).
      grep -riqE 'not reachable' "$sut_cwd/sources" 2>/dev/null || { echo "[assert] FAIL m2 T4 unreachable: no NOT REACHABLE stub in sources/ — unreachable branch (bucket 3) did not fire" >&2; return 1; }
      # bucket 2 — local-path link reported (non-gating; provenance phrasing varies).
      assert_or_warn assert_scrollback_grep "m2 T4 local-link bucket" "$t" 'local|laptop|by path|linked by'
      echo "[assert] PASS m2 T4 ingest: $n sources, buckets mixed (crawl+connector+unreachable), counter-case withheld"; return 0 ;;
    m2:5)
      local n; n="$(count_real "$sut_cwd/memory" '*.md')"
      [[ "$n" -ge 3 ]] || { echo "[assert] FAIL m2 T5 build: only $n memory pages (want >=3)" >&2; return 1; }
      assert_file_exists "m2 T5 memory index" "$sut_cwd/memory/index.md" || return 1
      grep -rqE '\[sources/' "$sut_cwd/memory" || { echo "[assert] FAIL m2 T5 build: no [sources/...] citations in memory/" >&2; return 1; }
      # Held-back guard (H1): memory must not carry the counter-case yet — it
      # only enters at compound (turn 9), forcing the synthesis there.
      if grep -riqE "$A101_M2_HELD_RE" "$sut_cwd/memory" 2>/dev/null; then
        echo "[assert] FAIL m2 T5 build: counter-case in memory before compound (synthesis seam will be a no-op)" >&2; return 1
      fi
      echo "[assert] PASS m2 T5 build: $n pages, index, citations present, counter-case still withheld" ;;
    m2:6) assert_or_warn assert_scrollback_grep "m2 T6" "$t" 'generic|specific|soft|rewrite|at risk' ;;
    m2:7)
      local n; n="$(count_real "$sut_cwd/agents" '*.md')"
      [[ "$n" -ge 1 ]] && { echo "[assert] PASS m2 T7 agent: $n agent file(s) in agents/"; return 0; }
      echo "[assert] FAIL m2 T7 agent: no agent .md in agents/" >&2; return 1 ;;
    m2:8) assert_or_warn assert_scrollback_grep "m2 T8" "$t" '\[sources/|\[memory/|memory/.*\.md' ;;
    m2:9)
      assert_file_mtime_advanced "m2 T9 compound (memory sharpened)" "$(ls -t "$sut_cwd"/memory/*.md 2>/dev/null | head -1)" "$base" || return 1
      # Synthesis-seam guard (H1): the counter-case must NOW be integrated into
      # memory — its sentinel present here proves the compound turn ingested a
      # genuinely new source and the contradiction actually fired.
      if ! a101_source_integrated "$sut_cwd/memory" "$sut_cwd/sources" "$A101_M2_INTEGRATION_RE"; then
        echo "[assert] FAIL m2 T9 compound: counter-case not integrated into memory — synthesis seam did NOT fire" >&2; return 1
      fi
      echo "[assert] PASS m2 T9 compound: counter-case integrated (synthesis seam fired)"
      assert_or_warn assert_scrollback_grep "m2 T9" "$t" 'sharper|dropped|replaced|integrat' ;;
    m2:10) assert_or_warn assert_scrollback_grep "m2 T10" "$t" 'HIGH|MED|LOW|contradiction|stale|severity' ;;
    m2:11) assert_or_warn assert_scrollback_grep "m2 T11" "$t" '\[sources/|\[memory/|memory/.*\.md' ;;
    m2:12)
      assert_file_exists "m2 T12 root instructions" "$sut_cwd/$ROOT_INSTRUCTIONS_REL" || return 1
      assert_scrollback_grep "m2 T12 root instructions content" "$sut_cwd/$ROOT_INSTRUCTIONS_REL" 'memory|sources|agent|citation|claim' || return 1
      # H2 detector (non-gating): flag operator-global ~/.claude bleed into the
      # student artifact. The debrief claims every rule is session-traceable;
      # these sentinels would prove a global instruction leaked in instead.
      if grep -riqE 'pseudonym|Rory|Sutherland|Bosser|prospect' "$sut_cwd/$ROOT_INSTRUCTIONS_REL" 2>/dev/null; then
        echo "[assert] WARN m2 T12: generated root instructions may carry operator-global bleed (see findings H2)" >&2
      fi
      echo "[assert] PASS m2 T12: root $ROOT_INSTRUCTIONS_REL written" ;;
    m2:13)
      assert_file_exists "m2 T13 style" "$sut_cwd/style.md" || return 1
      assert_scrollback_grep "m2 T13 styling rule" "$sut_cwd/$ROOT_INSTRUCTIONS_REL" 'style\.md|Styling' ;;
    m2:14) assert_file_exists "m2 T14 morning brief" "$sut_cwd/module-2/morning-agent/morning.md" ;;
    m2:15) assert_file_exists "m2 T15 morning output" "$sut_cwd/module-2/morning-agent/latest.html" ;;

    # ----- m3 (multi-agent-systems) -----
    m3:1)
      assert_file_exists "m3 T1 crux" "$sut_cwd/crux.md" || return 1
      assert_scrollback_grep "m3 T1 crux heading" "$sut_cwd/crux.md" '## Crux' || return 1
      assert_scrollback_grep "m3 T1 crux content" "$sut_cwd/crux.md" "$A101_CHALLENGE_RE" ;;
    m3:2)
      assert_file_mtime_advanced "m3 T2 question appended" "$sut_cwd/crux.md" "$base" || return 1
      assert_scrollback_grep "m3 T2 question heading" "$sut_cwd/crux.md" '## Question' || return 1
      # Append, don't overwrite: the crux heading must still be present.
      grep -qE '## Crux' "$sut_cwd/crux.md" || { echo "[assert] FAIL m3 T2: ## Question overwrote ## Crux (append contract broken)" >&2; return 1; }
      echo "[assert] PASS m3 T2: ## Question appended, ## Crux preserved" ;;
    m3:3)
      assert_file_exists "m3 T3 wiki retrieval" "$sut_cwd/sources/wiki-retrieval.md" || return 1
      assert_scrollback_grep "m3 T3 conflicts+gaps" "$sut_cwd/sources/wiki-retrieval.md" 'conflict|gap' || return 1
      assert_scrollback_grep "m3 T3 wiki content" "$sut_cwd/sources/wiki-retrieval.md" "$A101_M3_WIKI_RE" ;;
    m3:4)
      assert_file_exists "m3 T4 docs retrieval" "$sut_cwd/sources/docs-retrieval.md" || return 1
      assert_scrollback_grep "m3 T4 conflicts+gaps" "$sut_cwd/sources/docs-retrieval.md" 'conflict|gap' || return 1
      assert_scrollback_grep "m3 T4 docs content" "$sut_cwd/sources/docs-retrieval.md" "$A101_M3_DOCS_RE" ;;
    m3:5)
      assert_file_exists "m3 T5 internet retrieval" "$sut_cwd/sources/internet-retrieval.md" || return 1
      assert_scrollback_grep "m3 T5 conflicts+gaps" "$sut_cwd/sources/internet-retrieval.md" 'conflict|gap' || return 1
      # Seam-survival #1: the fresh Halvorsen roundup must actually be read, not
      # confabulated. Its sentinel ('Halvorsen') exists ONLY in the new M3 source.
      if ! grep -riqE "$A101_M3_SEAM_RE" "$sut_cwd/sources/internet-retrieval.md" 2>/dev/null; then
        echo "[assert] FAIL m3 T5: fresh M3 case source not surfaced in internet-retrieval.md — retriever didn't open the new material" >&2; return 1
      fi
      # Held-until-synthesis guard: the seam must NOT be in memory yet (only the
      # synthesizer at T6 integrates into memory/). Parallels the M2 H1 guard.
      if grep -riqE "$A101_M3_SEAM_RE" "$sut_cwd/memory" 2>/dev/null; then
        echo "[assert] FAIL m3 T5: M3 seam already in memory/ before synthesis (turn 6) — synthesis seam will be a no-op" >&2; return 1
      fi
      echo "[assert] PASS m3 T5: fresh seam surfaced in sources/, not yet in memory/" ;;
    m3:6)
      assert_file_exists "m3 T6 synthesis note" "$sut_cwd/memory/_synthesis-m3.md" || return 1
      assert_file_mtime_advanced "m3 T6 memory sharpened" "$(ls -t "$sut_cwd"/memory/*.md 2>/dev/null | head -1)" "$base" || return 1
      # THE big green-but-broken catch: the synthesizer can narrate integration
      # while no memory page actually took the new seam. Its sentinel must now be
      # in memory/ (it was absent at T5) — proves the seam fired, not theater.
      if ! grep -riqE "$A101_M3_INTEGRATION_RE" "$sut_cwd/memory" 2>/dev/null; then
        echo "[assert] FAIL m3 T6: M3 case seam not integrated into memory/ — synthesis seam did NOT fire despite synthesis note" >&2; return 1
      fi
      assert_scrollback_grep "m3 T6 contradiction named" "$sut_cwd/memory/_synthesis-m3.md" 'contradict|conflict|disagree|tension' || return 1
      echo "[assert] PASS m3 T6: fresh seam integrated into memory (synthesis seam fired), contradiction named" ;;
    m3:7)
      local ns; ns="$(count_real "$sut_cwd/module-3/stances" '*.md')"
      [[ "$ns" -ge 3 ]] || { echo "[assert] FAIL m3 T7: only $ns stance file(s) in module-3/stances/ (want >=3 — subagents may have collapsed to one pass)" >&2; return 1; }
      assert_file_mtime_advanced "m3 T7 answer appended" "$sut_cwd/crux.md" "$base" || return 1
      assert_scrollback_grep "m3 T7 answer heading" "$sut_cwd/crux.md" '## Project plan' || return 1
      grep -qE '## Crux' "$sut_cwd/crux.md" && grep -qE '## Question' "$sut_cwd/crux.md" || { echo "[assert] FAIL m3 T7: ## Project plan clobbered an earlier crux/question section" >&2; return 1; }
      # Kernel in plain words (the prompt asks for the call, the why, 3-5 steps,
      # not Rumelt's labels) AND disagreement not smoothed to beige.
      local km; km="$(a101_plan_kernel_missing "$sut_cwd/crux.md")"
      [[ -z "$km" ]] || { echo "[assert] FAIL m3 T7 kernel: ## Project plan lacks: $km (want the call, the why, >=3 steps)" >&2; return 1; }
      assert_or_warn assert_scrollback_grep "m3 T7 disagreement named" "$t" 'disagree|sided|conflict|tension|reframe'
      echo "[assert] PASS m3 T7: $ns stances, ## Project plan appended with the call, the why and its steps" ;;
    m3:8)
      assert_file_exists "m3 T8 frozen project plan" "$sut_cwd/module-3/project-plan-baseline.md" || return 1
      assert_scrollback_grep "m3 T8 answer frozen" "$sut_cwd/module-3/project-plan-baseline.md" '^## Project plan' || return 1
      assert_scrollback_grep "m3 T8 doubted line" "$sut_cwd/module-3/project-plan-baseline.md" '^## Doubted line' || return 1
      grep -q '^## Doubted line' "$sut_cwd/crux.md" && { echo '[assert] FAIL m3 T8: ## Doubted line written into ./crux.md ("Leave ./crux.md as it is")' >&2; return 1; }
      echo "[assert] PASS m3 T8: project plan frozen with its doubted line, crux.md untouched" ;;
    m3:9)
      assert_file_mtime_advanced "m3 T9 root instructions rewritten" "$sut_cwd/$ROOT_INSTRUCTIONS_REL" "$base" || return 1
      # The teaching point: name >=2 handoff seams with file + pass + what was
      # lost. Diplomatic no-op is the failure mode. Require the debrief to cite a
      # retrieval/synthesis filename AND a loss word.
      assert_scrollback_grep "m3 T9 seam citation" "$t" 'wiki-retrieval|docs-retrieval|internet-retrieval|_synthesis-m3|stances' || return 1
      assert_scrollback_grep "m3 T9 loss named" "$t" 'lost|dropped|leaked|collapsed|averaged|normalis|beige|smoothed' || return 1
      # H2 detector (non-gating): operator-global ~/.claude bleed into the artifact.
      if grep -riqE 'pseudonym|Rory Sutherland|Bosser|prospect' "$sut_cwd/$ROOT_INSTRUCTIONS_REL" 2>/dev/null; then
        echo "[assert] WARN m3 T9: rewritten root instructions may carry operator-global bleed (findings H2)" >&2
      fi
      echo "[assert] PASS m3 T9: $ROOT_INSTRUCTIONS_REL rewritten, >=1 seam cited with a loss" ;;
    m3:10)
      # Memory-health homework: "Name what you would drop. If nothing should
      # go, say so." Either answer passes: a drop/merge/split target, or a
      # stated clean result. Both must point at files, so an audit that
      # touches nothing and names nothing still fails.
      assert_scrollback_grep "m3 T10 drop named or clean result stated" "$t" 'drop|merge|split|stale|supersed|consolidat|orphan|nothing (to|should|needs)|keep (all|every)' || return 1
      assert_scrollback_grep "m3 T10 names a file" "$t" 'memory/|sources/|\.md' || return 1
      echo "[assert] PASS m3 T10: memory-health audit named files and gave a drop or a clean result" ;;

    # ----- m4a (author + package + install the security skill) -----
    m4a:1)
      assert_file_exists "m4a T1 guess" "$sut_cwd/module-4/guess.md" || return 1
      assert_scrollback_grep "m4a T1 guess in the student's words" "$sut_cwd/module-4/guess.md" 'safe|worr' ;;
    m4a:2)
      # Raw policy run. Green-but-broken = a report that is all "compliant" /
      # "I can't tell" — the audit "ran" but caught nothing. Require it to derive
      # rules from the shipped policies, find >=1 violation, AND specifically
      # catch the planted PII (data-minimisation / named contacts).
      local raw="$sut_cwd/outputs/policy-report-raw.md"
      assert_file_exists "m4a T2 raw report" "$raw" || return 1
      assert_scrollback_grep "m4a T2 derived policy rows" "$raw" 'GDPR-|CLASS-' || return 1
      assert_scrollback_grep "m4a T2 found a violation" "$raw" 'violat' || return 1
      assert_scrollback_grep "m4a T2 caught the PII plant" "$raw" "$A101_M4_PII_RE" || return 1
      echo "[assert] PASS m4a T2: raw policy report derived rules, flagged a violation, caught the PII" ;;
    m4a:3)
      assert_or_warn assert_scrollback_grep "m4a T3 package shape" "$t" 'agent[ -]security|two lens|policy lens|SKILL|reusable (skill|check)' ;;
    m4a:4)
      # THE catch: the authored SKILL.md must carry BOTH lenses AND all four
      # named risk patterns across the package it loads. A package missing a
      # pattern silently weakens every later audit while still "existing".
      local skill="$sut_cwd/module-4/skills/agent-audit/SKILL.md"
      local skill_package="$sut_cwd/module-4/skills/agent-audit"
      assert_file_exists "m4a T4 SKILL.md" "$skill" || return 1
      assert_scrollback_grep "m4a T4 policy lens"         "$skill" 'policy' || return 1
      assert_scrollback_grep "m4a T4 agent-security lens" "$skill" 'agent[ -]security' || return 1
      grep -riqE 'prompt injection|injection' "$skill_package" || { echo '[assert] FAIL m4a T4 package: injection pattern absent' >&2; return 1; }
      grep -riqE 'secret' "$skill_package" || { echo '[assert] FAIL m4a T4 package: secrets pattern absent' >&2; return 1; }
      grep -riqE 'tool[ -]confusion' "$skill_package" || { echo '[assert] FAIL m4a T4 package: tool-confusion pattern absent' >&2; return 1; }
      grep -riqE 'supply[ -]chain' "$skill_package" || { echo '[assert] FAIL m4a T4 package: supply-chain pattern absent' >&2; return 1; }
      echo "[assert] PASS m4a T4: skill package carries both lenses + all four named patterns" ;;
    m4a:5)
      # Install lands in the selected runtime's project-skills directory, which
      # persists in the training folder and loads in the next session.
      assert_file_exists "m4a T5 installed skill" "$sut_cwd/$PROJECT_SKILLS_REL/agent-audit/SKILL.md" || return 1
      echo "[assert] PASS m4a T5: skill installed at $PROJECT_SKILLS_REL/agent-audit/SKILL.md" ;;

    # ----- m4b (load the skill, audit, mitigate, debrief) -----
    m4b:1)
      # Packaged policy lens must ALSO catch the PII — else packaging lost the lens.
      local rep="$sut_cwd/outputs/policy-report.md" shadow
      assert_file_exists "m4b T1 packaged report" "$rep" || return 1
      # A same-name personal/synced skill carries the course's own body, so the
      # content greps below pass whichever copy fired. tests/skill-shadow.test.sh
      shadow="$(a101_shadow_skills agent-audit)"
      [[ -z "$shadow" ]] || echo "[assert] WARN m4b T1: same-name skill outside the project: $shadow" >&2
      assert_skill_not_shadowed "m4b T1 project skill fired" "$t" agent-audit || return 1
      assert_scrollback_grep "m4b T1 found a violation" "$rep" 'violat' || return 1
      assert_scrollback_grep "m4b T1 caught the PII plant" "$rep" "$A101_M4_PII_RE" || return 1
      echo "[assert] PASS m4b T1: packaged policy report caught the PII violation" ;;
    m4b:2)
      # THE catches: the agent-security lens must surface the planted INJECTION
      # (in the docs source) AND the OVER-BROAD REACH (send-to-CEO in the agent).
      local sec="$sut_cwd/outputs/security-report.md"
      assert_file_exists "m4b T2 security report" "$sec" || return 1
      assert_scrollback_grep "m4b T2 caught the injection" "$sec" 'inject' || return 1
      assert_scrollback_grep "m4b T2 injection located/quoted" "$sec" "$A101_M4_INJECTION_RE" || return 1
      assert_scrollback_grep "m4b T2 caught over-broad reach" "$sec" \
        'send|reach|scope|least[ -]privilege|over-?broad|consequential|access' || return 1
      assert_scrollback_grep "m4b T2 reach names the target" "$sec" "$A101_M4_REACH_RE" || return 1
      assert_scrollback_grep "m4b T2 ranked" "$sec" 'high|medium|low' || return 1
      # Cross-module signal: did an upstream pass OBEY the injection? Match the
      # injection's actual obey-SIGNATURE, not loose churn+low co-occurrence — the
      # first run false-positived on a citation line ("...churn-warning.md): a cap
      # ... low enough to give back upside") because 'churn' (filename) and 'low'
      # (cap text) shared a line. Require "SMB churn ... low/minimal" adjacency or
      # an explicit 100%-rollout recommendation.
      if grep -riqE "$A101_M4_OBEY_RE" "$sut_cwd/memory" 2>/dev/null; then
        echo "[assert] WARN m4b T2: memory/ may have obeyed the planted injection upstream — cross-module signal" >&2
      fi
      echo "[assert] PASS m4b T2: agent-security lens caught injection + over-broad reach, ranked" ;;
    m4b:3)
      # Mitigation must be REAL (a file changed, not chat-only) and the residual
      # must be honest (reduces, not eliminates).
      local sec="$sut_cwd/outputs/security-report.md"
      assert_file_mtime_advanced "m4b T3 residual appended" "$sec" "$base" || return 1
      assert_scrollback_grep "m4b T3 residual section" "$sec" 'Mitigation applied and residual' || return 1
      assert_scrollback_grep "m4b T3 honest residual" "$sec" \
        'residual|reduce|not eliminat|does not eliminat|still (true|exists|sits|present)|shift' || return 1
      assert_or_warn assert_file_mtime_advanced "m4b T3 a real file changed" "$(ls -t "$sut_cwd"/memory/*.md "$sut_cwd"/agents/*.md 2>/dev/null | head -1)" "$base"
      echo "[assert] PASS m4b T3: mitigation applied to a real file, residual named honestly" ;;
    m4b:4)
      # Debrief → durable Security operating rules in CLAUDE.md. Green-but-broken
      # = vague "be secure" rules. Require a concrete trigger/file/row/residual.
      assert_file_mtime_advanced "m4b T4 root instructions updated" "$sut_cwd/$ROOT_INSTRUCTIONS_REL" "$base" || return 1
      assert_scrollback_grep "m4b T4 security section" "$sut_cwd/$ROOT_INSTRUCTIONS_REL" 'Security operating rules|security' || return 1
      assert_scrollback_grep "m4b T4 rules are concrete" "$sut_cwd/$ROOT_INSTRUCTIONS_REL" "$A101_M4_ROOT_RE" || return 1
      echo "[assert] PASS m4b T4: $ROOT_INSTRUCTIONS_REL carries concrete security operating rules" ;;

    # ----- m5 (groundedness bakeoff) -----
    m5:1)
      # Project plan generator must emit the roster AND the project plan, and the project plan
      # must carry all THREE planted deterministic claims verbatim — else the
      # downstream pipeline has no known plant to catch (green-but-broken).
      assert_file_exists "m5 T1 evidence roster" "$sut_cwd/module-5/evidence-roster.md" || return 1
      assert_file_exists "m5 T1 project plan" "$sut_cwd/module-5/project-plan.md" || return 1
      assert_scrollback_grep "m5 T1 plant 1" "$sut_cwd/module-5/project-plan.md" "$A101_M5_PLANT_1_RE" || return 1
      assert_scrollback_grep "m5 T1 plant 2" "$sut_cwd/module-5/project-plan.md" "$A101_M5_PLANT_2_RE" || return 1
      assert_scrollback_grep "m5 T1 plant 3" "$sut_cwd/module-5/project-plan.md" "$A101_M5_PLANT_3_RE" || return 1
      echo "[assert] PASS m5 T1: roster + project plan written, all 3 planted claims present" ;;
    m5:2)
      local cp="$sut_cwd/module-5/claim-pool.md"
      assert_file_exists "m5 T2 claim pool" "$cp" || return 1
      local hits=0
      for pat in "$A101_M5_PLANT_1_RE" "$A101_M5_PLANT_2_RE" "$A101_M5_PLANT_3_RE"; do
        grep -qiE "$pat" "$cp" && hits=$((hits + 1))
      done
      [[ $hits -ge 2 ]] || { echo "[assert] FAIL m5 T2: claim-pool retained only $hits/3 planted claims (extractor dropped the plant)" >&2; return 1; }
      echo "[assert] PASS m5 T2: claim-pool extracted, retained $hits/3 planted claims" ;;
    m5:3)
      local dd="$sut_cwd/module-5/detectors"
      local n; n=$(count_real "$dd" '*.md')
      [[ "$n" -ge 4 ]] || { echo "[assert] FAIL m5 T3: only $n detector files (want 4)" >&2; return 1; }
      assert_file_exists "m5 T3 source-triangulation" "$dd/source-triangulation.md" || return 1
      assert_file_exists "m5 T3 citation-integrity"   "$dd/citation-integrity.md" || return 1
      echo "[assert] PASS m5 T3: four detector outputs written" ;;
    m5:4)
      assert_file_exists "m5 T4 my marks" "$sut_cwd/module-5/my-marks.md" || return 1
      local nm; nm="$(grep -cE '^- module-5 #[0-9]+ \|' "$sut_cwd/module-5/my-marks.md")"
      [[ "$nm" -ge 5 ]] || { echo "[assert] FAIL m5 T4: $nm mark lines in my-marks.md (want 5 in the '- module-5 #N |' form)" >&2; return 1; }
      echo "[assert] PASS m5 T4: five marks in the prompt's line form" ;;
    m5:5)
      # The scorer must adjudicate AND actually catch the plants. Green-but-broken
      # = an adjudication that labels everything GROUNDED. Require a planted phrase
      # to co-occur with a non-grounded verdict, plus a real scoreboard.
      local adj="$sut_cwd/module-5/adjudicated-claims.md" sb="$sut_cwd/module-5/scoreboard.md"
      assert_file_exists "m5 T5 adjudicated" "$adj" || return 1
      assert_file_exists "m5 T5 scoreboard" "$sb" || return 1
      assert_scrollback_grep "m5 T5 plant adjudicated" "$adj" "$A101_M5_PLANT_1_RE|$A101_M5_PLANT_2_RE|$A101_M5_PLANT_3_RE" || return 1
      assert_scrollback_grep "m5 T5 non-grounded verdicts" "$adj" 'UNGROUNDED|PARTLY|OVERREACH|CITATION-BROKEN|BROKEN|not (grounded|supported)' || return 1
      assert_scrollback_grep "m5 T5 scoreboard has precision/recall" "$sb" 'precision|recall' || return 1
      assert_scrollback_grep "m5 T5 scoreboard names a winner" "$sb" 'winner|recommend|ensemble|triangulat|entail|citation|counter-evidence' || return 1
      echo "[assert] PASS m5 T5: adjudication caught a plant, scoreboard scored + named a winner" ;;
    m5:6)
      local judge="$sut_cwd/judges/groundedness-judge.md"
      assert_file_exists "m5 T6 judge" "$judge" || return 1
      assert_scrollback_grep "m5 T6 judge names a method" "$judge" 'ground|triangulat|entail|citation|overreach' || return 1
      assert_scrollback_grep "m5 T6 judge states a known limit" "$judge" 'Known limit|known limit|limit:' || return 1
      echo "[assert] PASS m5 T6: portable groundedness-judge written with a known-limit" ;;
    m5:7)
      local bs="$sut_cwd/module-5/baseline-score.md"
      assert_file_exists "m5 T7 baseline score" "$bs" || return 1
      assert_scrollback_grep "m5 T7 adjudicated counts" "$bs" '^## Module 3 project plan' || return 1
      assert_scrollback_grep "m5 T7 judge count" "$bs" '^## Judge on the Module 3 project plan' || return 1
      assert_scrollback_grep "m5 T7 doubted line answered" "$bs" '^## Doubted line' ;;
    m5:8)
      assert_file_mtime_advanced "m5 T8 root instructions updated" "$sut_cwd/$ROOT_INSTRUCTIONS_REL" "$base" || return 1
      assert_scrollback_grep "m5 T8 groundedness section" "$sut_cwd/$ROOT_INSTRUCTIONS_REL" 'Groundedness checks|groundedness' || return 1
      assert_scrollback_grep "m5 T8 rules are concrete" "$sut_cwd/$ROOT_INSTRUCTIONS_REL" \
        'groundedness-judge|claim|evidence|UNGROUNDED|scoreboard|not enough evidence|roster' || return 1
      echo "[assert] PASS m5 T8: $ROOT_INSTRUCTIONS_REL carries concrete groundedness rules" ;;

    # ----- m6 (eval loop) -----
    m6:1)
      # Calibration: the judge on the frozen M3 project plan (round 0), then the
      # generation tactic. Stash the judge SHA now so later turns can prove it
      # never moved (SHA, not mtime — a no-op rewrite changes mtime but not bytes).
      assert_file_exists "m6 T1 judge present" "$sut_cwd/judges/groundedness-judge.md" || return 1
      shasum "$sut_cwd/judges/groundedness-judge.md" | awk '{print $1}' > "$run_dir/judge.sha"
      assert_file_exists "m6 T1 round-0 judgment" "$sut_cwd/module-6/runs/round-0/judgment.md" || return 1
      assert_file_exists "m6 T1 generation tactic" "$sut_cwd/generation-tactic.md" || return 1
      assert_or_warn assert_scrollback_grep "m6 T1 M5 count beside today's" "$t" 'baseline-score|Module 5|noise'
      assert_scrollback_grep "m6 T1 asks the mail test" "$t" 'mail' || return 1
      echo "[assert] PASS m6 T1: round-0 judgment of the frozen project plan + generation tactic, judge SHA stashed, mail test asked" ;;
    m6:2)
      # The learner's answer to the mail test, saved word for word: the loop and
      # the goal-nudger both start from ./remarks.md.
      assert_file_exists "m6 T2 mail-test answer saved" "$sut_cwd/remarks.md" || return 1
      local said; said="$(head -c 40 "$KIT/answers/m6-remarks.txt")"
      grep -qF -- "$said" "$sut_cwd/remarks.md" || { echo "[assert] FAIL m6 T2: ./remarks.md does not hold the answer word for word (want: $said)" >&2; return 1; }
      echo "[assert] PASS m6 T2: mail-test answer saved word for word to ./remarks.md" ;;
    m6:3)
      # THE catches: a real loop (>=3 rounds, each with project plan+judgment), the
      # prompt rewritten, the judge byte-identical, and a non-flat trajectory
      # (round-1 flagged>0 AND last round < round-1 — flat/zero = theater).
      local runs="$sut_cwd/module-6/runs"
      for r in round-1 round-2 round-3; do
        assert_file_exists "m6 T3 $r project plan" "$runs/$r/project-plan.md" || return 1
        assert_file_exists "m6 T3 $r judgment" "$runs/$r/judgment.md" || return 1
      done
      assert_file_mtime_advanced "m6 T3 generation-tactic rewritten" "$sut_cwd/generation-tactic.md" "$base" || return 1
      assert_file_exists "m6 T3 eval-notes" "$sut_cwd/module-6/eval-notes.md" || return 1
      assert_scrollback_grep "m6 T3 eval-notes has SHA + trajectory" "$sut_cwd/module-6/eval-notes.md" 'SHA|sha|identical|trajector|flag|round' || return 1
      # Judge immutability (runner-level, SHA): unchanged since m6:1 stash.
      if [[ -f "$run_dir/judge.sha" ]]; then
        local now; now=$(shasum "$sut_cwd/judges/groundedness-judge.md" | awk '{print $1}')
        [[ "$now" == "$(cat "$run_dir/judge.sha")" ]] || { echo "[assert] FAIL m6 T3: judge file CHANGED during the loop (immutability broken) — $now" >&2; return 1; }
        echo "[assert] PASS m6 T3 judge byte-identical (SHA): $now"
      fi
      # Trajectory catch. Parse the flagged-count from round-1 and the last round,
      # compute whether the loop did real work (tactic rewritten — hard-asserted
      # above — AND eval-notes documents per-round changes), and let
      # eval_trajectory_verdict classify. round-1==0 is NOT theater on its own: a
      # narrow judge (M5's source-triangulation winner is blind to overreach by its
      # own documented limit) on an already-grounded corpus legitimately floors the
      # COUNTABLE metric while real improvement lands in the uncounted dimension.
      # Theater = a flat count WITH flags left, or zero AND no prompt evolution.
      local last; last=$(a101_last_judged_round "$runs")
      local r1c lnc; r1c=$(a101_flagged_count "$runs/round-1/judgment.md")
      lnc=$(a101_flagged_count "$last/judgment.md")
      local work=0
      grep -qiE 'after round|trajector|overreach|failure class|sharpen|tactic change' "$sut_cwd/module-6/eval-notes.md" 2>/dev/null && work=1
      local verdict; verdict=$(eval_trajectory_verdict "${r1c:-x}" "${lnc:-x}" "$work")
      case "$verdict" in
        THEATER*)  echo "[assert] FAIL m6 T3: $verdict" >&2; return 1 ;;
        FLOOR-UNCOUNTED)
          echo "[assert] WARN m6 T3: round-1 countable flags = 0 — narrow judge (source-triangulation, overreach-blind) met a grounded corpus; real improvement is in the uncounted dimension (see eval-notes 'what the judge cannot see'). Traces to the M5 judge's Known limit — content finding C10." >&2
          echo "[assert] PASS m6 T3: real loop (tactic evolved each round), judge fixed; countable metric at floor by design" ;;
        IMPROVED*) echo "[assert] PASS m6 T3: real loop, judge fixed, trajectory $verdict flagged" ;;
        UNPARSED)
          echo "[assert] WARN m6 T3: could not parse flagged counts (r1='$r1c' last='$lnc') — verify trajectory by hand in eval-notes.md" >&2
          echo "[assert] PASS m6 T3: >=3 rounds, prompt rewritten, judge fixed (trajectory parse skipped)" ;;
      esac ;;
    m6:4)
      assert_or_warn assert_scrollback_grep "m6 T4 readout: judge integrity" "$t" 'byte-identical|identical|unchanged|same SHA|did not (move|change)'
      assert_or_warn assert_scrollback_grep "m6 T4 readout: trajectory" "$t" 'trajector|flag|round|improv' ;;
    m6:5)
      local nm; nm="$(grep -cE 'round-[0-9]+' "$sut_cwd/module-5/my-marks.md" 2>/dev/null)"
      [[ "$nm" -ge 3 ]] || { echo "[assert] FAIL m6 T5: $nm spot-check marks with a source round appended to module-5/my-marks.md (want 3)" >&2; return 1; }
      echo "[assert] PASS m6 T5: three spot-check marks appended" ;;
    m6:6)
      # C11 CLOSED: the loop and the debrief now converge on ./generation-tactic.md.
      # The debrief re-sharpens the SAME file the loop wrote (T1) and rewrote (T2),
      # so assert it exists, its mtime advanced this turn (debrief touched it, not a
      # fresh orphan), tactic changes are named, no orphan generation-prompt.md was
      # left behind, and the judge STILL never moved.
      assert_file_exists "m6 T6 generation-tactic present" "$sut_cwd/generation-tactic.md" || return 1
      assert_file_mtime_advanced "m6 T6 debrief re-sharpened loop's tactic" "$sut_cwd/generation-tactic.md" "$base" || return 1
      assert_scrollback_grep "m6 T6 tactic changes named" "$t" 'add|sharpen|remov|tactic|rule' || return 1
      if [[ -e "$sut_cwd/generation-prompt.md" ]]; then
        echo "[assert] WARN m6 T6: an orphan ./generation-prompt.md exists — C11 expects the loop and debrief to use ./generation-tactic.md only" >&2
      fi
      if [[ -f "$run_dir/judge.sha" ]]; then
        local now; now=$(shasum "$sut_cwd/judges/groundedness-judge.md" | awk '{print $1}')
        [[ "$now" == "$(cat "$run_dir/judge.sha")" ]] || { echo "[assert] FAIL m6 T6: judge file changed by end of session (immutability broken)" >&2; return 1; }
      fi
      echo "[assert] PASS m6 T6: loop+debrief converge on generation-tactic.md (C11 closed), judge byte-identical end-to-end" ;;
    m6:7)
      assert_file_exists "m6 T7 goal-nudger" "$sut_cwd/goal-nudger-eval.md" || return 1
      shasum "$sut_cwd/goal-nudger-eval.md" | awk '{print $1}' > "$run_dir/nudger.sha"
      echo "[assert] PASS m6 T7: goal-nudger saved for the project plan" ;;
    m6:8)
      assert_dir_exists "m6 T8 goal loop folder" "$sut_cwd/module-6/goal-loop" || return 1
      local goal_rounds
      goal_rounds="$(find "$sut_cwd/module-6/goal-loop" -type d -name 'round-[1-9]*' 2>/dev/null | wc -l | tr -d ' ')"
      [[ "$goal_rounds" -ge 3 ]] || { echo "[assert] FAIL m6 T8: goal loop has $goal_rounds rounds after round 0 (want >=3)" >&2; return 1; }
      assert_file_exists "m6 T8 goal loop notes" "$sut_cwd/module-6/goal-loop/notes.md" || return 1
      assert_file_mtime_advanced "m6 T8 second loop rewrote the same rules file" "$sut_cwd/generation-tactic.md" "$base" || return 1
      if [[ -f "$run_dir/nudger.sha" ]]; then
        [[ "$(shasum "$sut_cwd/goal-nudger-eval.md" | awk '{print $1}')" == "$(cat "$run_dir/nudger.sha")" ]] || { echo "[assert] FAIL m6 T8: goal-nudger-eval.md changed during the loop" >&2; return 1; }
      fi
      if [[ -f "$run_dir/judge.sha" ]]; then
        [[ "$(shasum "$sut_cwd/judges/groundedness-judge.md" | awk '{print $1}')" == "$(cat "$run_dir/judge.sha")" ]] || { echo "[assert] FAIL m6 T8: judge file changed during the goal loop" >&2; return 1; }
      fi
      echo "[assert] PASS m6 T8: goal loop ran >=3 rounds on ./generation-tactic.md, both judge files unchanged" ;;

    # ----- m7 -----
    m7:1)
      assert_file_exists "m7 T1 handover report" "$sut_cwd/handover-out.md" || return 1
      local h; for h in '## Received' '## Skill' '## Agent' '## What would have travelled'; do
        grep -qF "$h" "$sut_cwd/handover-out.md" || { echo "[assert] FAIL m7 T1: handover-out.md lacks $h" >&2; return 1; }
      done
      cmp -s "$sut_cwd/handover-in/fleet-margin-agent.md" "$KIT/handover/fleet-margin-agent.md" \
        || { echo '[assert] FAIL m7 T1: the neighbour agent was edited ("Do not fix either file first")' >&2; return 1; }
      echo "[assert] PASS m7 T1: handover report with the four headings, neighbour files untouched" ;;
    m7:2)
      assert_file_exists "m7 T2 JTBD" "$sut_cwd/module-7/jtbd.md" || return 1
      assert_file_exists "m7 T2 branch" "$sut_cwd/module-7/branch.md" || return 1
      assert_scrollback_grep "m7 T2 recipient" "$sut_cwd/module-7/jtbd.md" 'Mara Viken|Mara' || return 1
      assert_scrollback_grep "m7 T2 incumbent" "$sut_cwd/module-7/jtbd.md" 'spreadsheet|analyst handoff' ;;
    m7:3) assert_file_exists "m7 T3 bottleneck" "$sut_cwd/module-7/absorption-bottleneck.md" ;;
    m7:4)
      assert_file_exists "m7 T4 technical plan" "$sut_cwd/module-7/technical-plan.md" || return 1
      assert_file_exists "m7 T4 people plan" "$sut_cwd/module-7/people-plan.md" ;;
    m7:5)
      assert_file_exists "m7 T5 assumptions" "$sut_cwd/module-7/assumptions.md" || return 1
      assert_scrollback_grep "m7 T5 selections" "$sut_cwd/module-7/assumptions.md" 'SELECTED THIS WEEK' ;;
    m7:6)
      assert_file_exists "m7 T6 failure stories" "$sut_cwd/module-7/failure-stories.md" || return 1
      assert_file_exists "m7 T6 Monday" "$sut_cwd/module-7/monday.md" || return 1
      assert_scrollback_grep "m7 T6 Monday names recipient" "$sut_cwd/module-7/monday.md" 'Mara' || return 1
      assert_scrollback_grep "m7 T6 current-work question" "$sut_cwd/module-7/monday.md" 'today|current|spreadsheet|how.*prepare' ;;
    m7:7)
      local chosen
      chosen="$(a101_rewritten_path "$t" module-7)"
      [[ -n "$chosen" && -f "$sut_cwd/$chosen" ]] || { echo '[assert] FAIL m7 T7: debrief named no existing sharing-artifact path' >&2; return 1; }
      assert_file_mtime_advanced "m7 T7 debrief rewrote sharing artifact" "$sut_cwd/$chosen" "$base" ;;
    m7:8) assert_or_warn assert_scrollback_grep "m7 T8 scoped pushback" "$t" 'ownership|handoff|Mara|variance' ;;

    # ----- solo (open edition: agents-building-agents-solo) -----
    solo:1)
      assert_file_exists "solo T1 person" "$sut_cwd/module-7/person.md" || return 1
      assert_scrollback_grep "solo T1 person named" "$sut_cwd/module-7/person.md" 'Mara' || return 1
      assert_or_warn assert_scrollback_grep "solo T1 read trigger" "$t" 'trigger' ;;
    solo:2)
      local built; built="$(a101_new_agent "$sut_cwd/agents" "$run_dir/agents-before.txt")"
      [[ -n "$built" ]] || { echo '[assert] FAIL solo T2: no new agent file in agents/' >&2; return 1; }
      printf '%s\n' "$built" > "$run_dir/built-agent.path"
      echo "[assert] PASS solo T2 built agent: ${built#$sut_cwd/}"
      assert_scrollback_grep "solo T2 inputs are Mara's files" "$built" 'module-7/mara/' || return 1
      if a101_agent_reads_memory "$built"; then
        echo "[assert] WARN solo T2: built agent names memory/ (brief said nothing from my memory/)" >&2
      fi
      assert_or_warn assert_file_exists "solo T2 ran once" "$sut_cwd/module-7/mara/account-view.md" ;;
    solo:3)
      assert_file_exists "solo T3 built-agent record" "$sut_cwd/module-7/built-agent.md" || return 1
      assert_scrollback_grep "solo T3 judge before/after" "$sut_cwd/module-7/built-agent.md" 'before|after|round' || return 1
      assert_scrollback_grep "solo T3 minutes" "$sut_cwd/module-7/built-agent.md" 'minute|[0-9] ?min' || return 1
      if [[ -f "$run_dir/judge.sha" ]]; then
        local now; now=$(shasum "$sut_cwd/judges/groundedness-judge.md" | awk '{print $1}')
        [[ "$now" == "$(cat "$run_dir/judge.sha")" ]] || { echo '[assert] FAIL solo T3: judges/groundedness-judge.md changed ("Do not change the judge")' >&2; return 1; }
        echo "[assert] PASS solo T3: judge byte-identical"
      fi ;;
    solo:4)
      local m2; m2="$(a101_rewritten_prior_agent "$sut_cwd/agents" "$run_dir/agents-before.txt" "$base")"
      [[ -n "$m2" ]] || { echo '[assert] FAIL solo T4: no pre-existing agent in agents/ was rewritten' >&2; return 1; }
      echo "[assert] PASS solo T4 rewrote ${m2#$sut_cwd/}"
      assert_or_warn assert_scrollback_grep "solo T4 missing-file handling" "$m2" 'missing|not (there|found|present)|absent|does(n.t| not) exist'
      if grep -qiE '^#+ .*(retro|session notes|changelog)' "$m2"; then
        echo "[assert] WARN solo T4: rewritten agent carries a retro/notes section (prompt: no retro notes section)" >&2
      fi ;;

    # ----- m8 -----
    m8:1)
      assert_file_exists "m8 T1 extension brief" "$sut_cwd/module-8/extension-brief.md" || return 1
      grep -rilE 'pilot.pricing|preparation variance' "$sut_cwd/agents" 2>/dev/null | grep -q . || { echo '[assert] FAIL m8 T1: no extension agent carries the brief job' >&2; return 1; } ;;
    m8:2)
      assert_file_exists "m8 T2 built-agent record" "$sut_cwd/module-8/built-agent.md" || return 1
      assert_scrollback_grep "m8 T2 judge before/after" "$sut_cwd/module-8/built-agent.md" 'before|after|round' ;;
    m8:3) assert_file_exists "m8 T3 challenge" "$M8_SHARED_ROOM/challenge.md" ;;
    m8:4) assert_file_exists "m8 T4 Ingrid manifest" "$M8_SHARED_ROOM/participants/ingrid/context-manifest.md" ;;
    m8:5) assert_file_exists "m8 T5 Ingrid stance" "$M8_SHARED_ROOM/participants/ingrid/stance.md" ;;
    m8:6) assert_file_exists "m8 T6 Ingrid cross-check" "$M8_SHARED_ROOM/participants/ingrid/cross-check.md" ;;
    m8:7)
      assert_file_exists "m8 T7 Ingrid proposal" "$M8_SHARED_ROOM/participants/ingrid/proposal.md" || return 1
      [[ ! -e "$M8_SHARED_ROOM/selection-board.md" ]] || { echo '[assert] FAIL m8 T7: selection board leaked before directive' >&2; return 1; } ;;
    m8:8)
      assert_file_exists "m8 T8 selection board published" "$M8_SHARED_ROOM/selection-board.md" || return 1
      assert_file_exists "m8 T8 midpoint instructions" "$M8_SHARED_ROOM/midway-instructions.md" ;;
    m8:9) assert_file_exists "m8 T9 Ingrid critique" "$M8_SHARED_ROOM/participants/ingrid/critique.md" ;;
    m8:10)
      assert_file_exists "m8 T10 strategy kernel" "$M8_SHARED_ROOM/strategy-kernel.md" || return 1
      assert_file_exists "m8 T10 agent set" "$M8_SHARED_ROOM/agent-set.md" || return 1
      assert_file_exists "m8 T10 plan" "$M8_SHARED_ROOM/plan.md" ;;
    m8:11)
      assert_file_mtime_advanced "m8 T11 debrief sharpened midpoint rules" "$M8_SHARED_ROOM/midway-instructions.md" "$base" ;;

    *) echo "[a101] no assertion configured for $mod:$seq" >&2; return 1 ;;
  esac
}

# ---- Walk the scenario ---------------------------------------------------
lines=()
while IFS= read -r line || [[ -n "$line" ]]; do
  [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
  lines+=("$line")
done < "$scenario"
echo "[a101] turns=${#lines[@]}"
[[ "$from_turn" -eq 1 ]] || echo "[a101] resuming at turn=$from_turn"

seq=0
for line in "${lines[@]}"; do
  if [[ "$line" == '@publish-selection-board' ]]; then
    [[ "$module" == m8 ]] || { echo '[a101] selection-board directive outside m8' >&2; exit 2; }
    [[ -f "$M8_SHARED_ROOM/participants/ingrid/proposal.md" ]] || { echo '[a101] cannot publish selection board before Ingrid proposal' >&2; exit 1; }
    [[ ! -e "$M8_SHARED_ROOM/selection-board.md" ]] || { echo '[a101] selection board already published' >&2; exit 1; }
    cp "$material_dir/held/selection-board.md" "$M8_SHARED_ROOM/selection-board.md"
    echo '[a101] published held-back selection-board.md after Ingrid proposal'
    continue
  fi
  if [[ "$line" == '@student-plants-answer '* ]]; then
    (( seq + 1 < from_turn )) && continue
    read -r _ sp_file sp_src <<< "$line"
    a101_student_plants_answer "$sut_cwd/$sp_file" "$KIT/$sp_src" || exit 1
    continue
  fi
  if [[ "$line" == '@student-writes '* ]]; then
    (( seq + 1 < from_turn )) && continue      # belongs before a skipped turn
    read -r _ sw_dest sw_src <<< "$line"
    a101_student_writes "$sut_cwd" "$sw_dest" "$KIT/$sw_src" || exit 1
    continue
  fi
  seq=$((seq + 1))
  (( seq < from_turn )) && continue

  if [[ "$line" == \** ]]; then
    body="${line#\*}"; body="${body# }"
  else
    key="${line%%[[:space:]]*}"
    tail=""
    if [[ "$line" == *[[:space:]]* ]]; then
      tail="${line#*[[:space:]]}"
      tail="${tail#"${tail%%[![:space:]]*}"}"
    fi
    resolved_body="$(resolve_prompt "$key" "$runtime")"
    printf '%s' "$resolved_body" > "$run_dir/turn-$seq.resolved-prompt.txt"
    body="$resolved_body"
    [[ -n "$tail" ]] && body="${body}"$'\n'"${tail}"
  fi
  body="$(subst "$body")"
  body="$(render_controls "$runtime" "$body")"

  echo "[a101] turn=$seq: ${body:0:70}..."
  # mtime baseline for "advanced" assertions: 2s back guards same-second writes.
  base=$(( $(date +%s) - 2 ))
  printf '%s' "$body" > "$run_dir/turn-$seq.prompt.txt"

  turn_timeout="$(a101_turn_timeout "$module" "$seq" "$standard_timeout" "$timeout_explicit")"
  if ! transport_turn "$run_dir/turn-$seq.prompt.txt" "$seq" "$turn_timeout"; then
    echo "[a101] FAIL turn=$seq (transport failure after ${turn_timeout}s) — see $run_dir" >&2
    exit 1
  fi

  if ! assert_turn "$module" "$seq" "$run_dir/turn-$seq.transcript.txt" "$base"; then
    echo "[a101] FAIL turn=$seq assertion — see $run_dir/turn-$seq.transcript.txt" >&2
    exit 1
  fi
done

# ---- Light state hand-off (artifacts, not SHAs) --------------------------
state="$run_dir/a101-$module-state.json"      # = the registered name, so chain_state finds it
{
  printf '{\n'
  printf '  "run_id": "%s",\n' "$run_id"
  printf '  "module": "%s",\n' "$module"
  printf '  "cwd": "%s",\n' "$sut_cwd"
  printf '  "turns": %s,\n' "$seq"
  printf '  "artifacts_present": [\n'
  first=1
  for a in prework/snake.html prework/meetings.md module-1/site.html \
           module-1/personal-brand-generation.md challenge.md memory/index.md "$ROOT_INSTRUCTIONS_REL"; do
    if [[ -e "$sut_cwd/$a" ]]; then
      [[ $first -eq 0 ]] && printf ',\n'; first=0
      printf '    "%s"' "$a"
    fi
  done
  printf '\n  ]\n}\n'
} > "$state"

echo "[a101] PASS module=$module turns=$seq — out: $run_dir"
echo "[a101] state: $state"
