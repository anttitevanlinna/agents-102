---
key: name-your-crux-1
dest: Claude Code
runtime: any
origin: exercises/name-your-crux
requires:
  - id: challenge-memory
    source: prompt:build-your-challenge-memory-7
produces:
  - id: crux-md
    location: ./crux.md
---
Help me find the crux of my challenge, in Richard Rumelt's sense. The word comes from climbing: the crux is the hardest move on the route, the one that decides whether you get up at all. Rumelt uses it for the part of a challenge that matters most and that you can actually do something about. Finding it takes diagnosis: what is really going on beneath the symptoms. A crux is not a goal ("grow revenue"), not a list of problems, and not something out of reach ("the market is slow").

Read my challenge memory and where I said I was stuck in ./challenge.md. Test what I think below against both: is it the crux, or a goal, a list, a symptom or something out of my reach? If the memory points somewhere deeper, say it in one sentence and show me the lines that point there. I'll push back.

When we agree, save the crux to ./crux.md under a `## Crux` heading.

I think the crux is:
