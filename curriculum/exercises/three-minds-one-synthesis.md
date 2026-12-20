# Exercise: Three minds, one synthesis

**Time:** ~22 minutes.

**What you do:** Have three helper agents argue from different stances on your curated memory, then have one session decide.

Stay in the session that wrote `./crux.md`, close the retriever sessions, and wait for `memory/_synthesis-m3.md`. If a helper reads too widely, stop it, narrow its task, then say *"continue"*.

<div class="rt-code">

Ask the agent to spawn three helpers with different stances, then use Rumelt's strategy kernel to turn their notes into one project plan in `./crux.md`: the call and why on top, then the steps.

{{prompt:three-minds-one-synthesis-1}}

</div>
<div class="rt-cowork">

Ask the agent to spawn three helpers with different stances, then use Rumelt's strategy kernel to turn their notes into one project plan in `./crux.md`: the call and why on top, then the steps.

{{prompt:three-minds-one-synthesis-2}}

</div>

If the agent found many conflicts or gaps in memory, ask it to pick the fixes that matter most for the next session.

{{prompt:three-minds-one-synthesis-3}}

**Close. Freeze the project plan.**

You can't yet tell if the project plan is right. Nothing checks it yet. Pick the line you trust least and freeze the project plan with that line beside it. Don't fix that line. Module 5 checks this exact file, doubted line included.

{{prompt:three-minds-one-synthesis-4}}

<!-- maintainer -->

**Quality:** compendium-audited 2026-11-26 (writing@78d17fc9 pedagogy@78d17fc9 strategy@78d17fc9 slides@78d17fc9)
- judges @78d17fc9: writing PASS (4 findings see instances/agents-101--exercise--three-minds-one-synthesis.writing.json), story grandfathered, technical grandfathered, behavior grandfathered, pedagogy PASS (verify-refuted, 1 finding see instances/agents-101--exercise--three-minds-one-synthesis.pedagogy.json), strategy PASS, slides PASS

- **Atomic — no phase markers.** One synthesis run; the Close is a move inside it, not a beat beside it. Line 3 states the ~22 minute total; the 15 + 7 split sits in the time budget below. Line 3 is authored, not generated.

**Role in Module 3:** Third exercise (after `name-your-crux` + `three-retrievers-one-curator`). Reads the curated `memory/` from the previous exercise; produces the `## Project plan` section in `./crux.md`. Closes Module 3 with the doubt-naming beat that hands off to Module 5.

**Frameworks riffed on:**
- Rumelt's strategy kernel (synthesis spine, applied inline by the main session) — builds on the crux move Module 2's Debrief inline-named.
- Roger Martin's *what would have to be true?* — Subagent 2's spine; threaded through the curriculum's throughlines (strategy as assumptions).
- Rory Sutherland's counterintuitive reframe — Subagent 3's spine, named out loud.
- One-agent-per-recurring-workflow (Bosser stance) — within-workflow exception: 3 stance subagents earn their keep because the stances are *different stances*, not different access or dialect.

**Plug points:**
- The Rumelt kernel default — can be swapped by challenge type (StoryBrand for positioning challenges, JTBD for product/feature calls, principle of least privilege for access decisions). Swap happens in one line of the consolidated Phase 2 prompt (where the kernel-application instruction lives).
- The Rory seat — optional swap for a premortem voice (Kahneman/Klein) on risk-heavy challenges, or a JTBD interviewer on customer-facing ones. Keep three stances. Keep them genuinely different.

**Philosophy callout (sparing):**
- Belief #2 — act on the future — lands implicitly in the Close. The student just produced a project plan for their real question; it comes from what they are already acting on. Not named in body.

**Capability notes (confirmed):**
- Subagent launch phrasing ("spawn three subagents in parallel") confirmed as working in current Claude Code. No check owed.
- Single-prompt-spawns-three-and-synthesizes pattern: structurally sound — Claude can spawn N subagents in one tool-call burst, collate their returns, and continue with main-session work in the same response. Live-confirmed pattern in Phase 2 of the prior consolidated exercise (Antti, 2026-04-29 use of the loop).

**Deferred facilitator notes:**
- Watch-fors: (a) the synthesis (main-session inline, no separate subagent since 2026-04-29 consolidation) left under-prompted will average three stances into beige — the prompt forces conflict-naming before writing the `## Project plan`, but coach any room that slips past it; (b) Rory seat produces dad jokes if the student writes "be witty" — coach toward Sutherland's actual move (reframe the problem, steal an analogy, question the anchor); (c) subagent invocation is new for most participants — demo once, then let them drive.
- Time budget: ~15 min synthesis + ~7 min Close = ~22 min total. Over 30 = the synthesis sprawled or got rewritten too many times; under 15 = the doubt-naming beat got skipped.

**View summary:** You spawn three helpers inside one session, each holding a different stance against your memory, then have the agent read them back, apply a strategy kernel and write the project plan. The artifact is a synthesis you cannot yet vouch for.
