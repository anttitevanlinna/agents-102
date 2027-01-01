---
key: build-your-challenge-memory-4
dest: Claude Code
runtime: any
origin: exercises/build-your-challenge-memory
requires:
  - id: challenge-memory
    source: prompt:build-your-challenge-memory-3
produces:
  - id: memory-weakest-claims
    location: scrollback
---
Pick the top 3 weakest claims in the memory: the most generic ones, the kind anyone with this problem could say. Show me each one and how you'd sharpen it for my challenge.
