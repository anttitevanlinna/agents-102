---
key: author-security-skill-3
dest: Claude Code
runtime: any
origin: exercises/author-security-skill
requires:
  - id: policy-report-raw
    source: prompt:author-security-skill-1
  - id: security-package-plan
    source: prompt:author-security-skill-2
produces:
  - id: authored-security-skill
    location: module-4/skills/agent-audit/
callouts:
  - at: Turn what we just found
    say: A skill packs the check so any later session can run it by name.
  - at: Grill me on
    say: What only you know goes into the check before it is saved.
---
Turn what we just found into a reusable security check: one skill in module-4/skills/agent-audit/ that any later session can run on this agent system.

It looks through two lenses. Policy: my company's rules in module-4/policies/ and the lines I just typed, each with a verdict and its evidence. "I can't tell" is a fair verdict. Agent security: what the agent can reach, and what it could leak or be tricked into, covering prompt injection, secrets in context, tool confusion and skill supply-chain. Agent mitigations sit on top of our normal company controls, not in place of them.

Grill me on what you need to know before you save it. Then tell me what you saved.
