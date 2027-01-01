---
key: build-your-challenge-memory-1
dest: Claude Code
runtime: any
origin: exercises/build-your-challenge-memory
requires:
  - id: challenge-md
    source: prompt:name-your-challenge-1
produces:
  - id: challenge-sources
    location: sources/
    note: one short note per agreed source, with link, why it matters and quoted lines
callouts:
  - at: Show me what you found
    say: You decide what goes in. The memory is only as good as what it reads.
  - at: When we agree
    say: One note per source lets every later claim point to where it came from.
---
Find me the sources for a memory about my challenge. Search everything you can reach from here: wiki, docs, mail, chat and the web. Look for people who have done this themselves, too.

Show me what you found, which ones you'd put in and why, and what you couldn't reach. I'll steer. Leave out anything sensitive: board material, personal mail, customer data, HR records.

When we agree, save a short note per source in `sources/`: the link, why it matters here and the lines we'd quote. The originals stay where they are.
