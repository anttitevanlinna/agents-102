---
key: apt101-d1-curate-sources
dest: Claude Code
runtime: any
origin: exercises/apt101-build-your-product-memory
requires:
  - id: challenge-md
    source: prompt:apt101-d1-pin-the-bet
  - id: curation-seed
    source: prompt:apt101-d1-scout-the-material
produces:
  - id: curation-plan
    location: scrollback
    note: agreed source plan used by the next prompt
callouts:
  - at: Two rules for the plan
    say: You decide what the agent may read. The agent asks before taking more.
---
I'm building a knowledge memory for one specific challenge I'm working on. Do this in three steps:

1. Check what connectors are enabled right now. Name the ones you can reach (wiki, docs, storage, chat, email) and the ones that would be useful but aren't connected.

2. Then ask me where my work material lives: my team's wiki (whatever the tool), my shared drives and docs, email threads, chat channels, personal notes, favourite practitioner blogs. Get specific: tool names, the 2–3 most relevant spaces/folders, the people I've been talking to about this challenge.
   Ask one question at a time. Wait for my answer before asking the next. Do not show me the question list.

3. Then propose a curation plan covering three kinds of material: (a) internal knowledge: which searches in which tools, (b) recent work: which threads, folders, decks, (c) outside-in: 2–3 working practitioners or specific articles worth reading (not vendor blogs).

Two rules for the plan. First: only recommend sources I would feel comfortable sharing with an LLM today. If something is likely to be sensitive (board material, personal emails, customer data, HR records), flag it as "skip for now" and leave it out of the plan. Second: curate only the paths and spaces I actually name. If you spot nearby material I didn't name (a sibling folder, other files in the same drive), list what you see and ask before including any of it. Never pull it in on your own. I'll push back where the plan is off.
