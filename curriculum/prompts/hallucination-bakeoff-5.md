---
key: hallucination-bakeoff-5
dest: Claude Code
runtime: any
origin: exercises/hallucination-bakeoff
requires:
  - id: m5-briefing
    source: prompt:hallucination-bakeoff-1-frozen
  - id: m5-evidence-roster
    source: prompt:hallucination-bakeoff-1-frozen
  - id: m5-claim-pool
    source: prompt:hallucination-bakeoff-2
  - id: m5-detector-outputs
    source: artifact:m5-detector-outputs
produces:
  - id: m5-adjudication
    location: module-5/adjudicated-claims.md
  - id: m5-scoreboard
    location: module-5/scoreboard.md
callouts:
  - at: Then mark each detector
    say: Naming one winner gives you one method to save as your judge.
---
Score the four detectors in `module-5/detectors/`. First decide yourself which claims in `module-5/claim-pool.md` are grounded in the evidence `module-5/evidence-roster.md` names, quoting the line that decides each. Save that to `module-5/adjudicated-claims.md`.

Then mark each detector against your call: precision, recall, and what it caught that the others missed. A detector gets credit only for a claim it quotes exactly. Put the table in `module-5/scoreboard.md` and name one winner. "All four are useful" is not an answer.

Then fill in your verdict beside each of my marks in `module-5/my-marks.md`, and tell me where we disagree.

Show me the table.
