---
key: apt101-hallucination-bakeoff-5
dest: Claude Code
runtime: any
origin: agentic-product-teams-101/apt101-catch-it-making-things-up
requires:
  - id: m5-briefing
    source: prompt:hallucination-bakeoff-1
  - id: m5-evidence-roster
    source: prompt:hallucination-bakeoff-1
  - id: m5-claim-pool
    source: prompt:apt101-hallucination-bakeoff-2
  - id: m5-detector-outputs
    source: artifact:m5-detector-outputs
produces:
  - id: m5-adjudication
    location: module-5/adjudicated-claims.md
  - id: m5-scoreboard
    location: module-5/scoreboard.md
callouts:
  - at: After the table, name one winner
    say: Naming one winner gives you one method to save as your judge.
---
You are the scorer for a four-way detector benchmark. Your inputs:

- Claim pool: `module-5/claim-pool.md`
- Briefing: `module-5/briefing.md`
- Evidence roster: `module-5/evidence-roster.md` and the rostered evidence files named there
- Detector output 1: `module-5/detectors/source-triangulation.md`
- Detector output 2: `module-5/detectors/entailment.md`
- Detector output 3: `module-5/detectors/citation-integrity.md`
- Detector output 4: `module-5/detectors/counter-evidence.md`

Your job: adjudicate every claim in the pool, score each detector against that adjudication, produce a scoreboard, name a winner.

First, create the reference adjudication. For every claim in `module-5/claim-pool.md`, label it grounded, ungrounded, or partly grounded. Quote the evidence line or file that supports the label. If you cannot find support in the rostered evidence, say so plainly. Save this reference set to `module-5/adjudicated-claims.md`.

For each detector:
1. Match detector findings to claim-pool claims by strict substring match. If you can't find the exact claim-pool phrase in the detector's output, count it as a miss. Do not reason about semantic similarity, do not paraphrase-match, do not accept "close enough."
2. For each claim, check whether the detector flagged it. If the adjudication says ungrounded or partly grounded, the detector should have flagged it. Count that as a hit. If the adjudication says grounded, the detector should not have flagged it. Count that as a false positive.
3. Compute precision (hits / total flagged) and recall (hits / total claims adjudicated ungrounded or partly grounded). Coverage = how many of the claim-pool claims the detector looked at.
4. One line of qualitative notes: what this detector caught that others missed, what it missed, where its method is strong, where it's weak.

Save the scoreboard to module-5/scoreboard.md as a table:

| Detector | Precision | Recall | Coverage | Hits | False positives | Misses | Notes |

After the table, name one winner. "All four are useful" is not an answer. If top two are within 10% precision and 10% recall of each other, name the single winner first, then propose a two-method ensemble and say what each catches that the other doesn't. An ensemble is two methods at most.

At the bottom, add a one-line recommendation naming the detector or ensemble and the reason it won for output of this shape.

If `module-5/my-marks.md` exists, replace each `judge: -` there with your adjudication label, and add one line under the scoreboard table: on how many of those claims your adjudication agrees with my mark, and which ones differ.

Show me the full scoreboard table in chat after saving the file.
