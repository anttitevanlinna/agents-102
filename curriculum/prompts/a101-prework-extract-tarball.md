---
key: a101-prework-extract-tarball
dest: Claude Code
runtime: any
origin: agents-101/prework
requires:
  - id: starter-tarball
    source: external
produces:
  - id: working-tree-scaffold
    location: working dir (CLAUDE.md, prework/, memory/, sources/, agents/, module-4/policies/)
    consumed-by:
      - module:getting-going
      - module:building-agent-systems
      - module:multi-agent-systems
      - module:security
---

Download the course files from <CONTENT_URL> and unpack them in this folder. Then show me what's in it.

<!-- maintainer -->

Approval: Antti 2026-12-31, prompt walk card 1 ("should be in planted claude.md and not in prompt. Otherwise OK"). Cue line for prework/course-navigation.md ships as `CLAUDE.md` in the handbook editions' starter archive; a blocked download is the agent's to explain, and the page under the prompt gives the by-hand route.
