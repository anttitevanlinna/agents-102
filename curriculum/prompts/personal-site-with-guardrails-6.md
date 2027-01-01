---
key: personal-site-with-guardrails-6
dest: Claude Code
runtime: any
origin: exercises/personal-site-with-guardrails
requires:
  - id: m1-site
    source: prompt:personal-site-with-guardrails-4
produces:
  - id: m1-brand-rules
    location: module-1/personal-brand-generation.md
    note: portable generation rules distilled from the decisions made across this exercise
callouts:
  - at: Write a rules file
    say: The rules come from your session. Left alone, the agent writes general advice.
---
Write a rules file I can give an agent for the next personal-brand job: a colleague's bio, a team page, a client one-pager. Take the rules from what we did in this session, not from general advice.

Save it as `module-1/personal-brand-generation.md`. Then show me the three strongest rules and tell me what you weren't sure about.
