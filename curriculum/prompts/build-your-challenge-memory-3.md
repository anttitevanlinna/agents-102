---
key: build-your-challenge-memory-3
dest: Claude Code
permission-mode: plan
runtime: any
origin: exercises/build-your-challenge-memory
requires:
  - id: challenge-sources
    source: prompt:build-your-challenge-memory-1
produces:
  - id: challenge-memory
    location: memory/
    note: cited topic pages plus memory/index.md
callouts:
  - at: End every claim with its source
    say: Without this rule the agent fills gaps with text that sounds right.
---
Build the memory from our sources. Start from the notes in `sources/` and open the originals when you need more. Give each big topic its own page in `memory/` with the claims that matter for my challenge. Then write `memory/index.md`, linking every page with one line on what's in it.

End every claim with its source, like `[sources/pricing-strategy.md]`, and make sure that note quotes the line behind it. No source, no claim.

Keep what's specific to us. If a competitor could have the same line in their memory, sharpen it or cut it.

When you're done, tell me where the sources disagree and what they can't answer yet.
