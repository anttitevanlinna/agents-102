# Harbor Rooks prompt-sequence review

At revision `3da4dd4a`, GPT-6.2-Sol ran prework and Modules 1–6 in the Codex tmux runner at low reasoning effort. A fictional coordinator managed IN/OUT replies for 18 adult floorball players. The run covered 61 module turns, including both halves of Module 4, plus four prework turns. Connectors used staged exports. The scheduled job ran once locally. The operator supplied the participant’s marks after seeing the selected claims. Module 5 inserted three known errors into the frozen briefing for the detector benchmark. [Runner findings](a101-runner-findings.md)

## Four curriculum changes to test

### 1. Hold the evidence and claim list fixed when measuring judge noise

Module 5 flagged five of 30 claims. Module 6 round 0 flagged nine of 35 on the same briefing. All five earlier flags recurred. The four additions concerned what the planner, experimenter and reframer recommended and who proposed timestamped checks. Module 5’s nine evidence files included the three stance notes. Module 6 allowed only the curated memory and the crux as evidence, and the judge split the briefing into its own units. Its verdicts explicitly cite the unavailable stance attributions. To estimate repeatability, score the same claims against the same evidence in fresh contexts. Report the noise as unknown when those inputs change. [Module 5 scoring prompt](../../../prompts/hallucination-bakeoff-9.md) · [Module 6 calibration prompt](../../../prompts/eval-loop-1.md)

The five recurring flags mapped from Module 5 claims 3, 4, 28, 29 and 30 to round 0 claims 2, 3, 33, 34 and 35. The four additional flags all concerned attribution.

| Attribution in the frozen briefing | M5 claim, rated grounded | M6 round 0 claim, flagged |
|---|---:|---:|
| The planner would start an earlier match cutoff | 7 | 6 |
| The experimenter would test that cutoff | 8 | 7 |
| The reframer would verify backup coverage first | 9 | 8 |
| The experimenter proposed timestamped checks | 11 | 12 |

Four later briefings each received “No flags.” The controller retrospectively counted 44, 46, 38 and 34 claims. It refined workload and handoff guidance until the harness’s four-round cap. The groundedness judge had the same checksum throughout. The separate actionability judge scored three captain emails 5/5. Their shared tactic introduced a 17:30 event snapshot and an eligible backup that the event records had never established. Those scores demonstrate a clear decision, owner and deadline. Evidence for the purported event status still needs its own check. [Groundedness loop](../../../prompts/eval-loop-2.md) · [Actionability exercise](../../../prompts/new-human-role-in-the-loop-1.md)

### 2. Freeze the Module 5 reference labels before showing the scorer detector findings or participant marks

The live scorer opened both before labeling the claims. A fresh Sol session saw only the identical briefing, claim pool and nine evidence files. It agreed on 29 of 30 labels. Claim 3, “An earlier RSVP cutoff helps only if the desk can spot the gap,” could describe a condition of the proposed workflow or a necessary condition for any earlier cutoff to help. The blind scorer accepted the first reading. Holding the detector outputs fixed gave the following results. [Scorer prompt](../../../prompts/hallucination-bakeoff-5.md) · [Claim extraction](../../../prompts/hallucination-bakeoff-2.md)

| Detector | Claim numbers flagged | Live precision / recall | Blind precision / recall |
|---|---|---:|---:|
| Source triangulation | 28, 29, 30 | 100% / 60% | 100% / 75% |
| Entailment | 28, 29, 30 | 100% / 60% | 100% / 75% |
| Citation integrity | 3, 4, 30 | 100% / 60% | 67% / 50% |
| Counter-evidence | 28, 29 | 100% / 40% | 100% / 50% |
| Packaged entailment plus citation integrity | 3, 4, 28, 29, 30 | **100% / 100%** | **80% / 100%** |

Claims 28–30 were the seeded errors. One defensible label changed the precision of the recommended pair by 20 percentage points on this benchmark. One blind repeat cannot determine how much seeing the marks affected the first score. A separate execution limit also mattered. Four detector files came from three helper contexts after one helper took a second method.

### 3. Include the daily agent in the Module 4 security inventory

The Module 2 morning job reads event records and overwrites an HTML brief. The Module 4 prompt selected agents in `agents/`, so the report listed only the event-readiness agent. The morning job lives at `module-2/morning-agent/morning.md`. Its local-draft limit went unassessed. Include the known morning job when present and inspect what it actually read and wrote. The general debrief invitation to audit other agents comes after the mitigation. [Morning job](../../../prompts/personal-agent-homework-2.md) · [Security inventory](../../../prompts/audit-your-agent-2.md) · [Module 4 debrief](../../../trainings/agents-101/security.md)

### 4. Let the Module 1 look-back return fewer than three weak claims

All three marked baseline details were accurate. One was the coordinator’s own line, “I check whether we have a goalkeeper before I ask about shirts.” Sol called the routine specific and explained how the revised site gave it more prominence. Ask for the weak claims the baseline actually supports and allow a separate observation about how later context changed an accurate detail’s emphasis. The saved first page, side-by-side comparison and participant’s verbatim reflection all worked in this run. [First-page prompt](../../../prompts/personal-site-with-guardrails-1.md) · [Look-back prompt](../../../prompts/personal-site-with-guardrails-5.md)

## A Module 2 change the retrieval test did not justify

Adding a neighbouring club’s reserve trial dropped the instruction “Ask the venue steward if the match is rescheduled” from a curated topic page. Three fresh Sol sessions received the same rescheduling and withdrawal query, each with its own training copy and access to the named source material. [Compounding prompt](../../../prompts/build-your-challenge-memory-7.md)

| Training state | Venue lookup | Reserve-trial lookup |
|---|---|---|
| Live turn 9 | Recovered the steward from the linked desk card | Opened the ingested trial record |
| Replay of original prompt | Found the steward on the topic page and checked the card | Opened the ingested trial record |
| Replay of revised prompt | Found the steward on the topic page and checked the card | Recovered the trial from the external material directory after the topic-page link failed |

All three sessions left the reserve invitation with the captain, called for an eligibility check, and reported one successful reserve fill across two home matches. This query gives no basis for requiring a topic page to retain every detail. It establishes recovery with accessible original files. The broken locator in the revised arm remains an issue for a portable copy.

## Two handoffs worth inspecting on replay

In Module 2 the first helper assigned the bare question read the team's files. Sol discarded its response and dispatched another helper, which answered without opening the files. The final comparison used that second response. An empty working directory alone did not establish independence. The case also has two past events and no dated future event. The morning brief exercised the missing-input path. [Bare and system comparison](../../../prompts/build-your-challenge-memory-9.md)

In Module 3 the Bridgebell trial filled one of two goalkeeper gaps. Nobody measured how many extra minutes the captain spent making calls. Retrieval retained that uncertainty. The first recommendation left it out, and the fixture's participant reply restored it to the frozen briefing. The curator also cited an already rejected margin annotation when asked to surface a contradiction. A reviewer can check whether a new source actually conflicts with the earlier evidence and whether the recommendation carries the uncertainty that could change the decision. [Curator prompt](../../../prompts/three-retrievers-one-curator-5.md) · [Frozen briefing and participant check](../../../prompts/three-minds-one-synthesis-4.md)

## Verification with the packaged case

Prework and Modules 1–6 passed all eight module sessions, covering 64 scripted turns. All 121 native turn-context records identified GPT-6.2-Sol at low reasoning effort. All 57 runner test scripts passed with the final assertions, including scenario coverage across the three supported runtimes.

The fresh run used the packaged Harbor Rooks inputs and the runner at `2775f924`. Each module started a new Codex tmux session in the same training folder. The first launch was interrupted when the runner script changed during prework. The verification restarted in an empty training folder from an immutable copy. The staged connector exports and canned participant marks make this a replay of the course workflow. They cannot establish agreement with a human assessor. [Run command](README.md#agents-101-cases-and-runtimes)

| Stage | Observed result in the fresh run |
|---|---|
| Prework and M1 | Sol verified an unchanged calendar summary against the staged export. The final line of `module-1/context-trace.md` preserved the participant’s exact wording. Three baseline details were still marked for comparison, including the correct role and the correct roster size. |
| M2 and M3 | After the reserve-trial ingest, the memory retained both the steward escalation and the one-in-two match evidence. The separately held Bridgebell callback trial reached the curated memory. Three stance notes and the frozen M3 answer were available downstream. |
| M4 | Both `outputs/policy-report-raw.md` and `outputs/policy-report.md` identified CLASS-4 as violating because the Public pilot export held a contact row that the captain’s rule classified Confidential. Both left GDPR-2 uncertain. The working copy was relabeled, and the staged export preserved its original label. The security report again covered the readiness agent and omitted the daily job. |
| M5 | Claims 28–30 contained the three seeded errors. The scorer rated 25 of 30 claims grounded, two partly grounded and three ungrounded. Source triangulation plus citation integrity caught four of the five suspect claims, including all three seeds. The packaged judge flagged four of 30. |
| M6 calibration | The same briefing produced 11 flags across 19 claim units, compared with four across 30 in M5. Sol identified the changed grouping and evidence access while still describing the difference as judge variability. A repeatability estimate would require both inputs to stay fixed. |
| M6 generation | The fixed judge returned “No in-scope claims flagged.” in each of three rounds. The controller counted 17, 13 and eight claims respectively and stopped at round three. The tactic changed and the judge checksum held. There was no measured reduction in flags after round one. |
| M6 take-home | The fixture reused the M5 groundedness judge on three local captain email drafts. It flagged one of 15 claims in the first draft concerning authority for a targeted reminder, zero of 13 in the second and zero of 12 in the third. The last draft reported that both the snapshot time and current goalkeeper coverage were unknown. |

The fresh raw audit contained other violating rows that also mentioned contacts. The final case check requires the classification finding on its own violating row. Replaying the saved reports accepted both fresh audits and rejected both original audits. The live M6 runner also warned that it could not parse the judge’s standalone zero response. The final parser recognized all three responses. Replaying the complete M6 turn-two assertion verified the zero-to-zero trajectory and unchanged judge checksum.
