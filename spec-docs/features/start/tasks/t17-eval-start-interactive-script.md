---
id: T17
title: "Write the interactive operator script evals/interactive/start.md for the start dialogue on two hosts"
layer: "tests"
deps: ["T7"]
blocks: []
acs: ["AC-02", "AC-05", "AC-06", "AC-07", "AC-09", "AC-10", "AC-11", "AC-12", "AC-21"]
files_hint: ["evals/interactive/start.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "—"
---

# T17 — Write the interactive operator script for start

## Place in the sequence

- **Blocked by:** T7 — start complete · **Blocks:** — · **Wave:** 5.
- **Lane:** own lane.

## Why (user story)

> **As a** developer
> **I want** to see a short plain-language plan — the expected phases and the first command in my host's form — and approve or cancel it before anything runs
> **So that** nothing starts without my consent
>
> — `spec.md §4, US-04, verbatim` · full text: [spec.md](../spec.md)

This task writes the human-run script that proves the interactive dialogue — the part headless evals cannot prove.

## Inlined context

> For actual adaptive questioning, use
> [`interactive/interview.md`](./interactive/interview.md) with a human operator and retain the
> conversation. Do not report a headless scenario as proof of interactive behavior.
>
> — `evals/README.md §Interview 2.0 regression scenarios, abridged` · full text: [evals/README.md](../../../../evals/README.md)

> | Developer answers to reach an approved plan (description names what and where) | ≤ 3 (describe, ≤ 1 disambiguation, approve); +1 for the bug feature pick and +1 for accepting a nearest-flow offer | question count in eval transcripts |
> | Host coverage at release | verified on ≥ 2 hosts, including ≥ 1 host without a native question tool | manual run log in the release notes |
>
> — `spec.md §6, NFR rows, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. The approve runs create real work folders in a throwaway repo; the script checks them against cli.md §6.

## API contract

Questions `Q-PAUSE`, `Q-DESCRIBE`, `Q-TYPE`, `Q-NEAREST`, `Q-FEATURE`, `Q-APPROVE`, `Q-CREDENTIAL` and endings `start.approved`, `start.cancelled`, `start.nearest_flow_declined` — wording per cli.md §2.1 and §4.3.

— `contracts/cli.md §2.1 + §4.3, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-02 — happy path

> **Given** a developer runs `start` with no description
> **When** `start` begins
> **Then** it asks what the developer is working on and shows all seven work types, each with its one-liner, marking the ones not available yet
>
> — `spec.md §5, AC-02, verbatim` · full text: [spec.md](../spec.md)

### AC-05 — happy path

> **Given** `start` has proposed a work type
> **When** the developer picks a different work type from the menu
> **Then** `start` accepts the choice without argument and rebuilds the plan for the chosen work type
>
> — `spec.md §5, AC-05, verbatim` · full text: [spec.md](../spec.md)

### AC-06 — happy path

> **Given** a work type has been chosen
> **When** `start` presents the plan
> **Then** the developer sees, in plain language, the work type, the expected phases one line each — a phase is a named group of the flow's stages (for example "Spec: specify, clarify"), the same whichever route the flow later confirms — marked as expected, because each stage's own handoff decides skips, and the first command in the invocation form of the developer's host
>
> — `spec.md §5, AC-06, verbatim` · full text: [spec.md](../spec.md)

### AC-07 — authorization

> **Given** `start` has shown a plan
> **When** the developer cancels instead of approving
> **Then** no stage runs, no work plan is saved, and `start` confirms that nothing was started
>
> — `spec.md §5, AC-07, verbatim` · full text: [spec.md](../spec.md)

### AC-09 — domain invariant

> **Given** the task, refactor and spike flows are not available yet
> **When** the developer chooses task or refactor
> **Then** `start` says that flow is not available yet and offers the feature flow with the quick route recommended (not promised — the feature flow confirms its own route); for spike it offers the interview instead; if the developer accepts, the work plan keeps the chosen work type (task, refactor or spike) and records the flow actually followed (the feature flow, or the interview fallback — a one-step flow); if the developer declines, nothing is saved — a work plan only ever points to a flow that exists. A one-step flow ends once its step's entry is written: the work log marks the work as finished, the step's handoff passes no work identity on, and whatever it suggests next runs outside this work (direct use, or a new `start`)
>
> — `spec.md §5, AC-09, verbatim` · full text: [spec.md](../spec.md)

### AC-10 — cross-context

> **Given** the work type is bug and the project has features with a spec
> **When** `start` asks which feature the bug belongs to
> **Then** it lists only features that have a spec, marking each as shipped or not shipped where the roadmap says so, plus a "not sure" choice; picking a feature hands off to `fix` with that feature named, and "not sure" hands off with the description only
>
> — `spec.md §5, AC-10, verbatim` · full text: [spec.md](../spec.md)

### AC-11 — cross-context

> **Given** the work type is bug and the project has no feature with a spec
> **When** `start` prepares the hand-off
> **Then** it skips the feature question and `fix` receives the description only
>
> — `spec.md §5, AC-11, verbatim` · full text: [spec.md](../spec.md)

### AC-12 — happy path

> **Given** the developer has approved a plan
> **When** the developer resets the session
> **Then** the work folder for that piece of work is still in the project, holding the work plan — work type, flow, description, linked feature (bug work only; a feature or none), expected phases, first command and approval date — and a work log whose first entry records the approval
>
> — `spec.md §5, AC-12, verbatim` · full text: [spec.md](../spec.md)

### AC-21 — error

> **Given** a developer's description contains something of a credential class — an API key or access token in a known provider format, a private-key block, a password written as a key=value pair, or a connection string with an embedded password
> **When** the developer approves the plan
> **Then** `start` warns before saving and offers to remove it, and the work plan holds only what the developer confirms; later skills copy the description only from the confirmed work plan
>
> — `spec.md §5, AC-21, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `evals/interactive/start.md` in the shape of `evals/interactive/interview.md`: setup (throwaway repo with two specced features, one shipped in the roadmap), then numbered runs, each naming the AC, the exact operator answers, the expected output and the files to inspect.
- [ ] Runs: no description (AC-02); override (AC-05); plan check ≤ 10 lines (AC-06); cancel (AC-07); task → accept / decline, spike → interview (AC-09); bug with features (AC-10) and without (AC-11); approve, `/clear`, inspect the work folder (AC-12); credential warn + remove (AC-21); pause an active work (Q-PAUSE); count answers per run against the §6 budget.
- [ ] A run log template for the release notes, with one column per host; required: Claude Code + one of Codex CLI / Cursor.
- [ ] Add the script to `evals/README.md`'s interactive mention only if T20 has not yet regenerated it (else leave to T20).

## Edge cases

| Case | Behaviour |
|---|---|
| Host without a question tool | Same runs; answers typed as numbers; seven rows must still show |
| Pause → Cancel | Nothing written to either work (design-only, api-sync-report OQ-6) |
| Typed name taken at Change the name | `Name <x> is taken — proposing <other>.` |

## Definition of Done

- [ ] `evals/interactive/start.md` covers each listed AC with operator steps, expected output and an answer-count check.
- [ ] The run log template has the two-host requirement.
- [ ] every Hard Rule inlined above still holds
