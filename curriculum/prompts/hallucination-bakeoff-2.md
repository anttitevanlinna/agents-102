---
key: hallucination-bakeoff-2
dest: Claude Code
runtime: any
origin: exercises/hallucination-bakeoff
requires:
  - id: m5-project-plan
    source: prompt:hallucination-bakeoff-1-frozen
produces:
  - id: m5-claim-pool
    location: module-5/claim-pool.md
callouts:
  - at: Do not judge whether
    say: If the agent judged while collecting, it would pick the claims it can verify.
---
Open `module-5/project-plan.md`. Extract 30 varied claims from the project plan, or every claim if it holds fewer.

Use short verbatim excerpts from the project plan wherever possible, so later detector findings can be matched back to the project plan. Include a mix of claim shapes:
- numbers or measurable outcomes
- named-entity claims
- quotes or paraphrases attributed to sources
- causal claims
- comparison claims
- recommendation or next-action claims
- claims that seem obviously grounded
- claims that smell like overreach

Do not judge whether the claims are grounded yet. Do not ask me questions. Save the claim pool to `module-5/claim-pool.md`.
