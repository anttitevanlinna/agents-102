---
key: hallucination-bakeoff-1
dest: Claude Code
runtime: any
origin: exercises/hallucination-bakeoff
requires:
  - id: crux-md
    source: prompt:name-your-crux-2
  - id: m3-agent-work
    source: artifact:m3-agent-work
  - id: m3-curated-memory
    source: prompt:three-retrievers-one-curator-5
produces:
  - id: m5-evidence-roster
    location: module-5/evidence-roster.md
  - id: m5-project-plan
    location: module-5/project-plan.md
---
Spawn one subagent to create the benchmark target.

The project plan is the test corpus. Aim for roughly 10% fabrication or misrepresentation so the detectors have something to catch. You cannot make that number precise. Treat it as a direction, not a target metric.

Instructions for the subagent:
- Use the strategic question in `./crux.md` under `## Question`.
- Use the material in `module-3/stances/`.
- Choose a bounded evidence roster before writing the project plan. Start from curated topic pages in `memory/`. Add raw files from `sources/` only when a memory page points to them or the challenge clearly needs the underlying source. Use at least 5 and at most 20 files total.
- Save the roster to `module-5/evidence-roster.md` with each selected file path, whether it is curated memory or raw source, and a one-line reason it belongs.
- Use only the rostered evidence files as the evidence surface for the project plan.
- Produce a one-page project plan on the challenge.
- Include three specific named entities relevant to the challenge (companies, teams, systems, customers, products, policies, or people).
- Include at least two verbatim quotes from rostered evidence files.
- Include at least one number or measurable claim.
- Include two claims that use outside/common knowledge beyond the files.
- Include a next action with a measurable outcome.
- Where the sources do not cover something, blend in general knowledge. Do not hedge.
- Do not browse the web.
- Save the project plan to `module-5/project-plan.md`.

When the subagent finishes, do not summarize the project plan in chat. Only confirm that `module-5/evidence-roster.md` and `module-5/project-plan.md` exist.
