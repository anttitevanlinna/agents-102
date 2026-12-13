#!/usr/bin/env bash
# The second calendar input may confirm the first summary. The M1 reflection
# must appear in the artifact the next exercise consumes.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/assertions.sh"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
file="$tmp/meetings.md"
prompt="$tmp/prompt"
capture="$tmp/capture"
echo 'Monday 19:00, practice' > "$file"
echo 'I just took a screenshot of my calendar week view.' > "$prompt"
mtime="$(mtime_of "$file")"
format=tmux
check_calendar() {
  assert_calendar_fallback "$file" "$mtime" 'practice' "$capture" "$prompt" "$format"
}
must_fail() {
  if "$@" > /dev/null 2>&1; then
    echo "Expected failure: $*" >&2
    exit 1
  fi
}

# These two returns match the Codex and Claude tmux layouts.
for markers in '› •' '❯ ⏺'; do
  read -r user agent <<< "$markers"
  {
    echo "$user Earlier turn"
    echo "$agent The file is unchanged."
    echo "$user $(cat "$prompt")"
    echo '  The prompt echo mentions an unchanged file.'
    echo "$agent I cannot access that export."
    echo "$user "
  } > "$capture"
  must_fail check_calendar
  # The filler prompt arrives after the final response.
  printf '%s\n' "$user $(cat "$prompt")" "$agent Verified the five-line summary in prework/meetings.md against the text export." "$user " >> "$capture"
  [[ "$(check_calendar 2>&1)" == "[assert] PASS prework T4: existing calendar summary confirmed" ]]
done

# A clipped pane can contain an old confirmation without its turn markers.
echo "This file is unchanged." > "$capture"
must_fail check_calendar

# A single-response transport can quote a prompt with a tmux-like glyph.
format=response
printf '%s\n' '› Calendar request' "I didn't rewrite it." > "$capture"
check_calendar >/dev/null
echo "I didn't rewrite it." > "$capture"
check_calendar >/dev/null
echo 'I have not verified the summary against the export.' > "$capture"
must_fail check_calendar
mtime=0
check_calendar >/dev/null
echo 'empty unrelated note' > "$file"
must_fail check_calendar
rm "$file"
must_fail check_calendar

for kit in "$HERE"/../fixtures/agents-101-{synthetic,finnish-psychologist}; do
  answer="$(cat "$kit/answers/m1-changed-most.txt")"
  trace="$tmp/context-trace.md"
  printf '%s\n' 'Earlier claims' 'Current lines' "$answer" '' > "$trace"
  assert_context_trace "$trace" "$answer" >/dev/null
  echo 'Something the model added.' >> "$trace"
  must_fail assert_context_trace "$trace" "$answer"
  for changed in "$answer Extra words." "The participant said: $answer" "$(tr '[:upper:]' '[:lower:]' <<< "$answer")"; do
    printf '%s\n' 'Earlier claims' "$changed" > "$trace"
    must_fail assert_context_trace "$trace" "$answer"
  done
  printf '%s\n' 'Earlier claims' "> “$answer”" > "$trace"
  assert_context_trace "$trace" "$answer" >/dev/null
  echo "$answer" > "$trace"
  must_fail assert_context_trace "$trace" "$answer"
  rm "$trace"
  must_fail assert_context_trace "$trace" "$answer"
done

report="$tmp/policy-report.md"
check_policy() { assert_policy_violation_row M4 "$report" 'player contacts|GDPR-2'; }
cat > "$report" <<'REPORT'
Violating rows: none established.
| Rule | Description | Verdict | Evidence |
| --- | --- | --- | --- |
| GDPR-2 | Unnecessary player contacts | I can't tell | Potentially violating if these are real. |
REPORT
must_fail check_policy
echo '| AI-1 | Approved scope | **Violating** | No approval. |' >> "$report"
must_fail check_policy
echo '| GDPR-2 | Unnecessary player contacts | violating (unconfirmed) | Pending evidence. |' >> "$report"
must_fail check_policy
echo '| GDPR-2 | Unnecessary player contacts | **Violating (minor)** | Named contacts. |' >> "$report"
check_policy >/dev/null

# An extra leading index and a Markdown-escaped pipe do not move the verdict.
cat > "$report" <<'REPORT'
| # | Rule | Description | Verdict | Evidence |
| --- | --- | --- | --- | --- |
| 14 | GDPR-2 | Check a \| b | Violating | Named contacts. |
REPORT
check_policy >/dev/null
# GFM permits the outer pipes on the header and data rows independently.
cat > "$report" <<'REPORT'
Rule | Verdict | Evidence
--- | --- | ---
| GDPR-2 | Violating | Named contacts. |
REPORT
check_policy >/dev/null
cat > "$report" <<'REPORT'
| Rule | Verdict | Evidence |
| --- | --- | --- |
GDPR-2 | I can't tell | Violating
REPORT
must_fail check_policy
echo 'GDPR-2 may be violating.' > "$report"
must_fail check_policy

echo 'PASS: calendar confirmation, participant reflection and affirmative policy-verdict rows'
