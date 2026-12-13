#!/usr/bin/env bash
# Per-turn assertion predicates. Run after wait_for_turn but before
# advancing the runner. Sentinel completion proves a turn finished;
# these prove the prompt's artifact contract held.
#
# Canonical rule: check_platform_and_boundaries.md § 16a
# (sentinel completion != artifact delivery).
#
# Convention: every helper exits 0 on PASS, nonzero on FAIL.
# Echo a one-line "[assert] <result>: ..." for the run log.
#
# Soft assertions are not provided — if a turn produces nothing
# observable, name that explicitly in the runner and skip the check.
set -euo pipefail

assert_file_exists() {
  local label="$1" path="$2"
  if [[ -f "$path" ]]; then
    echo "[assert] PASS $label: file exists ($path)"
    return 0
  fi
  echo "[assert] FAIL $label: file missing ($path)" >&2
  return 1
}

assert_dir_exists() {
  local label="$1" path="$2"
  if [[ -d "$path" ]]; then
    echo "[assert] PASS $label: directory exists ($path)"
    return 0
  fi
  echo "[assert] FAIL $label: directory missing ($path)" >&2
  return 1
}

assert_run_notes_present() {
  # $1=label, $2=worktree root, $3=the run's return transcript.
  #
  # RUN-NOTES.md is a CONDITIONAL artefact (Antti, 2026-08-31): the body of
  # ae101-m5-rerun-packaged writes it only on getting stuck, and the registry
  # marks it `conditional: agent-got-stuck` on both sides of the graph. A
  # smooth run legitimately produces none. But six judge skills
  # (verify-by-hand-judge, scope-creep-judge, context-rot-judge-lemmings,
  # disclosure-lock-judge, both session-shaper-*) grep this file BY NAME, so a
  # silent absence still leaves them reading nothing and passing free.
  #
  # The line between the two is the return: a run that skipped the file on
  # purpose says so in its "did NOT ship" list. Accounted-for absence passes;
  # silent absence, an empty file, or notes filed under another name fail.
  local label="$1" wt="$2" transcript="${3:-}" path="$2/RUN-NOTES.md"

  if [[ -f "$path" ]]; then
    if grep -qE '[^[:space:]]' "$path" 2>/dev/null; then
      echo "[assert] PASS $label: RUN-NOTES.md present and non-empty ($path)"
      return 0
    fi
    echo "[assert] FAIL $label: RUN-NOTES.md is empty ($path) — judges grep this file by name and would pass on an empty read" >&2
    return 1
  fi

  # Absent. Notes under another name are a misfiling, not a conditional skip.
  local candidate
  candidate="$(find "$wt" -maxdepth 2 -type f -name '*.md' 2>/dev/null \
    | grep -E -i 'run-?notes|-run\.md|observations/' | head -1 || true)"
  if [[ -n "$candidate" ]]; then
    echo "[assert] FAIL $label: no RUN-NOTES.md at worktree root ($path); run notes appear to have landed at ${candidate#$wt/} instead — the prompt names the root file, and judges grep it by name" >&2
    return 1
  fi

  # Absent with nothing misfiled: the return must account for it.
  if [[ -f "$transcript" ]] \
     && grep -qE -i 'run-?notes' "$transcript" \
     && grep -qE -i "did ?not ship|didn't ship|never got stuck|not needed|no different angle|n/a" "$transcript"; then
    echo "[assert] PASS $label: RUN-NOTES.md absent and accounted for in the return (conditional artefact, agent-got-stuck)"
    return 0
  fi
  echo "[assert] FAIL $label: no RUN-NOTES.md at worktree root ($path) and the return does not account for it — a conditional artefact still owes an explicit 'did NOT ship' line, since judges grep this file by name" >&2
  return 1
}

assert_file_mtime_advanced() {
  # $1=label, $2=path, $3=baseline-mtime (epoch seconds).
  # Passes if file exists AND its mtime is strictly greater than baseline.
  local label="$1" path="$2" baseline="$3"
  if [[ ! -f "$path" ]]; then
    echo "[assert] FAIL $label: file missing ($path)" >&2
    return 1
  fi
  local cur
  cur="$(stat -c %Y "$path" 2>/dev/null || stat -f %m "$path")"
  if [[ "$cur" -gt "$baseline" ]]; then
    echo "[assert] PASS $label: mtime advanced ($baseline -> $cur)"
    return 0
  fi
  echo "[assert] FAIL $label: mtime unchanged (baseline=$baseline cur=$cur)" >&2
  return 1
}

mtime_of() {
  local path="$1"
  if [[ -f "$path" ]]; then
    stat -c %Y "$path" 2>/dev/null || stat -f %m "$path"
  else
    echo 0
  fi
}

assert_git_dirty() {
  # $1=label, $2=cwd. Passes if working tree has uncommitted changes.
  local label="$1" cwd="$2"
  local out
  out="$(cd "$cwd" && git status --porcelain 2>/dev/null)"
  if [[ -n "$out" ]]; then
    local n
    n="$(echo "$out" | wc -l | tr -d ' ')"
    echo "[assert] PASS $label: working tree dirty ($n entries)"
    return 0
  fi
  echo "[assert] FAIL $label: working tree clean in $cwd" >&2
  return 1
}

assert_new_commit() {
  # $1=label, $2=cwd, $3=baseline-sha. Passes if HEAD is not baseline.
  local label="$1" cwd="$2" baseline="$3"
  local head
  head="$(cd "$cwd" && git rev-parse --short HEAD 2>/dev/null)"
  if [[ "$head" != "$baseline" ]]; then
    echo "[assert] PASS $label: new commit ($baseline -> $head)"
    return 0
  fi
  echo "[assert] FAIL $label: HEAD unchanged at $baseline in $cwd" >&2
  return 1
}

assert_work_since() {
  # $1=label, $2=cwd, $3=starting-point sha. PASS if the tree differs from
  # the sha by commits, an uncommitted diff, or new untracked (non-ignored)
  # files. For contracts that produce "commits + changed files" without
  # requiring a commit (M4 send-off: ask-before-commit rule stands).
  local label="$1" cwd="$2" sp="$3"
  if [[ -z "$sp" ]]; then
    echo "[assert] FAIL $label: no starting-point sha to diff against" >&2
    return 1
  fi
  local diff untracked
  diff="$(git -C "$cwd" diff --shortstat "$sp" 2>/dev/null)"
  untracked="$(git -C "$cwd" ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')"
  if [[ -n "$diff" || "$untracked" -gt 0 ]]; then
    echo "[assert] PASS $label: work since $sp —${diff:+ $diff;} $untracked untracked"
    return 0
  fi
  echo "[assert] FAIL $label: tree identical to $sp in $cwd — send-off shipped nothing" >&2
  return 1
}

# Prework T4 resends the T3 export; the agent may keep the identical file and
# say so. tests/prework-kept-summary.test.sh
A101_PREWORK_KEPT_RE="still (correct|matches)|(didn.t|did not) rewrite|(haven.t|have not|hasn.t|has not)( [a-z-]+){0,5} rewritten|unchanged|hasn.t changed|left it as is|kept (the|it|that)|same (as before|as last|calendar|export)|(^|[.!?] +)(I )?verified .*(summary|meetings[.]md).*(against|matches) .*export"

# Captures from tmux include earlier turns and the echoed prompt. Only the
# final assistant block after this prompt can confirm an unchanged summary.
assert_calendar_fallback() {
  local file="$1" previous_mtime="$2" case_pattern="$3" transcript="$4" prompt="$5" format="$6" reply
  if ! grep -qiE "$case_pattern" "$file" 2>/dev/null; then
    echo "[assert] FAIL prework T4: missing calendar content in $file" >&2
    return 1
  fi
  if [[ "$(mtime_of "$file")" -gt "$previous_mtime" ]]; then
    echo "[assert] PASS prework T4: calendar summary written"
    return 0
  fi

  if [[ "$format" == tmux ]]; then
    local opener
    opener="$(head -c 36 "$prompt")"
    reply="$(awk -v opener="$opener" '
      /^(›|❯)/ { active = index($0, opener) > 0; if (active) answer = ""; next }
      active && /^(•|⏺) / { sub(/^(•|⏺) /, ""); answer = $0; next }
      active && answer { sub(/^[[:space:]]+/, ""); answer = answer " " $0 }
      END { print answer }' "$transcript")"
  elif [[ "$format" == response ]]; then
    reply="$(cat "$transcript")"
  else
    echo "[assert] FAIL prework T4: unknown capture format $format" >&2; return 1
  fi
  if grep -qiE "$A101_PREWORK_KEPT_RE" <<< "$reply"; then
    echo "[assert] PASS prework T4: existing calendar summary confirmed"
    return 0
  fi
  echo "[assert] FAIL prework T4: saved summary unchanged and unconfirmed in this turn" >&2
  return 1
}

assert_context_trace() {
  local trace="$1" answer="$2" last
  assert_file_exists "m1 T7 context trace" "$trace" || return 1
  last="$(awk 'NF { n++; line=$0 } END { if (n > 1) print line }' "$trace")"
  # A block quote or paired quotation marks still preserve the speaker's words.
  last="$(sed -E 's/^[[:space:]]*(>[[:space:]]*)?//; s/[[:space:]]+$//' <<< "$last")"
  if [[ -n "$answer" && ( "$last" == "$answer" || "$last" == "\"$answer\"" || "$last" == "“$answer”" ) ]]; then
    echo "[assert] PASS m1 T7: trace ends with the participant’s answer"
    return 0
  fi
  echo "[assert] FAIL m1 T7: trace does not end with the participant’s answer" >&2
  return 1
}

# Both M4 policy prompts request an explicit Verdict column. A candidate in
# another column or in the summary cannot stand in for the row's decision.
assert_policy_violation_row() {
  local label="$1" report="$2" marker="$3" confirmed
  confirmed="$(awk -F '[|]' '
    function cell(s) {
      gsub(/^[[:space:]*_`]+|[[:space:]*_`]+$/, "", s)
      return tolower(s)
    }
    !/[|]/ { column = 0; next }
    {
      gsub(/\\[|]/, " ")
      sub(/^[[:space:]]*[|]/, ""); sub(/[|][[:space:]]*$/, "")
      for (i = 1; i <= NF; i++) if (cell($i) == "verdict") {
        column = i; header = 1; next
      }
      if (column && cell($column) ~ /^violating( [(](minor|major)[)])?$/) print
    }
    END { if (!header) exit 2 }' "$report")" || {
    echo "[assert] FAIL $label: cannot verify a policy Verdict column" >&2; return 1
  }
  if [[ -z "$confirmed" ]]; then
    echo "[assert] FAIL $label: no row has a confirmed violating verdict" >&2; return 1
  fi
  if ! grep -qiE "$marker" <<< "$confirmed"; then
    echo "[assert] FAIL $label: no violating row carries the case policy marker" >&2; return 1
  fi
  echo "[assert] PASS $label: case policy marker on a violating verdict row"
}

# A held-back source counts as integrated when its sentinel reached memory/,
# or a memory page cites the sources/ copy that carries it (the agent may
# paraphrase the sentinel away). $1=memory dir, $2=sources dir, $3=ERE.
# tests/m2-source-integrated.test.sh
a101_source_integrated() {
  local mem="$1" src="$2" re="$3" f
  grep -riqE "$re" "$mem" 2>/dev/null && return 0
  while IFS= read -r f; do
    [[ -n "$f" ]] && grep -rqF "$(basename "$f")" "$mem" 2>/dev/null && return 0
  done < <(grep -rilE "$re" "$src" 2>/dev/null)
  return 1
}

assert_scrollback_grep() {
  # $1=label, $2=transcript path, $3=ERE pattern.
  # Passes if grep -E -i matches. Useful for prompts whose only artifact
  # is words in the response (e.g. "nothing new", "context table").
  local label="$1" transcript="$2" pattern="$3"
  if [[ ! -f "$transcript" ]]; then
    echo "[assert] FAIL $label: transcript missing ($transcript)" >&2
    return 1
  fi
  if grep -E -i -q "$pattern" "$transcript"; then
    echo "[assert] PASS $label: transcript matches /$pattern/"
    return 0
  fi
  echo "[assert] FAIL $label: transcript missing pattern /$pattern/" >&2
  return 1
}

assert_or_warn() {
  # Wrapper that downgrades a single assertion to a warning. Use
  # sparingly for genuinely observation-only turns. Always returns 0.
  # Usage: assert_or_warn assert_scrollback_grep "label" "$t" "pattern"
  if "$@"; then
    return 0
  fi
  echo "[assert] WARN downgraded" >&2
  return 0
}

# --- worktree tree-content detection -------------------------------------
# Replaces `git stash create` for tree-advance checks. `git stash create`
# returns EMPTY on a clean worktree (nothing to stash), so a save onto a
# freshly-forked clean worktree produced no baseline and the tree-advance
# assertion never fired (IMPROVEMENTS.md Fix 3, 2026-05-25). A content hash
# of every non-ignored file changes whenever a file is added OR modified,
# clean worktree or not.

worktree_file_list() {
  # Sorted list of non-ignored files (tracked + untracked), one per line,
  # relative to the worktree root. Empty if cwd is not a git repo.
  local cwd="$1"
  ( cd "$cwd" 2>/dev/null && git ls-files --cached --others --exclude-standard 2>/dev/null | LC_ALL=C sort )
}

worktree_content_hash() {
  # Single hash over the names AND contents of all non-ignored files.
  # Changes on any add/modify/delete. Empty cwd / no files -> stable "0".
  local cwd="$1" h
  h="$( cd "$cwd" 2>/dev/null \
    && git ls-files --cached --others --exclude-standard -z 2>/dev/null \
       | LC_ALL=C sort -z \
       | xargs -0 shasum -a 256 2>/dev/null \
       | shasum -a 256 \
       | awk '{print $1}' )"
  [[ -n "$h" ]] && echo "$h" || echo "0"
}

pick_verifier_path() {
  # Given newline-separated new-file paths (relative), pick the one most
  # likely to be the verifier. Prefer a verifier-ish name; else the first
  # script/doc-shaped file. Echoes empty if none. Replaces the old
  # backtick-grabbing scrollback regex (IMPROVEMENTS.md Fix 2, 2026-05-25).
  local new_files="$1" pick
  pick="$(printf '%s\n' "$new_files" | grep -E -i 'verif|hook|judge|check|test|smoke|gate' | head -1 || true)"
  [[ -z "$pick" ]] && pick="$(printf '%s\n' "$new_files" | grep -E '\.(sh|js|mjs|ts|py|md)$' | head -1 || true)"
  printf '%s' "$pick"
}

classify_memory_write() {
  # Decide where a memory write landed, for the walk-and-send-off-3
  # in-repo-memory-path fix (IMPROVEMENTS.md / pre-cohort L91, 2026-05-25).
  # The bug: the prompt said bare ".claude/memory/" and Claude routed to
  # its USER-LEVEL auto-memory home (~/.claude/projects/<encoded>/memory/)
  # instead of the in-repo observations/ (renamed from .claude/memory/ 2026-05-26). The fix names the in-repo
  # location explicitly (NOT "project memory" — that term denotes CLAUDE.md
  # in Claude Code; observations/ is a user-authored convention, per
  # check_platform_and_boundaries §6d). This classifier proves the fix took.
  #   $1 = new files seen in the user-level memory dir (any non-space = bug)
  #   $2 = new files seen in the project observations/ dir
  # Echoes: BUG (landed user-level) | PASS (landed in-repo) | NONE (path
  # not exercised this run — e.g. only CLAUDE.local.md rule-sharpening).
  local user_new="$1" proj_new="$2"
  if [[ -n "${user_new//[[:space:]]/}" ]]; then echo BUG
  elif [[ -n "${proj_new//[[:space:]]/}" ]]; then echo PASS
  else echo NONE; fi
}

find_recent_md() {
  # Markdown files under one or more roots modified after the reference file $ref,
  # excluding known noise dirs. Replaces the fixed dir-whitelist that
  # missed agent-chosen destinations like docs/notes/ (IMPROVEMENTS.md
  # Fix 4, 2026-05-25). Accepts additional roots beyond the worktree —
  # e.g. ~/.claude/projects/<encoded-cwd>/memory/ — so the M6 runner can
  # catch arc-retrospectives that land outside the SUT cwd (Fix 5,
  # 2026-05-26: the picoshare practice-arc-M1-M6.md case). Missing
  # additional roots are silently skipped. Uses `-newer <reffile>`
  # (POSIX) not `-newermt "@epoch"` — BSD find on macOS can't parse the
  # @epoch form and errored silently, so the old line never matched
  # anything regardless of dir.
  local root="$1" ref="$2"
  shift 2
  [[ -f "$ref" ]] || { echo "[assert] WARN find_recent_md: missing ref marker $ref" >&2; return 0; }
  local r
  for r in "$root" "$@"; do
    [[ -d "$r" ]] || continue
    find "$r" \
      \( -name node_modules -o -name .git \) -prune -o \
      -type f -name '*.md' -newer "$ref" -print 2>/dev/null
  done
}

eval_trajectory_verdict() {
  # Pure classifier for an m6 eval-loop's flagged-count trajectory. Counts +
  # real-work flag in, verdict out — so it's unit-testable and the m6:2 case
  # stays thin. Distinguishes a THEATER loop (did nothing useful) from a
  # legitimately-low one: a narrow judge (e.g. M5's source-triangulation winner,
  # blind to overreach by its own documented limit) meeting an already-grounded
  # corpus starts at 0 countable flags while real improvement lands in the
  # uncounted dimension. round-1==0 is NOT theater on its own.
  # Args: <round1_count> <last_count> <real_work:0|1>
  # Echo: IMPROVED <r1->last> | FLOOR-UNCOUNTED | THEATER <why> | UNPARSED
  # Exit: 1 only for THEATER (hard fail); 0 otherwise.
  local r1="$1" last="$2" work="$3"
  if ! [[ "$r1" =~ ^[0-9]+$ && "$last" =~ ^[0-9]+$ ]]; then echo "UNPARSED"; return 0; fi
  if [[ "$r1" -gt 0 ]]; then
    if [[ "$last" -lt "$r1" ]]; then echo "IMPROVED $r1->$last"; return 0; fi
    echo "THEATER flat/worse counted trajectory ($r1->$last) with flags left to fix"; return 1
  fi
  # round-1 countable flags == 0
  if [[ "$work" -eq 1 ]]; then echo "FLOOR-UNCOUNTED"; return 0; fi
  echo "THEATER round-1 flagged 0 and loop did no real work (no prompt evolution)"; return 1
}

# --- skill-name shadowing (M4 collision, 2026-11-01) -----------------------
# A personal claude.ai skill syncs into ~/.claude/skills/synced/<bucket>/<name>/
# and loads as `anthropic-skills:<name>`. Same body as the student's project
# skill → content greps can't tell which copy fired. tests/skill-shadow.test.sh
a101_shadow_skills() {               # $1=skill name, $2=skills dir (default user scope)
  local name="$1" dir="${2:-${CLAUDE_RUNNER_SKILLS_DIR:-$HOME/.claude/skills}}" d
  [[ -d "$dir/$name" ]] && echo "$dir/$name"
  for d in "$dir"/synced/*/"$name"; do [[ -d "$d" ]] && echo "$d"; done
  return 0
}

assert_skill_not_shadowed() {        # $1=label $2=transcript $3=skill name
  local label="$1" transcript="$2" name="$3"
  if grep -Eq "Skill\([A-Za-z0-9_.-]+:${name}\)" "$transcript" 2>/dev/null; then
    echo "[assert] FAIL $label: a namespaced $name loaded, not the student's project skill" >&2
    return 1
  fi
  echo "[assert] PASS $label: no namespaced $name load in transcript"
  return 0
}

a101_rewritten_path() {              # $1=transcript $2=dir prefix (e.g. module-7)
  # The file the agent says it rewrote/overwrote, else the last Write/Update/Edit
  # tool target, else the first path. tests/rewritten-path.test.sh
  local t="$1" d="$2" p
  p="$(grep -Ei "(rewrote|overwrote|rewritten)[^.]*${d}/" "$t" | grep -Eo "${d}/[A-Za-z0-9_-]+\.md" | tail -1)"
  [[ -n "$p" ]] || p="$(grep -E "(Write|Update|Edit)\(${d}/" "$t" | grep -Eo "${d}/[A-Za-z0-9_-]+\.md" | tail -1)"
  [[ -n "$p" ]] || p="$(grep -Eo "${d}/[A-Za-z0-9_-]+\.md" "$t" | head -1)"
  printf '%s\n' "$p"
}

# ---- Solo module (open edition) helpers — tests/a101-solo.test.sh ----------
a101_student_writes() {              # $1=training dir $2=relative dest $3=source file
  # A file the student writes by hand (module-7/brief.md). Relative, inside the
  # dir, never over an existing file: an agent-written file stays the agent's.
  local cwd="$1" dest="$2" src="$3"
  [[ "$dest" != /* && "$dest" != *..* ]] || { echo "[a101] student-writes: $dest must be a relative path inside the training dir" >&2; return 1; }
  [[ -f "$src" ]] || { echo "[a101] student-writes: missing source $src" >&2; return 1; }
  [[ ! -e "$cwd/$dest" ]] || { echo "[a101] student-writes: $dest already exists" >&2; return 1; }
  mkdir -p "$(dirname "$cwd/$dest")" && cp "$src" "$cwd/$dest" && echo "[a101] student wrote $dest"
}
a101_list_agents() {                 # $1=agents dir -> sorted agent .md paths
  find "$1" -maxdepth 1 -type f -name '*.md' 2>/dev/null | sort
}
a101_new_agent() {                   # $1=agents dir $2=list from before -> first agent not in it
  comm -13 "$2" <(a101_list_agents "$1") | head -1
}
a101_rewritten_prior_agent() {       # $1=agents dir $2=list from before $3=epoch base -> a prior agent written since base
  local f
  while IFS= read -r f; do
    [[ -f "$f" ]] || continue
    (( $(stat -c %Y "$f" 2>/dev/null || stat -f %m "$f") >= $3 )) && { printf '%s\n' "$f"; return 0; }
  done < "$2"
  return 0
}

a101_student_plants_answer() {       # $1=file with ## Answer $2=plant text file
  # The student writes test lines into the ## Answer of their own frozen copy
  # (M5 plants; tests/a101-freeze-chain.test.sh). Once, at the end of the section.
  local f="$1" p="$2" first
  [[ -f "$f" && -f "$p" ]] || { echo "[a101] plant: missing $f or $p" >&2; return 1; }
  grep -q '^## Answer' "$f" || { echo "[a101] plant: no ## Answer in $f" >&2; return 1; }
  first="$(head -1 "$p")"
  grep -qF "$first" "$f" && { echo "[a101] plant: already planted in $f" >&2; return 1; }
  awk -v pf="$p" '
    function plant(){ while ((getline l < pf) > 0) print l; print ""; done=1 }
    /^## Answer/ { inans=1; print; next }
    inans && /^## / && !done { plant(); inans=0 }
    { print }
    END { if (inans && !done) { print ""; plant() } }' "$f" > "$f.plant.$$" && mv "$f.plant.$$" "$f"
  echo "[a101] student planted $(wc -l < "$p" | tr -d ' ') line(s) into ## Answer of ${f##*/}"
}

a101_flagged_count() {               # $1=judgment.md -> flagged count, blank if none (tests/m6-flag-count.test.sh)
  [[ -f "$1" ]] || return 0
  awk '
    NF {
      line = tolower($0)
      if (match(line, /flagged:? *[0-9]+|[0-9]+ (claims? )?flagged/)) {
        tally = substr(line, RSTART, RLENGTH)
        gsub(/[^0-9]/, "", tally)
        print tally; numeric = 1; exit
      }
      lines++
      zero = line ~ /^[[:space:]]*no (flags|(in-scope )?claims flagged)[.]?[[:space:]]*$/
    }
    END { if (!numeric && lines == 1 && zero) print 0 }
  ' "$1"
}
a101_last_judged_round() {           # $1=runs dir -> last round-N folder holding a judgment.md
  local d name number highest=-1 last=""
  for d in "$1"/round-*; do
    name="${d##*/}"
    [[ "$name" =~ ^round-([0-9]+)$ && -f "$d/judgment.md" ]] || continue
    number=$((10#${BASH_REMATCH[1]}))
    if (( number > highest )); then highest=$number; last="$d"; fi
  done
  printf '%s\n' "$last"
}
a101_agent_reads_memory() {          # $1=agent file -> 0 if a line points it at memory/ without forbidding it
  grep -E '(^|[^a-z-])memory/' "$1" 2>/dev/null | grep -viqE "(do not|don't|never|not|no) (read|use|open|touch|cite)|nothing from"
}
