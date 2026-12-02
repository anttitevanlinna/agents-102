---
key: eval-loop-1
dest: Claude Code
runtime: any
origin: exercises/eval-loop
requires:
  - id: crux-md
    source: prompt:name-your-crux-2
  - id: m3-curated-memory
    source: prompt:three-retrievers-one-curator-5
  - id: groundedness-judge
    source: prompt:hallucination-bakeoff-8
  - id: m3-project-plan-baseline
    source: prompt:three-minds-one-synthesis-4
  - id: m5-baseline-score
    source: prompt:hallucination-bakeoff-9
produces:
  - id: generation-tactic
    location: ./generation-tactic.md
  - id: m6-round-0
    location: module-6/runs/round-0/judgment.md
  - id: m6-remarks
    location: ./remarks.md
    note: my answer to whether I would mail the project plan to my team now
callouts:
  - at: Score my baseline project plan
    say: Round 0 is the number every later round is compared with.
  - at: Write ./generation-tactic.md
    say: A rule that names its miss can be cut when the miss is gone.
---
Three things, in order.

1. Score my baseline project plan. If module-3/project-plan-baseline.md is missing, stop and tell me. Otherwise dispatch a judge subagent that reads only these: judges/groundedness-judge.md, ./crux.md without its ## Project plan section, memory/, and the ## Project plan section of module-3/project-plan-baseline.md. It writes module-6/runs/round-0/judgment.md. Count the claims judged and the claims flagged yourself.

2. If module-5/baseline-score.md exists, put its counts of claims judged and flagged beside today's. Any difference on the same project plan is a first read of the judge's own noise; say how big it is.

3. Write ./generation-tactic.md from that judgment. It instructs a generator to produce a fresh one-page project plan on the question in ./crux.md, working from ./crux.md without its ## Project plan section and from memory/. Give it one rule for each kind of miss the judge flagged, and have each rule name the miss it prevents. Keep it short enough that a generator will follow it.

Then tell me in five lines: claims judged and flagged in the baseline project plan, the earlier count beside it, whether the line I doubted in that project plan was flagged, the rule the judgment most clearly asks for, and one claim the judge could not check from the files.

Then ask me whether I would mail this project plan to my team now, and if not, why. Save my answer word for word to ./remarks.md.
