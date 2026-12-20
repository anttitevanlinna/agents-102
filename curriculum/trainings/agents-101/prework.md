# Prework

Land at Module 1 with your agent runtime working, your work calendar connected or ready as a screenshot, a snake game, a meetings summary, and a 2-page read. About 50 minutes.

## 1. Set up your agent runtime (5 min)

Make sure you can access the agent runtime you selected. Then create an empty folder at `~/Documents/agents-101/` (right-click in Finder or File Explorer → *New Folder*). This is your training directory; everything you produce over the eight modules lands here.

<span class="rt-copilot">In GitHub, open *Copilot settings*. Under *Features*, set *Copilot Memory* to *Disabled* for the training. You turn it back on after the course if you want it.</span>

**Session** *(new, "Prework")*

<span class="rt-code">Open your code agent in the interface you selected. Start a new session at `~/Documents/agents-101/`.</span><span class="rt-cowork">Open the *Cowork* tab next to *Chat* in your desktop app. Click *New task* and select `~/Documents/agents-101/` as the working folder. No terminal required.</span>

Name it `agents-101-prework` if your runtime supports session names.

## 2. Connect your work apps (5 min)

Connect either Microsoft 365 or Google Workspace before the first module if your company allows it. Calendar access is enough for the prework. Email, Google Drive, and OneDrive access are useful too, but not required.

Other connectors are optional. If your company uses a wiki, Confluence, Jira, Linear, SharePoint, Google Drive, or a similar shared knowledge base, connect it if you already have access. Those sources become useful later when your agent starts reading company material instead of only the files in the training directory.

If your runtime offers connectors, open its connector settings. Sign in with your work account and enable Microsoft 365 or Google Workspace if it appears.

If your IT admin has not approved the connector yet, keep going. The calendar screenshot path in section 5, Path B gives you the same teaching moment with less automation.

## 3. Install the training folder (3 min)

Get the starter file set into your training directory. The starter file set ships the folders and reference material used later in the training: `memory/`, `sources/`, `agents/`, the Module 4 policy files, a library of the prompts the training uses, and the personal-to-team patterns for a later module.

[Download the starter file set](<CONTENT_URL>) and save it directly into `~/Documents/agents-101/`. You should see `agents-101-starter.tar.gz` land there in Finder or File Explorer. Then ask the agent to unpack it.

{{prompt:a101-prework-extract-tarball}}

*Proof: you placed the file; the agent unpacked it. Two visible steps, no magic.*

## 4. Build a snake game (10 min)

Why a snake game? Because you can tell if it works. No ambiguity (either the snake moves or it doesn't). Also: a working snake game is a small, permanent, perfectly useless thing to own, which makes it more interesting than most of what you produce at work.

{{prompt:a101-prework-snake-game}}

The agent writes the file. Open `prework/snake.html` in your browser. On macOS, double-click it in Finder; on Windows, right-click → Open with → your browser. Play.

Keep the file. It's yours.

*Proof: the agent can create a working file and save it on your machine.*

## 5. Summarize your week in meetings (10 min)

Quick concept first. **A *connector* is a way for the agent to talk directly to one of your work apps (your calendar, your email, your files).** When a connector is on, the agent can fetch your real data ("list my meetings this week") instead of you having to copy-paste it.

Two paths. Pick the one that matches what you saw.

**Path A. You have a calendar connector enabled** (Microsoft 365 or Google Workspace).

{{prompt:a101-prework-meetings-connector}}

**Path B (no connector, or you're not sure).** Default to this one if in doubt.

Take a screenshot of your calendar week view, then:

<div class="rt-cli">

{{prompt:a101-prework-meetings-screenshot-cli}}

</div>
<div class="rt-desktop">

{{prompt:a101-prework-meetings-screenshot-desktop}}

</div>
<div class="rt-cowork">

{{prompt:a101-prework-meetings-screenshot-cowork}}

</div>

*Proof: the agent can read your real work data and save a useful summary on your machine.*

Stuck on the connector or want specific click-paths? Ask the agent to look up the current steps.

## 6. Read the mental frame (10 min)

If you only do one thing from this prework, do this. The rest builds on it.

Open [What is an Agent, LLM vs chat](trainings/agents-101/supplementary/what-is-an-agent.md#llm-vs-chat). Two pages on LLM vs chat (what changes when you start building systems instead of having conversations). You'll meet the rest of that document section by section as the training goes.

*Proof: you arrive with a rough mental frame, not a blank one.*

## Bring to Module 1

You walk into Module 1 with your agent runtime working, calendar access checked, a snake game, a meetings summary, and a 2-page read. Five things. Not nothing. Module 1 just gets going.

Once those five things are ready, end the prework session or task. Module 1 starts fresh at `~/Documents/agents-101/`.

<!-- maintainer -->

**Quality:** compendium-audited 2026-11-26 (writing@cf4fd816 story@cf4fd816 technical@78d17fc9 behavior@78d17fc9 pedagogy@cf4fd816 strategy@78d17fc9 slides@cf4fd816)
- judges @cf4fd816: writing PASS (4 findings see instances/agents-101--module--prework.writing.json), story PASS, technical PASS, behavior PASS, pedagogy PASS (1 finding see instances/agents-101--module--prework.pedagogy.json), strategy PASS, slides PASS (1 finding see instances/agents-101--module--prework.slides.json)
- cross_module @12bf0d81: PASS — set=[prework,getting-going,building-agent-systems,multi-agent-systems,security,output-quality,evaluations,personal-to-team,agents-building-agents]
- cross_module @28df95cf: PASS — set=[prework,getting-going,building-agent-systems,multi-agent-systems,security,output-quality,evaluations,agents-building-agents-solo]; 7 pairs, 0 blocking, 3 findings see instances/agents-101--module-set--agents-101-open-edition.cross_module.json

**Packaging:**
- `<CONTENT_URL>` is build-time substituted by `scripts/build-workbook.js` per customer. Example rendered URL: `https://agents102.bosser.consulting/clients/acme/agents-101/agents-101-starter.tar.gz`. Source markdown carries the placeholder so substitution is auditable; rendered workbooks never show it.

**Artefact contracts**
| Artefact | Stable identifier | Produced by | Consumed by |
|---|---|---|---|
| Agents 101 training directory | `~/Documents/agents-101/` | Prework setup | M1-M8 session starts and all durable file writes |
| Agents 101 starter file set | `agents-101-starter.tar.gz` | Prework install task | Prework extraction; M2-M8 folder homes and M4 policy references |
| Cross-module folder homes | `memory/`, `sources/`, `agents/` | Prework starter extraction | M2-M8 compounding system work |
| Module 4 policy references | `module-4/policies/*.md` | Prework starter extraction | M4 raw policy run and reusable security check |
| Prework proof files | `prework/snake.html`, `prework/meetings.md` | Prework tasks 4-5 | M1 readiness check and trainer support if setup failed |

**TODO (Claude Code Desktop edition review 2026-04-29):**
- Prompt 1 includes Cowork-specific wording: "Leave `agents-101-starter.tar.gz` behind; Cowork's sandbox can't always delete host-dropped files." Harmless, but odd in the Desktop edition. Prompt-block change is gated: propose before/after before editing. Likely fix is a runtime fork or neutral sentence.
