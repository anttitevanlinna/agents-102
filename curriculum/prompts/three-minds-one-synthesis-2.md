---
key: three-minds-one-synthesis-2
dest: Claude Code
runtime: cowork
origin: exercises/three-minds-one-synthesis
requires:
  - id: crux-md
    source: prompt:name-your-crux-2
  - id: m3-curated-memory
    source: prompt:three-retrievers-one-curator-5
produces:
  - id: m3-agent-work
    location: module-3/stances/
    note: Cowork runtime variant of the stance and synthesis work
callouts:
  - at: Spawn three agents in parallel
    say: Three agents with different stances disagree where one agent would settle early.
  - at: When the three return
    say: Unsummarised notes let you see the disagreement before it is blended away.
---
Start dispatching immediately. No plan or preamble.

Spawn three agents in parallel, each with a different stance. Each reads my curated memory/ (the layer the previous exercise integrated the retrievals into) and writes a short note (under 200 words) to module-3/stances/.

Agent 1: Backward-from-end planner. Imagine the outcome we want in 12 months. Work backwards. What must be true by month 9, month 6, month 3, next week? What's the first move?

Agent 2: Assumption experimenter. Roger Martin's test: for the most attractive option, what would have to be true for it to work? List the load-bearing assumptions. For each, name the cheapest test that could kill it within a week.

Agent 3: Counterintuitive reframer. What's the obvious answer here? Now, what's the reframe? Question the framing of the question itself. Steal an analogy from an unrelated field. Which bias is operating, and what happens if we invert it? (Be sharp, not glib.)

When the three return, show me the stances side by side, unsummarised, so I read them as three voices. Tell me where memory had conflicts or gaps that weakened any stance.

Then synthesize the three stances into a one-page project plan for my team. It opens with the call on my question and why, then lists 3–5 steps that follow from the call. That is Rumelt's strategy kernel: the call is his guiding policy, the why is his diagnosis in plain language, and the steps are his coherent actions. Append only a new `## Project plan` section to ./crux.md; do not modify existing sections. In chat, name where the three stances disagreed and which one you sided with and why; don't smooth the disagreement. Show me before saving.
