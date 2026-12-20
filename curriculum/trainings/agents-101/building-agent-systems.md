# Building Agent Systems

## Big Idea
A system remembers, grows, and compounds around the one thing you need to make progress on. Chat can't.

## Prework

[Module 2 prework](lectures/module-2-prework.md). (1) Bring a live challenge. (2) Optional: connect your work wiki or document store. (3) <span class="rt-code">Plan-mode primer.</span><span class="rt-cowork">Plan-first primer.</span> (4) Karpathy's LLM Wiki post. (5) Optional: Lindenberg memory-architecture piece.

## What You'll Learn
After this module, you will be able to:
- **Create** agent memory
- **Create** an agent
- **Schedule** an agent
- **Review** an agent's plan

## Start here

Start a fresh session or task at `~/Documents/agents-101/`. The new session does not see Module 1's conversation.

Your `memory/`, `sources/` and `agents/` folders are empty from prework, and you will not need Module 1's files. The agent writes your <span class="rt-claude-skills">`CLAUDE.md`</span><span class="rt-agent-skills">`AGENTS.md`</span> in the Debrief.

**The question, to you:** what's the difference between asking an agent a question and having an agent keep a knowledge base that every later agent reads?

## Name the challenge you're carrying

Which challenge of yours isn't solved yet? Pick a challenge, not a task. You'll build a memory around it.

Suppose everything you've read and drafted on that challenge sat in a memory an agent could read and sharpen. What would change at work?

Connectors let the agent combine pieces that live in different places, such as a wiki page and an email thread.

[Demo: 1st scheduled agent](lectures/first-scheduled-agent.md)

[Exercise: Name your next big challenge](exercises/name-your-challenge.md)

Keep the same session running. The agent still has your challenge in the conversation.

[Exercise: Build your challenge memory](exercises/build-your-challenge-memory.md)

[Lecture: Compounding](lectures/compounding.md)

## Debrief

Five minutes. The agent reviews the session and writes **the first <span class="rt-claude-skills">`CLAUDE.md`</span><span class="rt-agent-skills">`AGENTS.md`</span> in this directory**: the rules every agent here reads, drawn from what worked, what went wrong and what you had to repeat.

{{prompt:a101-m2-debrief-claude-md}}

## Push back on the summary

Push back on anything in the agent's summary that doesn't match your sense of the work. *"Keep the draft I accepted as an example, beside the fixes."* *"You missed the bit where we had to regenerate three times because of X."*

Look for what the agent left out. A summary that names three rules and skips the messy part, where you had to ask twice, is missing the rule you need most.

## Fix the output, then fix the rule

> Your agent is "right" when it works. If the same miss comes back when you ask again, the agent lacks context: sharpen the memory, tighten a rule or rewrite the prompt. You find the next mistakes by using the system and watching where it goes wrong.

Finding a miss and fixing its cause is continuous improvement, done by hand.

## The model will change under this

The model will be replaced. Your memory stays.

Your folder holds your challenge, your sources and your rules. A better model reads your folder better.

## Key Concepts
- A system compounds around your challenge: each new source sharpens what is already there. A chat starts from zero.
- A system is persistence plus automation.
- Three layers in plain text: untouched raw sources, a memory the agent sharpens, a rules file.

## Bring to Module 3

**Bring a daily agent, scheduled, with a week of observation behind it.** It reads your challenge memory. In Module 3, several agents work on that same memory.

[Schedule your personal agent](exercises/personal-agent-homework.md)

## Pre-reads before Module 3

[Agent Trigger List, After Module 2](trainings/agents-101/supplementary/agent-trigger-list.md#after-module-2-start-noticing-trigger-moments), for noticing when work should call the agent. [What is an Agent](../../trainings/agents-101/supplementary/what-is-an-agent.md): tools, memory, context.

[Before Module 3](exercises/module-3-prework.md)

Save the run, then end this session.

## Next
Before the next module, have the agent build a few more agents you need. Pick by pain: a task you keep doing manually. Meeting prep and calendar triage are fine starters. Keep the first version proposal-only: the agent drafts, ranks, or prepares; you decide what leaves the system.

<!-- maintainer -->

**Quality:** compendium-audited 2026-12-20 (writing@28df95cf story@78d17fc9 technical@78d17fc9 behavior@cf4fd816 pedagogy@78d17fc9 strategy@78d17fc9 slides@28df95cf)
- judges @28df95cf: writing PASS (5 findings see instances/agents-101--module--building-agent-systems.writing.json), story PASS, technical PASS (verify-refuted), behavior PASS, pedagogy PASS, strategy PASS, slides PASS (1 finding see instances/agents-101--module--building-agent-systems.slides.json)
- cross_module @12bf0d81: PASS — set=[prework,getting-going,building-agent-systems,multi-agent-systems,security,output-quality,evaluations,personal-to-team,agents-building-agents]
- cross_module @28df95cf: PASS — set=[prework,getting-going,building-agent-systems,multi-agent-systems,security,output-quality,evaluations,agents-building-agents-solo]; 7 pairs, 0 blocking, 3 findings see instances/agents-101--module-set--agents-101-open-edition.cross_module.json

**Red thread (2026-11-13, Antti).** "It is not to add sentences. It is to align on common theme. Say it in different ways without adding more content." Added openers, four-ideas slides and own-agent callouts were tried and removed the same evening. Align existing lines; add none.

**Key Concepts minimal (2026-09-24, Antti-directed).** A glance list of handles, nothing born here: every law on it is earned in the lecture that follows the exercise, `compounding.md`.

**Story blend, M2 Debrief (2026-09-23).** Two subsection headers after the Debrief prompt, per `module-design/a101-story-proposals/blend.md` § Titles, M2. `Fix the output, then fix the rule` sits over the watching-where-it-bends prose: the body already runs that order (push back on the output, then turn the miss into a line of context) and the verb header states it. `The model will change under this` carries the blend's seed for the model-rotates learning: *the model will change under this; the memory will not*. It stays a statement about what the student now owns and asks no question; the question it seeds belongs to the last module.

**Mood target:** Satisfied compounding — the student sees a living system around the challenge, not a folder-setup exercise.

**Push-back moves / Watch-fors / Decision points:** [M2 run sheet](trainer-modules.md#m2-glance) owns the live cues, recovery paths, protected beats, and cut order.

**Opening connector demo (trainer, 5 min):** Place after the opening questions and before `Name your next big challenge`. Use non-sensitive trainer material. Ask Claude to answer one small work question by checking two connected systems and the open web: for example, a wiki page, a recent document or meeting note, and one outside source. The point is not the answer. The point is the moment where Claude combines clues that normally live in separate places.

**Meta (trainer):**
- **Transitions:** connector demo 5 @start "Opening connector demo" · debrief 5 @end "Debrief" · bridge 3 @end "Bridge"
- **Where these numbers come from:** connector demo from this block's own "(trainer, 5 min)"; debrief from the body ("Five minutes."). Every beat here has no file of its own, so nothing else prices it.
- **Charge:** personal-agent-homework 0 — the 35-minute setup is completed between sittings so Module 3 opens on a week of observation.
- **Charge:** module-3-prework 0 — same: inlined for findability, read between sittings.
- **Primary Bloom's level:** Apply → Analyze
- **Prework time:** 30-35 minutes. Challenge choice 5, connector check 5, plan-mode or plan-first primer 15, Karpathy 5-10.
- **Materials (trainer):** Module 2 zip that unpacks into the student's working directory — empty `sources/` (participant fills via curation on class day — no pre-load), empty `memory/`, and empty `agents/`. No root `CLAUDE.md` ships; the student creates it in the Debrief. Five-minute connector demo uses non-sensitive trainer material across two connected systems plus one outside source. Phase 3's second batch comes from the participant themselves — they find another piece of material mid-exercise. No trainer injection; the three-minute "go find more" loop is part of the lesson.
- **Plug points:** Each participant's own live challenge + curated sources from their Confluence / Office365 / internet. Sponsor pre-agreement: Confluence & Office365 connector access for the cohort; acceptance that the shape (not the substance) of challenges may be shared in the room.

**Artefact contracts**
| Artefact | Stable identifier | Produced by | Consumed by |
|---|---|---|---|
| Challenge file | `./challenge.md` | M2 challenge-naming exercise | M3 crux work; M5-M6 project plan/eval targets; M8 sponsor-challenge contrast |
| Sources folder | `sources/` | M2 source curation | M3 retrieval/synthesis; M5 benchmark evidence; M6 eval loop; M7-M8 extension work |
| Challenge memory | `memory/` | M2 memory build and updates | M3-M8 as the curated context layer |
| Custom agent files | `agents/` | M2 agent-system build | M3-M8 as reusable workers and extension targets |
| Root rules file | `./CLAUDE.md` | M2 Debrief | M3-M8 fresh sessions as durable operating memory |

**Plug Points (trainer):**
- **Each participant's own live challenge.** The exercises are structurally the same across people. What changes is what's inside the memory.
- **Sources must be readable by agents** (text, markdown, PDF, structured data) — Confluence and Office365 connector access arranged with the sponsor before training day.
