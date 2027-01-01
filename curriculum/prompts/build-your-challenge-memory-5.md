---
key: build-your-challenge-memory-5
dest: Claude Code
runtime: any
origin: exercises/build-your-challenge-memory
requires:
  - id: challenge-memory
    source: prompt:build-your-challenge-memory-3
produces:
  - id: challenge-agent
    location: agents/<job-slug>.md
---
Help me create my first custom agent, a file in `agents/` that does one recurring job on my challenge.

Suggest jobs the agent could take off me, one bullet each, and I'll pick. Then ask me, one question at a time, what a good result looks like and what the agent must never do.

Whatever the job, the agent cites the memory file behind every claim and asks me when a source is thin.
