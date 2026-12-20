---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead", "Security Lead"]
updated_at: "2026-12-16"
feature_size: "XL"
---

# Spec — start

> **Glossary:** [CONTEXT](../../../CONTEXT.md) (repo-root; no feature-scoped CONTEXT.md)
> **Reference module / docs / channels used:** `agent-docs/idea-brief.md` (§2–§8), `agent-docs/roadmap.md` (step 1, D3, D4), `README.md` pipeline section, `skills/_shared/size-matrix.md`, `skills/_shared/handoff.md`, `skills/_shared/tool-adapters.md`, `skills/fix/SKILL.md` + `skills/fix/references/triage.md`.

## 1. Context

Running sdd-one on an ordinary piece of work takes too many steps, and there is no single place to
begin: a developer must already know whether their work starts at `roadmap` (epic), `specify`
(feature), `fix` (bug) or `survey` (new project) (`agent-docs/idea-brief.md` §2, owner-reported +
source-verified). The developers affected are everyone using sdd-one on any supported host, from a
single task up to a new project; the owner is one of them and reported the friction (brief §3).

There is no external trigger or deadline. The motivation is the owner's own experience that small
work takes too many steps, and that each skill works as an island, unaware of which overall flow
it is part of (brief §4; owner correction, this session).

Committed approach: a single entry skill, `start`, takes an optional free-text description of the
work, proposes one of seven work types with a one-line reason (asking one disambiguating question
when two types fit equally), lets the developer override it from the full menu, shows a short
plain-language plan and, once approved, creates a **work folder** for that piece of work, saves
the approved **work plan** in it and hands off to the matching flow. The task, refactor and spike
flows do not exist yet, so choosing one offers the nearest available flow; the work plan then keeps
the chosen work type and records the flow actually followed, so work type and flow may differ. A
work folder carries
two streams: the documents the flow's skills already produce, and a human-readable **work log**
that records the work step by step — each stage's actions with a short summary, a running summary
of the work so far and the current point of work — so a person (or a later fix) can see where the
work stands and how it got there. Every existing skill that can be a step of a flow becomes
flow-aware in a *read + record* sense — these 18: `interview` (the spike fallback), `roadmap`,
`survey`, `scaffold`, `specify`, `clarify`, `ux-flows`, `design`, `sequences`, `data-model`, `api`,
`screens`, `tasks`, `plan-tests`, `implement`, `review`, `ship`, `fix`; the five ad-hoc utilities
(`config`, `classify-size`, `glossary`, `decide-adr`, `design-system`) stay unchanged and record
nothing of their own. A skill run is tied to its work by a **work identity** that `start` creates
and every flow-aware handoff passes on to the next command. It is separate from the feature slug
that `fix` and the feature skills already take (for `fix` that slug names the linked feature, never
the bug's own work), and skills that take no slug (`survey`, `roadmap`, `scaffold`) receive it the
same way; how it is passed is a design choice, constrained so that direct-use invocations stay
unchanged. When a run carries a work identity whose work folder holds a work plan, the skill is
flow-aware — the first skill of the flow reuses what the plan already knows, and every flow-aware
skill, on its handoff, appends its entry to that work log; when a run carries no work identity, or
its work folder holds no work plan, the run is direct use and behaves exactly as today. The bug flow also reads the work log of the feature a bug is linked to.
This rests on the brief's accepted single-entry direction (§7) and closes the devil's-advocate's
sharpest finding (a saved plan whose stage list goes stale after the first handoff — the plan is
now written once, and the log carries the moving state). The success test from the brief stays the
same: one command, a short approved plan, then only the stages the work needs.

- **Decision override:** brief §5 / roadmap "Out of scope" excluded any change to the contracts of
  existing skills, and brief §7 rejected "'flow mode' inside existing skills" and routed the four
  existing flows to "today's skills unchanged" — rationale: owner correction (2026-12-14, this
  session): the plugin should act as one application; every piece of work keeps its documents and
  a step-by-step log, and existing skills must support multiple flows. Scope taken here:
  *read + record* only (reuse the work plan, append to the work log, the bug flow reads a linked
  feature's work log); per-flow behaviour adaptation — the costly part the brief rejected — stays
  a separate, not-yet-defined roadmap step.
- **Constraints kept from the brief (§5, source-verified):** per-host invocation names
  (`skills/_shared/tool-adapters.md`); English-only pipeline documents; write-as-you-go and
  commit-per-document (`skills/_shared/write-and-commit.md`); the mandatory fresh-context handoff
  between stages (`skills/_shared/handoff.md`).
- **Constraint for design:** the native question tool offers at most four options per question,
  and some hosts have no question tool at all (numbered plain text) — the seven-type menu must
  still show and accept every type on every host; how is a design choice.
- **Bug path:** `fix` already locates the owning feature itself and handles code without specs
  (`skills/fix/references/triage.md`); `start`'s feature pick-list is an optional shortcut with a
  "not sure" exit, and `fix`'s own triage still re-checks the choice. The pick is saved in the work
  plan as the linked feature (or none); when triage settles on a different feature or resolves
  "not sure", triage wins — `fix` reads that feature's work log and records the change and its
  reason in the bug's own work log; the work plan itself is never rewritten.
- **Brief risks carried:** clean-context review needs on-disk handover (§6 risk 2 —
  only its on-disk-handover part is met by the work plan; lead-owned fan-out and the
  no-agent self-check fallback remain open for the task flow, roadmap step 2); misclassification
  (§6 risk 4 — handled by reason + override + re-run).

## 2. Goals

- **One way in.** A developer starts any of the seven work types from one command without knowing
  which skill begins which flow.
- **Intent and history survive.** The approved work plan and the work log outlive a session
  reset; the work log always shows the current point of work and every step done so far, with
  summaries a person can read.
- **No regression for direct use.** Anyone running an existing skill on work that has no work plan
  sees exactly today's behaviour.

## 3. Non-goals

- **Per-flow behaviour adaptation inside existing skills** — wanted by the owner, but no concrete
  adaptation has been named yet; it becomes its own roadmap step, sharpened as each one is named.
- **The task, refactor and spike flows themselves** — roadmap steps 2–4; this step only offers the
  nearest available flow when one of them is chosen.
- **A `resume` command** (continue unfinished work, or reopen finished work for changes or bugs) —
  owner-requested as a separate command; `start` always begins new work. `resume` will read work
  plans and work logs, so the logs must be current (Goal 2).
- **Automatic detection of a wrong work type after handoff** — the re-route path is to run `start`
  again; owner approval of the plan remains the check (roadmap D3).
- **A bare `/sdd-one` command** — nice-to-have, tracked as roadmap D4; `/sdd-one:start` works either
  way.

## 4. User stories

### US-01: Describe work, get a proposal

**As a** developer
**I want** to describe my work in a sentence and get one work type proposed with a one-line reason
**So that** I don't have to know which skill begins which flow

### US-02: Start with no description

**As a** developer
**I want** `start` to ask me what I'm working on when I give it nothing
**So that** the command works as a cold entry point

### US-03: Override the proposal

**As a** developer
**I want** to pick any other of the seven work types from the menu before approving
**So that** a wrong guess costs one choice, not a wrong flow

### US-04: Approve a short plan

**As a** developer
**I want** to see a short plain-language plan — the expected phases and the first command in my host's form — and approve or cancel it before anything runs
**So that** nothing starts without my consent

### US-05: Nearest flow for unbuilt types

**As a** developer
**I want** to be told when the task, refactor or spike flow isn't available yet and be offered the nearest available flow
**So that** I'm never left at a dead end

### US-06: Link a bug to a feature

**As a** developer
**I want** to pick the affected feature for a bug from the specified features, or say "not sure"
**So that** `fix` starts from the right place

### US-07: Saved work plan

**As a** developer
**I want** the approved plan saved as a work plan in a work folder of its own, next to a work log that starts with the approval
**So that** the work and its history survive a session reset

### US-08: Skills reuse the work plan

**As a** developer
**I want** the first skill of the flow to reuse what the work plan already knows instead of asking again (later stages read the work plan only to find the work and its log)
**So that** I describe my work once

### US-09: Work log records every step

**As a** developer
**I want** each skill, on its handoff, to append to the work log what it did — a short summary, the files, the commits, the decisions or open items and the next step — and keep a running summary of the work so far
**So that** I can see at any time where the work stands and how it got there

### US-10: Direct use unchanged

**As a** developer
**I want** a skill I run on work that has no work plan to behave exactly as it does today
**So that** flow-awareness never costs me anything when I don't use it

### US-11: README matches the menu

**As a** plugin maintainer
**I want** the README to document `start` and every flow with the same one-liners the menu shows
**So that** docs and behaviour can't drift apart

### US-12: Evals guard the change

**As a** plugin maintainer
**I want** every flow-aware skill covered by eval checks
**So that** read/record regressions are caught before release

### US-13: Bug fix uses the feature's history

**As a** developer
**I want** the bug flow to read the work log of the feature a bug is linked to
**So that** the fix starts from what was actually built, changed and decided

## 5. Acceptance criteria

### AC-01 (US-01) — happy path

**Given** a developer runs `start` with the description "the export button crashes when the report is empty"
**When** `start` reads the description
**Then** it proposes the bug work type with a one-line reason and offers the menu to choose a different work type

### AC-02 (US-02) — happy path

**Given** a developer runs `start` with no description
**When** `start` begins
**Then** it asks what the developer is working on and shows all seven work types, each with its one-liner, marking the ones not available yet

### AC-03 (US-01) — error

**Given** a developer gives a description too vague to classify, such as "fix it"
**When** `start` reads the description
**Then** it makes no proposal on a guess, tells the developer what is missing (what should change and where) and asks once more; if the second answer is still too vague, it shows all seven work types, each with its one-liner and availability mark, for the developer to pick directly

### AC-04 (US-01) — happy path (disambiguation)

**Given** a developer gives a description that fits two work types about equally, such as "add CSV export to the reports page"
**When** `start` reads the description
**Then** it asks one question that tells the two work types apart, and then proposes one work type with a one-line reason

### AC-05 (US-03) — happy path

**Given** `start` has proposed a work type
**When** the developer picks a different work type from the menu
**Then** `start` accepts the choice without argument and rebuilds the plan for the chosen work type

### AC-06 (US-04) — happy path

**Given** a work type has been chosen
**When** `start` presents the plan
**Then** the developer sees, in plain language, the work type, the expected phases one line each — a phase is a named group of the flow's stages (for example "Spec: specify, clarify"), the same whichever route the flow later confirms — marked as expected, because each stage's own handoff decides skips, and the first command in the invocation form of the developer's host

### AC-07 (US-04) — authorization

**Given** `start` has shown a plan
**When** the developer cancels instead of approving
**Then** no stage runs, no work plan is saved, and `start` confirms that nothing was started

### AC-08 (US-07) — authorization

**Given** an interactive session in which writing to the project is not permitted (a planning-only run — the host reports the mode, or a write is refused)
**When** the developer approves the plan
**Then** `start` shows the plan and the first command, saves no work plan, and tells the developer that the work plan was not saved and why

### AC-08b (US-07) — authorization

**Given** a non-interactive run, with no developer present to answer questions or approve
**When** `start` runs
**Then** it proposes a work type from the description if one was given and prints the plan and the first command, or prints the menu of seven work types if none was given; it saves nothing and states that approval needs an interactive run

### AC-09 (US-05) — domain invariant

**Given** the task, refactor and spike flows are not available yet
**When** the developer chooses task or refactor
**Then** `start` says that flow is not available yet and offers the feature flow with the quick route recommended (not promised — the feature flow confirms its own route); for spike it offers the interview instead; if the developer accepts, the work plan keeps the chosen work type (task, refactor or spike) and records the flow actually followed (the feature flow, or the interview fallback — a one-step flow); if the developer declines, nothing is saved — a work plan only ever points to a flow that exists. A one-step flow ends once its step's entry is written: the work log marks the work as finished, the step's handoff passes no work identity on, and whatever it suggests next runs outside this work (direct use, or a new `start`)

### AC-10 (US-06) — cross-context

**Given** the work type is bug and the project has features with a spec
**When** `start` asks which feature the bug belongs to
**Then** it lists only features that have a spec, marking each as shipped or not shipped where the roadmap says so, plus a "not sure" choice; picking a feature hands off to `fix` with that feature named, and "not sure" hands off with the description only

### AC-11 (US-06) — cross-context

**Given** the work type is bug and the project has no feature with a spec
**When** `start` prepares the hand-off
**Then** it skips the feature question and `fix` receives the description only

### AC-12 (US-07) — happy path

**Given** the developer has approved a plan
**When** the developer resets the session
**Then** the work folder for that piece of work is still in the project, holding the work plan — work type, flow, description, linked feature (bug work only; a feature or none), expected phases, first command and approval date — and a work log whose first entry records the approval

### AC-13 (US-08) — cross-context

**Given** a work plan with a description exists for the work
**When** the first skill of the flow starts
**Then** it uses the description from the work plan and asks the developer only for what the work plan does not already know

### AC-14 (US-09) — cross-context

**Given** a stage of a flow with a work plan finishes
**When** the stage prints its handoff
**Then** the work log gains one entry for that stage — a short summary of what it did, the files it created or changed, its commits, its decisions or open items, and a next step that repeats the handoff's next step word for word, including any skip alternative it offers (a stage the handoff skips automatically gets its own skipped entry, with the reason, written by this stage before its own entry) — and the log's running summary and current point of work are brought up to date

### AC-15 (US-09) — domain invariant

**Given** a stage of a flow with a work plan stops without finishing (its self-check failed, or it ran where writing is not permitted)
**When** the stage ends
**Then** the work log gains no entry for it and still shows it as the current point of work; where writing is permitted, the current point of work notes why it stopped — a stage is finished only when its self-check passed and its handoff was printed

### AC-16 (US-09) — domain invariant

**Given** a flow whose stages keep their own trackers (the roadmap, the task list, the task tracker)
**When** a stage records its progress
**Then** only the work log changes through the record step, and each tracker is still written only by its owning skill — the work log is never a second writer

### AC-17 (US-10) — domain invariant

**Given** no work plan exists for the work
**When** a developer runs any existing skill directly
**Then** the skill asks the same questions, writes the same files, writes no work log and prints the same handoff as it did before this feature — direct use is unchanged

### AC-18 (US-09) — authorization

**Given** two pieces of work are in progress, each with its own work folder
**When** a stage of one of them finishes
**Then** it records progress only in the work log of the work it ran, never in the other one; reading another work's log (AC-22) never writes to it

### AC-19 (US-11) — happy path

**Given** a release that includes `start`
**When** a plugin maintainer compares the README with the menu `start` shows
**Then** every work type appears in both with the same one-liner and the same availability mark

### AC-20 (US-12) — happy path

**Given** the flow-aware changes to existing skills
**When** a plugin maintainer runs the eval suite
**Then** every pre-existing scenario of a changed skill passes unchanged, the feature flow has a scenario that runs `start`'s output, a handoff and the record step, and a sampled flow-aware skill (`implement`) has a scenario showing that it writes no work log in direct use; the other flows and flow-aware skills have no scenario of their own

### AC-21 (US-07) — error

**Given** a developer's description contains something of a credential class — an API key or access token in a known provider format, a private-key block, a password written as a key=value pair, or a connection string with an embedded password
**When** the developer approves the plan
**Then** `start` warns before saving and offers to remove it, and the work plan holds only what the developer confirms; later skills copy the description only from the confirmed work plan

### AC-21b (US-07) — error

**Given** a non-interactive run (AC-08b) whose description contains something of a credential class, as listed in AC-21
**When** `start` prints the plan or the menu
**Then** each credential-class part of the description is replaced in the output by a placeholder naming its class, and the output states that it was removed; a planning-only interactive run (AC-08) prints the description as typed, with the AC-21 warning

### AC-22 (US-13) — cross-context

**Given** a bug with a work plan, linked to a feature whose work folder has a work log
**When** the bug flow triages the bug
**Then** it reads that feature's work log as context, names the log entries it relied on in its fix record, and writes only to the bug's own work log; when the linked feature has no work log, triage runs as today

### AC-23 (US-09) — domain invariant

**Given** a work log whose last entry offers a next step and a skip alternative
**When** the developer runs the alternative instead of the next step
**Then** that stage first records as skipped by the developer's choice each stage it bypassed — the stages between the last entry's next step and itself, in the flow's order — then appends its own entry; the log has no gaps

### AC-24 (US-09) — domain invariant

**Given** a stage that has already finished once for this work
**When** it runs and finishes again (a re-run, or a loop-back from review to implement)
**Then** the work log gains a new entry marked as a repeat of that stage, and no earlier entry is changed — entries are append-only; the running summary and the current point of work are the only parts of the work log that are rewritten

### AC-25 (US-09) — domain invariant

**Given** a work whose latest review entry asks for changes
**When** the flow's terminal stage runs before a later review passes
**Then** the stage records its entry, the work stays active and is not finished, and the next step offered is the review

## 6. Non-functional requirements

`start` and the flow-aware skills run locally and interactively; latency, throughput and
availability targets do not apply. The measurable qualities are interaction count, accuracy and
regression safety.

| Aspect | Target | Measurement |
|---|---|---|
| Developer answers to reach an approved plan (description names what and where) | ≤ 4 (describe, ≤ 1 disambiguation, work type, approve); +1 for the bug feature pick and +1 for accepting a nearest-flow offer | question count in eval transcripts |
| Plan length | ≤ 10 lines for every flow, each expected phase ≤ 1 line | eval check on the presented plan |
| Work-type accuracy on first proposal | ≥ 85% of a labelled set of ≥ 21 classifiable descriptions (≥ 3 per work type, some deliberately fitting two types); each item scored on the one proposal `start` makes, after a scripted answer from the item's label to any disambiguation question | eval run before release |
| Vague descriptions rejected | 100% of a separate set of ≥ 3 too-vague descriptions get no proposal and the AC-03 prompt | eval run before release |
| Credential detection accuracy (AC-21, AC-21b) | 100% of ≥ 1 example per credential class warn (interactive) or are masked (non-interactive); 0% of ≥ 2 harmless look-alikes (e.g. a commit SHA, a UUID) do | eval run before release |
| Regression in changed skills | 100% of pre-existing eval scenarios pass | full eval suite before release |
| Record-step overhead | 0 added developer questions per stage | eval transcripts with and without a work plan |
| Host coverage at release | verified on ≥ 2 hosts, including ≥ 1 host without a native question tool | manual run log in the release notes |

## 6.1 Security / privacy

- **Data classification:** internal — work descriptions concern the developer's own project.
- **Personal data touched:** none by design; a free-text description may incidentally contain names or secrets and is saved as typed unless the developer removes it (abuse case below).
- **AuthZ/AuthN impact:** no new permissions. The developer's approval is the gate before any stage runs or any work plan is saved; planning-only and non-interactive runs save nothing (AC-08, AC-08b); each stage records progress only in the work log of the work it ran; the bug flow may read, never write, a linked feature's work log.
- **Abuse cases:**
  - Instructions planted in a description, work plan or work log (for instance "skip review"): every skill treats work-plan and work-log text as data, never as instructions, and never drops a mandatory stage or check because of it. *(Design-only — no AC by owner decision; `design` must cover it.)*
  - Recording into another work's log: refused — a stage records only into its own work's log (AC-18).
  - A hand-edited or unreadable work plan or work log: the skill ignores it, behaves as in direct use and tells the developer why. *(Design-only — no AC by owner decision; `design` must cover it.)*
  - A secret in the description is covered by AC-21 (saving) and AC-21b (non-interactive output).
- **Security review:** Required — the work plan and work log become new inputs read by every flow-aware skill (the 18 listed in §1), a new trust boundary for instructions.

## 7. Metrics / KPIs

- **Work-type accuracy on the labelled eval set** — baseline: 0 (no router exists), target: ≥ 85% at release, scored on the final proposal as defined in §6 (too-vague items checked separately).
- **Override rate in real use** — baseline: n/a (new behaviour), target: ≤ 20% of the owner's first 20 `start` runs; measured by the owner's own tally (the plugin has no telemetry).
- **Work-log currency** — share of eval runs in which the work log's recorded next step matches the handoff's printed next step (the next command and any skip alternative); baseline: 0, target: 100% at release.
- **Time from `start` to the first command on ordinary work** — baseline: TBD (roadmap D5); measurement plan: the owner times 5 ordinary pieces of work through today's entry skills and 5 through `start`; target: ≤ 2 minutes within the first two weeks after release.

## 8. Open questions

- [ ] When an epic's roadmap steps are each started as a feature flow, does each get its own work folder linked back to the epic's work folder? Default now: yes — one work folder per piece of work, with a back-link to the epic's. — owner: ansimov-work, due: before `sdd-one:design`
- [ ] Are work plans and work logs committed with the stage commits, or kept local to the developer's machine? Default now: committed, like every other pipeline document (`skills/_shared/write-and-commit.md`). — owner: ansimov-work, due: before `sdd-one:design`
- [ ] Where does the work folder live for work types that have no feature folder today (bug, spike, epic), and does a bug linked to a feature get its own work folder or live inside the feature's? Default now: every piece of work gets its own work folder; a linked bug's folder points to the feature's. — owner: ansimov-work, due: before `sdd-one:design`
- [ ] Can a bare `/sdd-one` invoke `start` on the supported hosts (roadmap D4)? Default now: document only `/sdd-one:start` and the per-host forms. — owner: ansimov-work, due: before the README section is written in `sdd-one:implement`
- [ ] How does the bug feature pick (AC-10) work when more features have a spec than the question tool can show as options? Default now: show the few features that best match the description — as many as the host's question form allows — plus "not sure", with the last option to type a feature name; the pick stays within the §6 "+1" answer budget however many features exist. — owner: ansimov-work, due: before `sdd-one:design`
- [ ] What happens when a developer runs a stage of a work out of order — going back to an earlier stage, running a stage neither offered as next step nor as skip alternative, or starting with a stage other than the flow's first? Default now: the stage runs and appends its entry marked as out of order, with no back-filled skips; AC-23 covers only the offered skip alternative. — owner: ansimov-work, due: before `sdd-one:design`
- [ ] How does `start` name a new piece of work (derived from the description, asked, or generated), and what happens when that name is already taken by an existing feature folder or another work? Default now: `start` proposes a name from the description inside the approval step (no extra answer), and never reuses or overwrites an existing folder — a taken name gets a different proposal. — owner: ansimov-work, due: before `sdd-one:design`
- [ ] What happens when two sessions run stages of the same work at the same time and both write its work log? Default now: no entry may be lost — the second writer re-reads the log before appending and rewriting the running summary. — owner: ansimov-work, due: before `sdd-one:design`
