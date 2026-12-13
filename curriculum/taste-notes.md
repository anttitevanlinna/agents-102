# Taste notes

Append-only stream of editorial calls made on real curriculum text. **Newest at the top.**

**What this is.** The judgement behind the cuts, kept where the reasoning survives the sentence. A rule in `check_writing.md` fires at generation time and a judge can score it. Most taste cannot be scored — it lives in the counterweights, the exceptions, the times the obvious cut was wrong. That is what this file is for.

**What belongs here**

- A call Antti made on a specific sentence, with the sentence.
- A **counterweight**: a defensible cut he refused, and why the redundancy earned its keep. These matter more than the cuts; a rule without its exceptions gets applied by an agent that has never met the room.
- A survivor worth imitating, quoted whole.
- A rewrite that failed, with what was wrong with it. Failed attempts are cheap here and expensive in a lecture.

**What does not belong here**

- Anything already firing as a numbered rule. Note the rule number instead and move on.
- Session narration, timings, commit SHAs. Git has those.
- A cut nobody argued about. If it was obvious, it teaches nothing.

**How this relates to the compendiums.** This file is upstream of them, not a replacement. An entry that recurs and can be stated as a firing rule gets promoted through `/compound` into the matching `check_*.md`; the entry stays here with a pointer, because the compendium keeps the rule and this file keeps the reason. An entry that resists promotion is not a failure — the un-promotable ones are the reason the file exists.

**Appended at wind-down** (`.claude/skills/wind-down/SKILL.md` Step 3b). Zero entries is a normal session.

---

## 2026-12-13 — Agents 101 First steps redo

Promoted: lead-in mechanics → `check_prompts.md §2` tells, now blocked by the voice lock; the download fallback → `check_platform_and_boundaries.md §55`; "prompt" and "session" → `vocabulary.md`.

### A refused cut: "Ask Claude to make a game"

The redo shortened heading 1 to "Make a game", the side-rail label. Antti: *"previous was better: Good to intro Claude making things"*. The heading is the learner's first sight of the course's claim, that Claude makes things; the three words carry the subject. The rail keeps the short label.

### Cuts he asked for

- *"The agent also adds a line to CLAUDE.md, the file Claude reads first in every session in agents-101, so it can find your place when you come back."* → *"not needed to disclose."* The prompt carries the mechanism; explaining it on the page turns a lead-in into a lesson about a file the learner has not met.
- *"Stay in the same session."* → *"not actually needed."* The learner is already there. An instruction to stay put is noise, on the calendar step too.

### Old text is not approved text

*"all in all: terrible text. Needs full redo"*, then *"Note: original had gross mistakes too"*. The first round patched what he had flagged and left old lines standing. The second round read every line against the full compendiums and found old faults: the terminal calendar step told the learner to save the screenshot into `agents-101` while its prompt says *"find the most recent screenshot on my machine"*, and the download fallback said *"drag the file"* where Safari hands over a folder.

---

## 2026-12-02 — reply length in Agents 101 prompts

Promoted: a length ask serves the student's signal, no magic numbers → `check_prompts.md §46` (2026-12-02 sentence).

### A refused cut: "under 120 words"

The four rules-file debriefs ask "tell me in 3–5 lines". Measured, the replies ran 390–470 words. Proposed swap: "in under 120 words" (tested 123–216 words, kept the evidence per change). Antti on the card: *"lines is easier to grasp for students. I assume it lands roughly in same ballpark. not better like this."* Then: *"I would like to avoid those "magic numbers""* and *"the point is actually to maximize signal for student. Not about the word counts directly."*

The prompt fence has two readers. The agent obeys a word count; the student reads it first and gets a number to police instead of a picture of the reply. "Lines" is what a student can hold. The measure that matters is how much of the reply the learner needs at that moment, not its length.

### Failed rewrites, measured

"One line each" made replies longer (545–1,013 words): the agent then lists every change. "A few short lines" also longer (474–623). Dropping the number does not shorten the reply; it removes the anchor.

---

## 2026-11-28 — Agents 101 Module 1: the site exercise made over, StoryBrand out

Promoted from this work: help with what only the learner holds ends in an offer and a wait → `check_prompts.md §52`. Already firing: a prompt that names a part gets that part appended → `check_prompts.md §47`.

### The reframe that replaced the fix

The work started as a prompt fix: stop the agent adding a section on how the learner helps colleagues. Before any wording he stopped it: *"let's talk first. Can you see the real aim of the exercise?"* The aim was never a site with the right sections. The site is the canvas and the learner's context is the paint: each thing they give repaints the whole page, from generic to theirs. Then: *"the storybrand has been quite problematic often and I'm really considering pulling. I have done this with simple 'antibranding' and Seth Godin's 'this product is for those who believe X' prompt before."* And: *"The LLM is the paintbrush. The point is making the student creative."* StoryBrand makes the reader the hero, needs a section to hold it, and takes five answers about someone else before the page moves. When a prompt keeps needing fences (*"The page stays about me… Only this one section changes"*), ask whether the thing fenced in belongs in the exercise.

### A line he asked for, and the survivor

On the hook *"I believe:"* he commented: *"Add small instruction: 'Really help me cough out an a belief that is uniquely me'??? this might improve for many who can't say it right away"*, and then *"I think you may be still able to make this nicer for prompt flow"*. A help line set above the hook made the agent write the belief itself. The survivor makes the help a step of the prompt with an end:

> First help me say X. My rough try is below. Push it until it is uniquely me: offer three sharper versions, built from my hate list and my profile, and wait for my answer.

His *"uniquely me"* stayed. The hook became *"My rough try:"*, which lowers the bar he was worried about: half a sentence is enough to start.

## 2026-11-28 — Agents 101 self-study: the way back from Cowork to the handbook

### Counterweight: fewest words on the page lost to the learner driving through the agent

Three ways back were shown, each as the learner sees it: a page button that remembers the copied prompt (built, two labels, nothing in Cowork), the learner telling Claude "Back to the handbook" (one Prework sentence plus a navigation rule in the course folder), and the longest prompts ending with a link. The recommendation was the button first, as the cheapest in words. Antti: *"option 2 is clearly the best"*. The phrase costs a sentence and a rule, and it keeps the learner in charge of the agent: they ask, the agent answers from the course folder. The button would have done the job silently, which is exactly what this course is not teaching. When word count and agency point different ways in Agents 101, agency wins. Promoted part (how the link is built): `check_platform_and_boundaries.md §53`.

## 2026-11-28 — Agents 101 prompts: fixes proposed from the full course run

Nine fixes went to Antti on one page, each answering something an agent did in the run that the prompt did not mean. He approved two. Promoted: a fix removes the fault and adds nothing → `check_prompts.md §50`; the prompt makes the choice → `check_prompts.md §1`. The sentences stay here.

### Rewrites that failed

- A retriever prompt gained *"then what it says, quoted or closely paraphrased"*, to keep the agent's own reading apart from the evidence. *"why???? just more for little value?"* and, on the line added under it, *"Not better"*. The clash it fixed cost the learner nothing.
- *"Look each one up on the web first. If you cannot, say that the name is from memory."* was added after one agent named practitioners without web access. *"Adds NO value"*. On the finding itself: *"sounds like just random cowork fail. no need to fix"*.
- *"First ask me which output to improve and which judge to use."* replaced a blank after a colon. *"There really should be no choice for student. what is this hedging?"*
- *"The mail tells my team the answer from the last round's briefing in module-6/runs/"*: *"what is this really? I could not understand."* One clause held three things the learner has never called by those names.
- A site prompt was reworded to rework a section on how the learner helps colleagues. *"NONO. THERE will be NO section named 'how I help'."* The rewrite polished a sentence whose fault was upstream: the section should not exist.

### The two he approved

Both take something out and are no longer than what they replace. The judge is no longer asked for a count line that its own file forbids: *"It writes module-6/runs/round-0/judgment.md. Count the claims judged and the claims flagged yourself."* The synthesizer loses a git command in a folder that has no git: *"List each memory file you changed by name; if fewer changed than the retrieval count, say so."*

## 2026-11-28 — Agents 101 attention design: two calls from the prompt-box work

The length reframe (*"I did not say cut. I said consider"*) and the two callout renderings that failed are in the entry below. Promoted from this work: where a prompt's why lives → `check_prompts.md §51`.

### A sentence he rewrote

For solo learners facing a long prompt, the draft said the rest of the prompt is for the agent. His version: *"glance at it. check what seems pertinent in more detail. No need to study all detail."* The draft took the prompt away from the learner. His keeps the learner as the judge of what is pertinent and lifts only the duty to study.

### A sketch from him is an input

*"Don't take my ideas as superior or right. You have much better context now."* He had sketched a few words of comment on every area of a prompt, saying what and why. What was built carries fewer: one or two callouts a prompt, none on a prompt where no why was worth a card, and each says why, never what. He approved the design (*"design OK for me"*). The callouts as written have no verdict from him yet. Weigh his sketch against the measure and say what you would build.

## 2026-11-28 — Agents 101 open edition, four days of calls (backfilled at thread close)

**Counterweight: length is something to consider, not a cut order.** On the attention-design work Antti said page length is a UX matter, then, when a pass read that as licence to shorten: *"I did not say cut. I said consider."* The fix he took was a different shape of the same text: the handbook shows a squint of each long prompt with callouts on it, and Cowork holds the full prompt. The text stayed; what the eye meets first changed.

**Counterweight: the solo edition kept its between-sittings steps.** Now `check_pedagogy.md` §39; *"that stuff was there for a reason"*.

**A failed rewrite of a slide line.** *"The same question. Two answers."* was rewritten with a verb for a slide pass. Antti: *"not better or shorter"*. A slide line changes only when the edit is clearly better and not longer.

**The student's word, not ours.** *"three lines"* became *"these three things"* in the prework note and the solo brief: the learner had not written lines, they had named things. *"beats"* became *"steps"* in the challenge memory exercise: *"steps is what student would call them"*.

**Callouts sit on the prompt, never inside it.** A callout set in the prompt box's own type would *"feel like part of the prompt"*; a full-width band means the *"prompt breaks up"*. What he accepted: white cards in body type, narrower than the grey box, laid on it.

**Judge the line as it stands.** *"???? note old was bad too"*: a new line is not good because it beats the old one. Now `check_student_facing.md` §41.

---

## 2026-11-28 — Agents 101 open edition, problem-areas review

Rule behind most calls: `check_student_facing.md` §40. These are the calls beside it.

**Antti's wording beat mine.** P5, M1 step 2: mine kept "Select all and copy."; his was *"Select all for the full page and copy."* The extra words say why (headers and sidebar are wanted), and the next line no longer has to defend it. P2: *"connect your calendar if you can"* plus *"copy-paste the full week as text"*, and "No need for 'work' word": "work calendar" or "work account" adds nothing once the job is the morning plan.

**Two reasonable fixes, both rejected for the same reason.** P4, M4 audit: "open the policy report file and find the rows it flagged" and my first rewrite both had the student looking at a file. *"both wrong. Handle by prompting not looking at files."* The working version asks the agent: "ask it which rows of the policy report it flagged, and why." When a check needs a file, the first move is a question to the agent; opening the file is the fallback.

**A sentence that read better gone.** R12: after two failed rewrites, *"this would read better without the sentence."* When two rewrites of one sentence both fail, try deleting it before writing a third.

**No exemption for onboarding.** I proposed keeping First steps' click-by-click folder steps because beginners and the home-to-M1 sims needed them. *"all in all: terrible text. Needs full redo."* Media (video, the screenshot todo) carries the "where"; text names the outcome.

**Counterweight kept.** P3, M6: the remarks went through the agent, but "read it the way the person receiving it would" stayed. Reading the briefing as its receiver is the human judgement of that module, not a file chore.

---

## 2026-11-01 — Antti's AE101 cut sessions, read as pairs

Three sessions where Antti cut AE101 himself: the 2026-08-05 line-read (about 50 one-change commits in under two hours), the 2026-08-25 Antti-called cuts, and the 2026-08-29 compaction pass (its calls and counterweights are in the 2026-08-29 entry below). 150 slide pairs, 74 of them gold: `curriculum/evals/mechanical/persona-student/runs/2026-11-01-ae101-history-cuts/`.

### What he cut

**Coined words, swapped for plain ones.** "Governor" became "question" in one heading and "concerns" in another. "Where an existing boundary fires" became "what catches problems". "Rails" became "guardrails". The "infinite chameleon" callback became "mirror". The heading "The three-pattern" became "Reference and plan". A word the training invented has to be learned before it can carry anything; the plain word carries from the first read.

**The aphorism after the point.** *"The plan is an artifact, not a feeling."* *"Never let the agent say everything."* *"That is the whole obligation."* Each closed a bullet that had already made its point, and each went. The metaphor *"the whole point of packaging is that you can leave the room"* became the literal *"the session can continue without you at the keyboard"*.

**Duty framing, swapped for permission.** *"You owe the experiment a result you can read"* became *"A result you can read is enough; you do not need a completed artifact."* *"You need to read the result and know what to change for the next session. That is the whole obligation."* became *"Read the result and decide what to change next."*

**A count, swapped for a frame the student controls.** *"The machine you just met has three behaviors that look like quirks and are not"* became *"The machine you just met can be steered. What you bring, what you build, and what you ask for all change the work."* The heading went from "One machine, three behaviors" to "The machine is steerable". The numeral was not doing memory work; the frame does stance work.

**The student's failings as examples.** *"It flatters you; it calls unfinished work progress"* left the M1 opener. Same direction as "explain the future, don't put down the current".

**Hyperbole.** "The cheapest gate you will ever run" became "a high-leverage gate". "Worth exactly as much as the gate behind it, and the gate is a claim too" became "only as trustworthy as the check that produced it". "Three shapes the verifier takes" became "can take". "Shows you what no benchmark can" became "shows how the agent handled your task and codebase".

**The slide that talks about the course.** "Every move hangs on a location" (a curriculum-meta slide), "On the map, they live in the Work phase", "Who this is for" ("answered a question nobody in the room asks"), the Antti-narrator lede and the rule-count snapshot in the build story. Each was the author's interest, not the room's.

**The third example.** The cardiologist session in the wizard demo restated what the two fact sessions already showed. Two is the dose.

**Open on the do-move.** When-a-plan-is-good now opens on the prompt the student runs; the mechanism sentence and the output preview it replaced both restated what the prompt's answer shows.

### What he added

**A clause that makes the claim true.** *"The re-send can run for hours"* gained *"If you've specified a large enough task well"*. Plan review gained *"One correction can redirect every step that follows."* About one pair in six kept the longer side, and most of those were accuracy or a named actor.

**The actor, named.** "It answers in essays" became "The LLM answers in essays". "An LLM judge is another untested component" replaced "A judge is a claim that its bar and your bar agree."

### Drift, for calibration

On 2026-07-09 he kept *"Material with a location is material you can find again later"* ("plain English here"). On 2026-08-05 he cut the slide that held it. Same shape as `tn-wall`: when an old keep and a newer cut disagree, the newer call is the taste.

### What the judges made of it

On these pairs always-shorter scores 78%, and the rules+examples judge matches it (78%). On the 08-05 line-read, which is mostly rewords, the judge scores 83% against always-shorter's 66%. The two-step gate fired 43 times and was right 3 times: inside his own cut sessions he cut orientation repeats, numerals and objection-answers freely. Counterweights are exceptions he grants on a specific line, not a class of text to protect. LLM noise is about ±5 points.

---

## 2026-11-01 — teach-back: seventeen inferred rules, marked

Antti marked seventeen rules the Taste Studio inferred from his calls: 14 agree, 3 depends, 0 wrong. The refinements he added are the part to keep.

- **Shorter by default, simple with deep theory.** *"Students anyhow need to read a lot from Claude code. Looks like simple is better. But simple with deep theory."*
- **First-person roughness, used sparingly.**
- **Depends: duplication.** It is not needed for simple routine. Repetition earns its place when it steers toward a new mindset: *"ae101 module 4 does plenty of repetition to steer to new mindset."*
- **Depends: famous names.** Use one only if most students know the term.
- **Concrete beats framework because action beats talk.** *"Cagan fails actionability… not something you can apply on next day."*
- **Verb precision.** *"'Read' implies 'read all'. Same with 'check'. Would be better to say: spot-check."*
- **Unease may stay open, but is never declared.** *"Un-ease is totally fine. But let's not declare it like that."*
- **A verdict fragment** defines the output and the shortest precondition before acting.
- **Narrate a tool only when the feature is less known.** *"claude code transcripts need explanation. Compaction not."*
- **The point line carries the why.** He calls this *"just stylistic thing in that slide format"*.
- **Handing over the discovery** is *"often speculation"*.
- **Depends: no ranking of which moments are most valuable.** The general rule: *"all modules should aim to get hands-on right asap. Most heavier theory after."*
- **Students are adults.** *"They are professional. We assume they are self-motivated. (those who are not... we don't try save/motivate)"*
- **No put-downs.** *"Putting something or someone down is the same as telling them they did something deliberately wrong. We assume they have tried their best by now."*
- **Vocabulary runs 3–6 months ahead, and is famous enough.** *"now we couldn't say hillclimb without explaining. Now we can say 'loop'."* Also: *"We teach kind of 3-6 months ahead. We curate the stuff the best are just getting repeatedly working. Plus a few staples."*
- **Neutral register.** *"Especially the LLM-invented highlights need to go."*

## 2026-11-01 — the second scar story: being ahead of time

A sparring session from 2026-10-28, now in the project files (agents-101-taste, 2026-10-28-being-ahead-of-time.md). Antti offered it as a smaller second scar story, and possibly the leading one, because it carries the feeling of being in the future before others rather than outcomes. His own lines, in order:

- *"I approach all my work with agents, compounding, outcomes and broad analysis. Pretty much everyone still approaches problems by writing confluence pages. And having meetings. Drawing diagrams. I feel I've lost common language."*
- Three colleagues started deploying an agent factory in AWS. *"I'm like: what's the capabilities you are building at? They say: we have few problems to solve."*
- A colleague named his way of working *"steering without reading all text"*. *"The volume of text is not the problem for me. agents write a lot. Still the final output can be fully precise."*
- *"I have always held the prototyping approach. 10 iterations is totally fine. They get better. Some say: if the spec is anyhow wrong, then the final output will be wrong."*
- *"It sometimes feels too inefficient and tedious to take part in the slowness of humans speccing and speculating in chats and meetings."*
- He accepted the framing that his thinking is an innovator's while his ten transformations give him early-adopter standing inside the system (Rogers, Moore).

Register note for any student-facing use: rule r14 and the frames above apply. The tedium is his feeling to own; the story must not put down people who spec and meet. The spar itself offered the fair reading: meetings are their way of iterating, and they build a sense that the outcome is theirs.

## 2026-11-01 — the scar story, dictated

The first-person incident the point-of-view score was missing. It was dictated in four parts; the raw transcript is in the project files (agents-101-taste, scar-story-raw.md). The facts, in Antti's order: at the start of 2026 he set out to redesign a whole value stream with agents, aiming for tangible business results. The slice chosen with senior leadership was the one that takes the company's flagship product to its millions of customers, a flow that runs through many teams. He built a multi-user, multi-agent system for it, the Workflow Architect. About 15 contributors mapped their own part and uploaded their own documents. A central synthesizer agent ran value stream mapping across all of it. Day one of the workshop: 12 people refined the current state. *"Everybody had fun. People bit by bit, like, learned how it works."* Day two: a smaller group reimagined the flow and reached a plausible proposal with the analysis ready for an investment decision. At the leadership meeting *"the urgency of the need and then the change had pretty much vanished. New priorities had come up… the proposal, as good as it was, got a non-decision, that it was neither yes or no."*

What he takes from it: *"I know how easy it is to analyze without the commitment to act."* Too much work in flight leaves no room to react *"when good stuff happens"*. The analysis was done by people the leadership trusted, *"but still it was not their own analysis."* *"Companies, even when we are going agentic, they work first and foremost with the human principle."*

Fit: the Module 7 fallback scar slot in `access-is-not-absorption.md` (a thing the narrator built, given to people with reason to want it, that went unused), not the Module 4 door-shaped slot.

## 2026-11-01 — Taste Studio, the reasons behind fourteen past calls

Fourteen past calls where every simulated reader picked the other side. Antti wrote the reason for each one. Raw answers: `curriculum/evals/mechanical/persona-student/taste-studio/answers-2026-11-01/`.

**The student is never put down and never left passive.** Five of the fourteen. "A guess that happens to compile" went, because *"nobody wants to hear their work is guesses."* "I decided to do the right thing" went as *"indirectly patronizing… I did not really do such a choice knowingly. Everybody struggles to see the choices."* "Nobody can hand you…" and "a gift you haven't given yet" went as patronising and passive. *"Student should never be helpless."* The root, in his words: *"The leadership I wish to have is to try explain the future. Not to put down the current. I know I hate current ways. Still: putting those down usually does not help experiment for the future."* None of the readers carry this, and the compendiums do not name it.

**Counterweight: duplication that makes the experiment land.** A repeated permission-to-test line stayed: *"gives twice the chances the student really realises this is an experiment. It also gives the why."*

**The word that carries the concept.** "Loop" beat "run": *"Looping > run in terms of what it means."* A line naming unknown unknowns stayed though longer. The limit is abstraction the student cannot picture: *"'module 3 draws a boundary' is just un-understandable and bad abstraction."*

**Fewer words, read faster.** *"Word counts I found directly correlate with reading speed and comprehension speed."*

**Teach the just-now-possible best.** Statusline over the /context command: *"We teach the just-now-possible and best stuff. Not just what claude code happens to have available."* The basic tickbox stays, with the advanced option beside it.

**Not a taste call.** One pair: *"both versions clearly generated by LLM. Both fine if they give the output the exercise needs."* It leaves the gold set.

**Odd one out, six triads of Agents 101 slides.** What sets the odd slide apart is always its register, never its structure. Each time, the odd one was the slide with a loaded line, and Antti preferred the neutral pair. The lines he singled out: a rhetorical question; calling what the student builds a "toy"; *"Certainty is a fantasy you inherited"* (*"both fantasy and inherited give me the biggest creeps. Think of student who would hear this."*); a lecture that *"puts down the historical sensible practise. It also misrepresents that to make a point."*; *"You were the only check in the room"* (*"twists human into some weird mold. I think student would never call themselves check."*). The one time the odd slide won, it was the neutral one: *"Good and neutral handling of feeling and uncertainty."* His overall read: *"all slides having too much claude speak and too long sentences. The whole style is too wordy compared to ae101."* Measured that day: sentence length is the same in both trainings (about 12.5 words). Agents 101 has a longer median slide (99 words against 83) and a third more words in total. The wordiness is more sentences and clever lines, not longer sentences.

**Counterweight: a constructed metaphor stays.** Antti, the same day: *"I'm totally OK with few really well done metaphors. for instance the ae101 has \"painting with LLM\". But that is then really constructed. Not just off-hand single sentence witty remark."* The line runs between a metaphor the training builds and returns to across beats (paint by agent) and a one-sentence witty aside. The aside goes; the constructed metaphor stays, and there are only a few.

**Frame and point of view drift is the recurring correction.** Antti: *"I so remember doing language work that frame, point of view and similar were recurring corrections. The LLM strays into writing from wrong perspective at times. ae101 is quite right quite consistently."* AE101 is the reference corpus for perspective. When Agents 101 reads off, compare its frame against the matching AE101 beat before reaching for a style rule. This fits the 2026-10-31 rubric baseline, where point of view (55) was the weakest score.

**The AE101 frames, Antti's draft:** *"you look ahead at where this is going", "it is your work", "this is how the machine works", and "this is the theory".* A read of AE101 slides supports all four (Two frontiers, Read the diff and push back, Eval, Change on recurrence) and adds a fifth: the trainer speaking to the room about pace and choice (*"Your call."*, *Freedom to choose*). In every frame the agent does the work, the student judges it, and the sentence makes a claim or gives an instruction. The drift in Agents 101 is a sixth frame AE101 almost never uses: a narrator telling the student what they just did or felt (*"You felt context move"*, *"The unease you feel…"*, *"You were the only check in the room"*). Counted the same day, sentences that narrate the student's own experience run at 18 per 1000 in Agents 101 against 8 per 1000 in AE101.

## 2026-10-07 — rights pass before licensing (AE101, Agents 101)

**Counterweight: a famous name stays.** An audit flagged the student page that says to build "a small Lemmings game" as a trademark risk and proposed a generic "guide-the-creatures game". Antti: *"come on. Lemmings is a famous enough thing. Like pacman. Keep."* The name is the instruction: it tells the participant in one word what to build and how it should feel. A generic description would need a paragraph and still be vaguer.

**Counterweight: an adapted prompt is not a copy.** Two auditors called the walk-down prompt Pocock's `grill-me`. Antti: *"it only has shape similarity. It has also clear differences to what Matt now proposes. Also: credit is on following slides."* Side by side he was right: three questions at a time, prose answers, "lock it in". The credit sits one slide on, and that is close enough. What went was the optional slide that reproduced the original word for word; it became two links.

**A cut, with its reason.** Three reference pages restating product documentation, about twelve thousand words: *"It goes stale and the right way is to use the agent to check itself."* Where a step needed a fact from them, the replacement is one sentence: *"Ask Claude to look up the one for yours."*

**A cut by value, not by risk.** Two supplements came up as rights questions (a trainer's private skill system, whole posts by one author). The answer was not to fix the rights: *"cut both… They don't really add value."* Then, of the two figures of a skill system in the module six lecture: *"Pocock is enough."*

## 2026-09-14 — the exercises and module pages read cold, and the duplication that was kept

Thirty-six cards over two days on exercise and module bodies, every one a cut or a same-length swap. Thirty applied. The calls that teach something are the refusals and one reframe.

**"This is your side-quest lane." kept.** The card cut it as a pronoun pointing at a window not yet open and a restatement of the header. Antti: *"keep. A little duplication makes sure student is oriented."* Counterweight to §27(b) and §28: at a window or session switch the student is changing terminals, and the line that repeats the header is the handrail. Two sibling cards dropped under it unshown. Same-page orientation one section on (*"Your shapes are drawn and the gaps are ranked."*) was cut without argument; the switch is what earns the duplication.

**"A strong candidate for a team PR, after you talk to the team." kept.** Verbless, subjectless, and both halves said again in the next two sentences. Antti: *"keep."* A verdict-shaped fragment that opens a bullet and then gets its mechanism in the same bullet is the voice, not a cue for the speaker. The muted-read rule now says so; a second instance (*"The same move you ran at M1 on a bug ticket, pointed at a story."*) dropped under it.

**"Read what Claude proposes." became "Check what Claude proposes."** Two STRIDE read-it lines were cut as dead weight and stood. On the M5 verifier line Antti stopped the cut: *"in this passage, I think checking is called for. Not read but check."* The difference is the verb's job: *read* named what the student was already doing, *check* names the act the push-back rests on. Before cutting a read-it, ask whether the beat wants a check verb.

**The two save-location bullets stay as two.** An option list with no verb, the verb in the bullet below. Antti: *"keep as is."* Enumeration is enumeration whichever bullet carries the verb.

**"recurring work has a shape, and drawn, the shape is easier to recognise than described" reframed, not repaired.** The card offered a same-length fix for the garden path. Antti: *"needs rewording altogether: point is why... so... see the forest from the trees first."* Landed as *"draw the recurring work so you see the forest before the trees."* A fluency card can be the occasion for a sentence that says its point; the fault it filed was not the fault that mattered.

**Pre-reads say what the reading argues and stop.** The 2026-08-23 Willison ruling, applied to the other half of the corpus in one family: three ledes and four annotation tails that named the module cashing the reading. The surviving lede shape remarks on the list (*"One read."*, *"Start with the first."*), never on a later module.

Firing rules: `check_writing.md` §27 (orientation carve-out), §28 (verdict fragment, enumeration either order), `check_student_facing.md` §27 (check verb), §33 (pre-reads).

---

## 2026-09-13 — the handbook read cold, and the cuts that were refused for being longer

The theory handbook is a marketing handout: it goes to old business friends who never sat in the room. Reading it cold surfaced cue-card prose across every module, and the pass produced a dozen line edits, three header renames and thirty-seven bullet slides turned into paragraphs. The calls that teach something are the refusals.

**Shorter, or nothing.** Four rewrites were declined with the same sentence: *"longer and not enough value."* Two of them fixed a real fault (a verbless opener, a garden-path sentence) and were still refused, because the cure was longer than the disease. The bar for a fluency edit on a shipped slide is not "is it better" but "is it shorter or the same length, and clearly better." A fix that adds words has to earn them twice.

**"You, in a way, compel the right output by having the right stuff in the context," kept.** The card wanted *"You get the right output by putting the right context in front of the question."* Antti: *"Second is how I wanted it."* The hedge and the word *stuff* are the voice, not a lapse: a speaker thinking out loud, the Godin register, on a slide whose job is to reassure rather than to define. Counterweight to the muted-read rule: a sentence can be fully verbed, fully resolved, and still be the trainer's, and that is allowed when the trainer is the point.

**"The LLM can do good work and bad work. It will be what fits the session," kept.** The rewrite bridged it to the mirror claim in one longer sentence. Refused as *"longer and not clear."* Two short flat sentences beat one that explains the join; the reader makes the join.

**Headers that name the mechanism, not the metaphor.** *A check resets the chain* → *Errors stack until a check resets them*. *The LLM answers in essays* → *Ask for a ranked list, not an essay*. *The scrollback is not the work* → *The agent chat is an abstraction*. The pattern: the old header coined a noun the body had not yet earned; the new one states subject, verb and mechanism, or the move the slide ends on. Squint test: does the header still parse with the body hidden?

**Keep the verb the author chose.** *Loop instead of you starting* was carded as *Run a kit skill on a schedule*. Antti: *"the original deliberately says loop as verb. Try keep that."* Landed as *Loop it, instead of you starting it*: same verb, given an object. When a header reads oddly, first ask which word the author was protecting.

**Both words wanted.** *The right information grounds and makes quality* looked like two verbs for one idea. Antti wanted both *ground* and *quality* in the title. Kept as is. A doubled verb can be a deliberate pair, not padding; the tell is that neither word is a synonym of the other.

**Bullets to paragraphs, same words.** Antti: *"wizard move is much more enjoyable."* Every slide that argued one point in sequence became paragraphs; every slide whose items were parallel (six phases, five things, three pressures, four ways a session stops) stayed bullets. Nothing was reworded in the conversion. The enjoyable slide was the one written as prose from the start.

Firing rule: `check_writing.md` §28 (muted read), and the writer's page at `curriculum/writing-style.md`.

---

## 2026-09-10 — two repetitions an arc read wanted cut, and neither answer was cut

A sequential arc read is good at spotting a line twice and bad at pricing the second one. Both of its M1 duplicate findings survived, and neither survived intact.

**The status-line aside, halved rather than cut.** `getting-going.md`'s Key Concepts carried the same `/context` joke `orient-and-introspect.md` had delivered twenty minutes earlier, verbatim. The finding wanted the recap to drop it and keep *"Context is what you put in it."* Antti: *"keep for repetition but make 50% shorter."* The aside went from *"(`/context` is oldskool; ccstatusline, or ask Claude to set up the built-in status line.)"* to *"(Oldskool: ccstatusline or `/statusline` runs it live.)"* — the joke kept, because the joke is what makes a second hearing land, and the prose around it spent instead. **A recap is allowed to repeat; what it is not allowed to do is repeat at full length.** The cut-or-keep binary is the arc read's blind spot.

**The loop closing a step early, kept.** `close-the-ticket.md` ends *"The loop that started with a failing test closed."* M1 defines its loop as orient → fix → close → compound, so this declares it closed before `compound-and-close` runs, and the module closer then lands *"You just ran the same loop."* Antti: *"I want to use the loop lingo here. And before was much shorter too."* The test-to-close arc is a loop in its own right, the word is the module's to spend, and every replacement was longer. **Vocabulary discipline is not single-referent discipline** — the sibling ruling on `fix-tests-first.md:26` says the same, and `vocabulary.md`'s *the loop* row now carries it.

The shared tell: a finding that names a real repetition and then reaches for the only two moves it knows. Ask what the second instance is *for* before choosing between them — a recap, a second hearing, and a duplicate are three different things.

## 2026-09-08 — a persisted findings ledger is a list of places to look, not a list of things to do

The §52c lead-in sweep marked eight AE101 slots for rewrite and stored a proposed `after` for each. Every row was worth keeping. **Two of the eight cures were wrong, and both were wrong in a way that reads as rigour.** On `threat-model-with-stride` the sweep wanted *"one hardening call a future engineer can inspect"* in place of *"one recorded hardening decision, written as an ADR"* — filed under a missing enablement clause the line never owed, because a *decision* is not a bare artifact noun. On `author-test-strategy-skill` it wanted *"a skill"* in place of `SKILL.md`, which is the abstraction the tangibility boundary had banned two days earlier. Batch-applying the `after` field would have shipped one unearned addition and one abstraction, each stamped with a rule number.

The general shape: **a finding row ages well and its proposed cure ages badly.** The row points at a line that will still be there next week; the cure was derived against a rule whose text has since moved — §52c gained a boundary on 2026-09-06 and a carve-out on 2026-09-08, both after the sweep was written. Keep the row, re-derive the fix with the rule open in front of you. The tell that you skipped this: your AFTER matches the ledger's AFTER exactly, on a rule that has been amended since.

## 2026-09-08 — the slot that answers the slot beside it, and the noun that owes nothing

Four `What you build:` slots in one sitting, and the two cleanest defects were the same defect. `compound-and-close` said *"a rules file written from session evidence"* one line under a `What you do:` ending *"...write your `./CLAUDE.local.md` from session evidence"*, with the paragraph below closing on *"the session is the evidence"* — three tellings in eleven lines, and the build slot was the one not earning its go. `push-back-on-the-plan` said *"paired reads on one plan: your two push-backs, then a walk-down three questions at a time"* under an H1 reading *Sharpen the plan with two reads* and a do-slot reading *push back twice... run a second-pass grilling*. Same word count as a good line, no artifact in it at all. `author-test-strategy-skill` was subtler and worse: its line 9 was its own `What happened:` closer with the parenthetical removed, so the exercise opened and closed on one sentence.

None of these needs taste to catch. **A cold reader confirms all three in seconds without knowing what the exercise teaches** — which makes them the cheapest findings in a queue that mostly costs judgement. Worth separating from the expensive kind rather than draining in one undifferentiated list.

**The counterweight, and it is the entry that matters.** §52c's enablement clause — *name what the artifact ENABLES, not only the artifact* — was six days old and had already needed one boundary against abstraction. It needed a second on 2026-09-08: it does not fire at all on a slot whose noun already carries a judgment. *"One rules file"* owes the *for what* because a file is a container that any session can end with. *"One hardening decision"* owes nothing, because a decision is a call made under pressure and names its own job. A rule that fires on every slot of one shape will fire wrongly on the slots that were already doing the work, and the wrong fire looks exactly like the right one: correct rule, correct surface, real-sounding gap, and a cure that adds words to fix nothing.

## 2026-09-03 — four prompt-clause proposals, four refusals, and the shape they share

Every clause a rule asked to add to a prompt fence was declined, and the reasons are not interchangeable. §19's self-augment invitation on the M4 send-off died on **"M4 has deliberate room for mistakes and sub-par packaging"** — the strongest counterweight of the day, because the clause is genuinely good practice and already ships verbatim in `ae101-m5-rerun-packaged`. It fails *here* precisely because it works: an agent invited to fill its own gaps closes the gap M5 exists to open. A module whose job is to underdeliver visibly must refuse improvements that would make it deliver. §43's progress-streaming died on the same ground plus **"Logical suggestion but not enough value"**; the walk-away beat is the teaching, and a narrating agent buys the hovering the file already warns against.

The other two killed their rules' premises rather than the instances. §17's no-preamble: **"I see no reason the Claude would go outputting too much info."** §20's grill-before-save: **"there is no known correlation between grilling and team-readiness. Adds action without clear benefit."** Both rules paired a mechanically checkable trigger (4+ sub-steps; artefact-assembling prompt) with an empirical justification nobody had re-checked. The count never goes stale, so the rule fires forever at full confidence and its hits read as proof it is load-bearing. → `compounded/2026-09-03-prompts-a-rule-resting-on-a-model-behaviour-claim-expires-with-the-model.md`; §17, §20 and `check_student_facing.md` §31 all narrowed the same day.

## 2026-09-03 — "the wall", and the header that promised a beat the body never had

On M5's closing slide: **"wall → your biggest challenge."** The rename was refused on its own evidence — the figure on that same slide is labelled `↻ CROSSING THE WALL`, and two lectures use the term — so the framing landed *beside* the term instead: *"**The wall** is your biggest challenge from here. It is the line between what works for you and what works for someone else."* Two sentences, not one with an em-dash (§14). The lesson is cheap and general: **check what the picture says before renaming what the prose says.**

The trim on the same slide: **"start by cutting 'Everything built in these four sittings is on your side.' that's just fluff"** — correct, and it announces a list the reader is about to see anyway. Cutting it orphaned the list, which then re-attached as *"The rules file, the observations, the verifier, the reference, the plan. All of it on your side."* — meaning after the items, not before them, which reads better than the original.

And on `diagnose-and-resend`'s header, three passes to land one line. My proposal made Claude the actor twice over; Antti's counter kept the verb he wanted — *"I like the word 'dig' my grammar was just off a bit"* — and it settled at **`## Push for quotes, then make your agent dig deeper`**. Worth recording separately: the old header promised *show its work* **and** *dig*, while both bullets underneath do the same single thing, demand receipts. A header can carry a phantom beat for months and read fine. Cover the bullets and ask what is actually down there.

## 2026-09-03 — the singular claim, and the evidence that could not carry it

Promoting a bullet to a header surfaced an overclaim in the bullet: *"Skills are how agentic knowledge compounds across teammates."* Antti: **"Not so singular. Skills are one of the places. Not the only."** Then the stronger framing offered as a replacement — *skills are the practitioner-preferred current best practice* — was the one to refuse, and refusing it was the right call on the file's own sources: one company (Fin, self-reported, `CAVEAT`-stamped, cited twice by two authors at the same org, which the source note itself flags as not independent), one individual's MIT-licensed skill, and the vendor's docs. That is evidence skills work somewhere, not evidence of what the field prefers. Header shipped as `## A skill outlives the thread it came from` — vision-grade, no backing owed, non-singular. **A convergence claim needs more than a good hunch and a loud example; the claim row stays `vision · none-owed` until a real hunt says otherwise.**

## 2026-09-02 — the board-clearing bar: what two days of rulings drew

Fifteen-odd proposals crossed the desk in the 2026-09-01/02 decision session; one added sentence survived. The verbs tell the story: *"already done enough"* (demo-shift and the −20% cull, both killed whole and their sections deleted) · *"not at this time"* (room-variance beat, M2 cold-start ask) · *"none + close"* (load-shed lines and per-exercise floors — declined even though both traced directly to Antti's own overwhelm decomposition, which is the sharpest datum here: **tracing to the maintainer's own diagnosis does not make an addition wanted; shipped state wins unless the new text carries something no existing surface does**) · and on the M4→M5 reading-list lede, *"nah. You can make a watch item about the excessive pre-reads. They are in right order. And no: people are not expected to read those while the run is ongoing. 2d version is having lunch."* — the diagnosed fix died because its premise (reading during the run) was wrong, and the real concern became a watch, not a rewrite. Counterweight worth keeping: the position-rail idea was killed with *"It will cause also distraction. Unless you think I'm wrong."* — the invitation to push back was genuine, and agreeing was the right answer, but the invitation is part of the bar, not a formality.

## 2026-09-02 — the rate bullet: the one added sentence, and where its nine words came from

The survivor, approved as a card and shipped to `the-map-filled-in`'s closing slide: *"The frontier keeps moving; your advantage is the rate at which you test, judge, and encode what works here. Recipes churn. The physics underneath does not: context fills, sessions end, what is written down survives."* It earned its slot by paying two banked design items at once (the M6 rate echo and the churn-vs-physics floor) with every noun already arc-earned. It landed nine words over the 210-word slide cap, and the cut came from the *adjacent* bullet's now-redundant coda ("Compounding, read from the frontier…"), not from shrinking the approved sentence — when a new line forces a trim, dedupe the neighbour it made redundant before touching the wording the maintainer approved.

## 2026-09-02 — two header "fixes" refused: the originals were better

Both jargon-header cards declined. `## Check how full the window is` stays over the proposed `## Check how full the **context** window is` ("original is better") — the slide's first bullet supplies the full term one beat later, and the short header reads at projection distance. And `## Read the shapes` stays over `## Read the shapes **Claude proposes**` with an explicit veto on the wording: "let's not say 'Claude proposes'". A header names the student's move; making Claude the subject of a header hands the beat to the tool. Counterweight to §2 earn-every-term zeal: a header may run ahead of its own slide's first bullet — that is the header-names, body-earns pattern, not a leak.

## 2026-08-30 — the 42-card deck, and what the verdicts drew

**Every rule-valid addition died; every cut and swap landed.** Six additions reached cards, each one a sentence a compendium rule genuinely demanded (lead-ins per `check_prompts` §2/§2a, a done-done ask). Verdicts: *"nope. again valid but longer"*, *"nothing to be added to student facing"*, *"Nope. Maybe needs rule change. this prompt is for the trainer. No action verb needed before."* The pattern is not that the rules were wrong about the gap — it is that when a rule demands a sentence the body doesn't want, the fix is a carve-out that removes the obligation, not the sentence. Two rules were born that way in one sitting (`check_prompts` 2b: trainer-screen fences owe no lead-in; 2c: a command-verb `##` header IS the lead-in). Rule-shaped half lives in `feedback_curriculum_default_move_is_cut.md`; what belongs here is the asymmetry itself: on this corpus, a validity argument for an addition carries almost no weight, and an addition card should arrive already wearing its alternative carve-out.

**The counterweight that proves it isn't dogma.** One addition survived the same deck: an in-fence output-suppressor on `claude-code-for-engineers.md` (*"No preamble. Open with the transcript path you picked, then the numbered answers."*). Reference page, and the sentence changes what the agent does rather than what the student reads. Additions that configure behaviour live; additions that explain survive nowhere.

## 2026-08-30 — M5 over budget: he cut inside the exercise, not around it

**The recommendation was a transitions diet (Debrief 12→7, Connections 5→3, metadata-only, reversible). Antti took neither and asked for the exercise itemized per prompt first** — then capped the grill phase at 10 (*"similar to M2"*), taking the whole 7-minute overage out of the elastic Q&A inside `diagnose-and-resend` Phase 4. The taste worth keeping: the 12-minute Debrief looked like fat on the schedule (it runs before the packaged session has even returned), but room air after the training's longest exercise outranks schedule elegance — while a grill has a corpus precedent (M2's closer runs 10), a good-enough threshold already in body, and an agent that recommends answers for whatever goes unanswered. **When a module is over budget, look for the beat with a natural stopping contract before touching the beats that buy the room air.** The cap arrived with its own move-on device (a `> **Timebox check.**` blockquote ported from M2), because a cap without a named exit is just a schedule lying about itself.

## 2026-08-30 — "you leave holding" — the recast that kept the smell

**A placement move forces seam recasts, and the failed one is instructive.** When `story-of-module-6` moved after the exercise, its closer line *"The next hour you will diagnose gaps… and leave holding the prompt that builds your kit"* got a tense-fix: *"You have just diagnosed… **You leave holding the prompt that builds your kit.**"* Antti: *"'you leave' is a smell. probably better way to say this."* The smell was never the tense — the sentence narrates the module's own schedule (`check_student_facing` §33 cartography), and re-tensing preserved it perfectly. Cut was the fix; the closer chain delivers the prompt itself two slides later. **After a placement move, a forward-promise sentence dies rather than gets re-tensed** — the promise was only ever load-bearing from the old seat.

**The placement call itself reversed a stated principle.** The memo had opened M6 on the grounds that *permission works before the work*. Moved after the exercise, it reads better: the room has just struggled, the debrief has just aired it, and the permission lands on evidence the student now owns. A principle that sounded structural turned out to be a preference about sequencing — and *theory is skippable, and skipping is easiest once the work is done* beat it.

## 2026-08-30 — `story-of-module-6`, the overlap cut

**"Remove overlap. Keep what is genuine" is not "halve it," and the difference was the whole call.** The proposal on the table was to cut the nine-minute M6 opener to five by dropping beats. Antti redirected to overlap-removal, which yielded ~85 words, not 500. Seven catalogue paragraphs looked like one repeated mechanism and were six distinct ones wearing the same sentence-shape: the agent not applying its own teaching, a rule in context not being a rule in the output, a confident wrong recommendation, a premature "done", four LLMs blind to a contradiction one fresh reader caught, and attribution drift. Only two entries closed on the *same* formula — *"The rule was loaded. The check never ran."* — and only one of those was removable, because the other is where the three sentences § *The generalisation* delivers get their provenance. **Test that separates them: same mechanism, or same shape?** Five paragraphs opening with a noun phrase and a full stop read as anaphora long before they read as repetition.

**A counterweight, and the reason it holds.** *"The model is good. It is still not 100% deterministic."* sits eight lines after *"The LLM is not a deterministic machine"* and reads as one refrain too many; a prior sweep escalated it to the maintainer rather than ruling. It stays. Its job is not restatement — it inoculates against the objection a 2026 room actually brings, which is *you just used a bad model, the next one fixes this*. A line that answers an unspoken objection looks like redundancy on the page and does load-bearing work in the room. Cutting on page-evidence alone would have removed it.

**"I ran the M6 prompts."** Antti's swap for *"I ran the M6 exercise."* Not a rule fix — an eval judge had claimed *exercise* was banned and was refuted, decisively and in the opposite direction. The word was sanctioned; he changed it anyway because the prompts are what was actually re-run against the generation. Worth recording *why* it changed, because a body edit landing next to a refuted finding otherwise reads as the refutation being overturned, and would put a registry-endorsed word back on trial across ~100 other instances.

**A superlative the corpus had been carrying for months.** *"A rule in context is not a rule in the output. Taste closes the gap. Nothing else does."* — the last sentence cut. The lecture disproves it four times before reaching it: a grep pass caught the banned-word leaks, a verifier loop caught two more, a persona sim caught what the loop missed, and the next section moves the rules into skills that block "done". It survived every prior pass because it is graded `vision · ← none-owed` in the backing block, and the review apparatus points at cited claims. **The most quotable line in a lecture is usually the least audited one.** Fix was the cut, never a hedge; *"Taste closes the gap"* was already carrying the beat, propped up by a falsehood it never needed.

## 2026-08-30 — eval run of 15, and one correction about how a call gets put

**"show me as edit card... or this is about rules?"** Antti, on being handed three paragraphs of analysis about `check_strategy_tie_in.md §7`. He did not need the reasoning; he needed to know which of two things he was being asked for — a curriculum edit (his call, card-shaped) or a rules edit (mine, applies directly). I had buried that distinction under the argument for it.

This is the 2026-08-29 *"when asked to show, show"* entry recurring with the polarity flipped. There it was analysis appended to a request to look at something. Here it was analysis offered *instead of* the artefact, on a question where the repo already has a format that makes the decision legible. **Lead with the shape of the decision, then the reasoning. BEFORE/AFTER first even when the surface is not card-gated** — the format is a courtesy to the reader, not only a gate on the author.

**Counterweight, and it is the one worth keeping: a numeral in a header can be load-bearing.** `## Five things a good plan has` — the maintainer note beside it had drifted into arguing the count should go, three expansions having each cost a header edit. Antti: *"Five is right in this case as that helps memorize the list."* The count is a retention device, and a student carries it away from the slide. Already sanctioned by `check_writing.md §20`'s header carve-out, which names this exact header — so the failure was mine, not the rule's: I cited §20 against the header without opening §20. **Verify the rule you are citing, not only the text you are citing it against.**

---

## 2026-08-29 — orchestrated cut sweep, shared lecture library

19 lectures swept by five read-only subagents carrying this file's counterweights. Report: `curriculum/evals/cut-sweep.ae101.md`.

**The lead-in test.** A sentence before a `{{prompt:}}` block can do two different jobs, and only one of them is cuttable. **Does it tell you to run the prompt, or tell you what the prompt says?** The first is a speech act aimed at the human, which the prompt cannot perform because the prompt addresses the machine. The second is the prompt's own text, repeated to the only reader who acts on it. Keep the verb, drop the preview.

`compounding.md` did both at once: *"Ask Claude to spot the still-generic pages in the memory you built and propose what would sharpen each"* — *"Ask Claude to"* is the speech act, everything after *"to"* is the preview. Antti's instruction was *"cut it to the core of the action"*; it became **"Spot what's still generic and sharpen it."** Twenty-one words to seven, and it reads better aloud, which is what matters for a line a trainer says at the paste moment.

This is the instrument that was missing on the hooks slide earlier the same day. *"Does it restate the adjacent artifact"* (§27b) flags both halves and cannot tell them apart, which is how a proposed cut would have left that prompt unmotivated. The verb-versus-preview split separates them.

**The counterweights did work in the machine.** Agents declined roughly twenty defensible cuts, citing this file and the maintainer blocks — the `why-mostly-right-fails` opener under the opener-repetition counterweight, the eval naming beat under no-understudy. A sweep run the day before would have returned the four cuts Antti had already refused. **Corollary: a rule shipped to subagents without its exceptions returns the maintainer's own rejected work.**

**Scope before dispatch.** Two swept files turned out to belong to agents-101, not AE101, because the file list came from a grep rather than a verified ownership check. §27 still applied, but the tool-explainer class rests on *"this audience uses Claude Code daily"*, which is false for builder leaders. **An audience-dependent rule needs the audience verified before the sweep, not after.**

---

## 2026-08-29 — AE101 compaction pass, M1 through M6

Roughly thirty sentences cut, two slides, across all six modules. Landed as `check_writing.md` §27 (say it once, at its most concrete, plus at most one generalising sentence) and `compounded/2026-08-29-writing-say-it-once-at-its-most-concrete.md`.

**The finding under all of it:** not one cut was a missing idea. Every one was a sentence explaining the sentence beside it, the prompt below it, or the header above it. The corpus was not over-taught. It was over-narrated, which is what happens when a writer believes something and then cannot quite trust the reader to have got it.

### Calls

**Don't teach the tool to people who use the tool.** Antti, verbatim: *"let's not assume students have never used plan mode before. They have. M2 just does it better."* This reclassified three sentences that read as fine prose: the Shift+Tab keystroke, *"nothing edits your source until you approve"*, and *"the other two options approve and leave plan mode."* All three explained a tool the room opens daily. Not covered by §27 — it is an audience call, not a redundancy one, and it is the sharpest single reframe of the pass.

Corollary found while cutting: the non-obvious half was in the maintainer block the whole time. Since v2.1.218 approved shell commands run during planning, so plan mode protects the source tree and not all state. The body taught the known half; the surprising half sat in a stamp no student reads.

**Accuracy outranks brevity, and a redundancy can be hiding an error.** *"Plan mode explores the codebase and drafts the steps"* — Antti flagged *drafts the steps* as misrepresentation while I had it filed as padding. A plan is a set of decisions; the lecture two files over spends a slide arguing exactly that. The exercise was teaching the misconception the lecture then had to undo. **Read a redundancy for truth before cutting it for length.**

**Hedges are not precision.** Cut on sight: *or rule*, *or context-dependent*, *where the LLM weighs it*, *in a way*. They read as care at the keyboard and as throat-clearing at projection distance. Sibling of `check_writing.md` §9 (hedging-as-reassurance); this is hedging-as-completeness, and it is the one that feels like rigour.

**A body next to an artifact says only what the artifact does not.** The hooks slide told the room to cross-reference against their own repo when the prompt printed directly below already instructed exactly that. Now §27(b). Firing moment: writing prose beside any prompt block, header, or figure — read the element first.

### Counterweights

**Repetition earns its keep in an opener.** Antti: *"M1 openers are quite tough and a bit of repetition is good."* Slide 3 of `painting-the-picture-with-the-llm` asks each frontier question twice, bare then loaded, and both survive. Same call on `the-whole-map`'s *"The phases are places, not a pipeline. A real task sits in several at once"* — a room that has just met a six-box diagram will read it as a pipeline unless told twice.

**Permission is content.** Kept against my proposal: *"You are testing, and you are learning"* and *"You don't need to get it right first time."* The pattern is consistent — Antti protects the psychological setup and cuts the informational padding. Asking a room to ship a run they expect to fail costs something, and buying that cheaply is not padding.

**Some beats have no understudy.** M6's `story-of-module-6` is nine minutes and the largest pre-exercise block in the training, and it is still open rather than cut. It is a first-person memo in a named voice: the one beat in the arc that cannot be reconstructed from bullets. Every other cut this pass was a sentence some other sentence already carried. Test before cutting a whole beat: **does anything else carry this, or only this?**

### Method

**Name the core before rewriting.** Antti: *"What is the core here. In short. Then I'll instruct."* Two rewrites failed before that instruction (*"not great at all"*, *"nah, not better"*). The slide came right only after the two jobs it does were said out loud. Structure first, words second — *"ok. The structure is right now… apply my taste here."*

**Cut before rewrite.** Every successful change this pass was a deletion. Every rewrite offered was rejected or reduced to a deletion. Extends `feedback_curriculum_default_move_is_cut.md`.

**When asked to show, show.** Earlier in the same session: *"i said show the slide."* An analysis appended to a request to look at something is an answer to a question nobody asked.

### Survivors worth imitating

> A verifier against one failure is one hook. The same primitive covers everything else that must happen every time.

Concrete instance, then the sentence that makes it portable, then stop. Antti's framing of what makes it work: *"we got to the core of the concept and explained it, but so that it can still be used across."*

> You're new to this country. A tourist runs an agent and hopes; a practitioner runs a test and reads the data.

Cutting the gloss is what let the metaphor land. The explanation had been standing between the image and its punchline.

> A menu, not a checklist.

Four words, after a prompt returns five plausible options and the exercise wants one.

### Where the agent was wrong, for calibration

Reliable at spotting redundancy, unreliable at judging what it was for. Four proposed cuts were load-bearing (the openers, the pipeline warning, both reassurance lines). On the hooks slide two lines were diagnosed as duplicates when they were setup and filter doing different jobs; the real finding came from reading the prompt, not from pattern-matching the prose.

**The division of labour that worked: the agent finds the shapes, the maintainer rules on the purposes.** §27 says as much in its own body — *not a REVISE on its own, the default move, not the law.*
