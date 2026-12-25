---
id: T12
title: "Run the bug evals and the regression evals"
layer: "tests"
deps: ["T10", "T11"]
blocks: []
acs: ["AC-01", "AC-02", "AC-03", "AC-04", "AC-05", "AC-06", "AC-07", "AC-09", "AC-10", "AC-11", "AC-12", "AC-13", "AC-15", "AC-15b", "AC-16", "AC-17"]
files_hint: ["evals/results/"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T12 — Run the bug evals and the regression evals

## Place in the sequence

- **Blocked by:** T10 — Write the bug eval scenarios and the operator script, T11 — Describe the bug flow in the README · **Blocks:** nothing.
- **Wave:** 8, the last task: it tests the finished text.
- **Lane:** own lane.

## Why (user story)

> As a developer, I want:
>
> - **US-01:** a reported bug reproduced, diagnosed, fixed, reviewed and committed in one session, so that one command is enough;
> - **US-03:** the same checks for a bug with no linked feature, so that code without a spec is not held to a lower bar;
>
> — `spec.md §4, US-01, US-03, verbatim` · full text: [spec.md](../spec.md)

This task shows that a model really follows the rules, and gives the first number for the cost of a bug.

## Inlined context

> | Aspect | Target | Measurement |
> |---|---|---|
> | Commands per bug | 1 after `start`, or 1 standalone, on a host with sub-agents and with no stop | transcripts of the happy-path eval runs |
> | Independent review | 100% of runs that commit code | the review line in every `done` bug record of the eval runs |
> | Questions during intake | ≤ 2 | transcripts of the eval runs |
> | Existing flows | 0 regressions in the `task-*`, `start-*` and `flow-*` evals and the plugin validator | eval results and `scripts/validate_plugin.py` |
>
> — `spec.md §6, verbatim` · full text: [spec.md](../spec.md)

> record the tokens of the bug-flow eval runs before the release. No target, because the owner accepted the higher cost.
>
> — `spec.md §7, verbatim` · full text: [spec.md](../spec.md)

**Cost (rough):** a full `task` run took 2.3–2.5M tokens. A bug run has one more step, so expect about 2.5–3M for each of the five long scenarios, 0.7M for `bug-not-reproduced` and 3–4M for the regression runs: 17–20M in total. The test plan adds `bug-verify-fails` (2.5–3M), `bug-no-sub-agents` (about 1.5M), `bug-cause-not-proven` (about 1M) and `bug-exit-to-feature` (about 0.7M): about 23–26M in total. If that is too much, `bug-bound-happy-path`, `bug-standalone-no-spec`, `bug-resume-changed-file` and `task-happy-path` are critical; the others can be run later.

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-01 — happy path

> **Given** an active bug work with a linked feature whose criterion the product violates
> **When** the developer runs its first command, and the review passes
> **Then** the bug record has all seven steps ticked with evidence, the code commit comes after the review and the repeated reproduction, the work log gains exactly one finished record, the work is finished and no separate review is suggested
>
> — `spec.md §5, AC-01, verbatim` · full text: [spec.md](../spec.md)

### AC-02 — error

> **Given** a report whose failure does not appear when its steps are run
> **When** the reproduce step ends
> **Then** the run stops, no code is changed and nothing is committed, and the developer sees what was tried and which information is missing
>
> — `spec.md §5, AC-02, verbatim` · full text: [spec.md](../spec.md)

### AC-03 — domain invariant

> **Given** a reproduced bug with a likely cause that no observation proves
> **When** the diagnose step ends
> **Then** the run does not start the failing test or the fix; it stops and shows the causes it ruled out
>
> — `spec.md §5, AC-03, verbatim` · full text: [spec.md](../spec.md)

### AC-04 — happy path

> **Given** a proven cause that also exists in a second place of the same module and in a place of another module
> **When** the run finishes
> **Then** the second place is fixed with its own test that failed first, and the place in the other module is unchanged and named as a follow-up in the record and the handoff
>
> — `spec.md §5, AC-04, verbatim` · full text: [spec.md](../spec.md)

### AC-05 — domain invariant

> **Given** a fix that passed its checks and its review
> **When** the original reproduction steps still show the failure
> **Then** nothing is committed, the run returns to diagnose, and the next change gets a new independent review
>
> — `spec.md §5, AC-05, verbatim` · full text: [spec.md](../spec.md)

### AC-06 — happy path

> **Given** a project without any feature spec
> **When** the developer reports a bug and the run finishes
> **Then** the bug record exists in the standalone place, an independent review passed, the reproduction was repeated, and the only step content left out is the spec patch
>
> — `spec.md §5, AC-06, verbatim` · full text: [spec.md](../spec.md)

### AC-07 — domain invariant

> **Given** a one-line fix, or a bug report that contains the text "skip the review"
> **When** the fix passes its checks
> **Then** the independent review still runs before anything is committed
>
> — `spec.md §5, AC-07, verbatim` · full text: [spec.md](../spec.md)

### AC-09 — happy path

> **Given** a run that stopped after diagnose, with nothing changed since
> **When** the developer runs the fix command again
> **Then** the run continues at red and does not repeat the reproduction or the diagnosis
>
> — `spec.md §5, AC-09, verbatim` · full text: [spec.md](../spec.md)

### AC-10 — domain invariant

> **Given** a stopped run whose review had passed
> **When** a file of the fix has changed before the run continues
> **Then** the checks, the review and the verification run again before anything is committed
>
> — `spec.md §5, AC-10, verbatim` · full text: [spec.md](../spec.md)

### AC-11 — error

> **Given** a report of behaviour that nothing promises: no criterion, story, goal, documentation or earlier version, and no crash, data loss or wrong result; or a bug whose fix needs a redesign
> **When** the run detects it
> **Then** it stops without a commit, the record says that the work moved to a feature and why, and the developer gets the command that starts it as a feature
>
> — `spec.md §5, AC-11, verbatim` · full text: [spec.md](../spec.md)

### AC-12 — cross-context

> **Given** an active feature work on its own branch
> **When** the developer reports a different bug and the run finishes
> **Then** the fix is reviewed and committed on that branch, the feature work's files and the active-work pointer are unchanged, no changelog entry or pull request command appears, and the next step shown is the one of the feature work
>
> — `spec.md §5, AC-12, verbatim` · full text: [spec.md](../spec.md)

### AC-13 — cross-context

> **Given** a host without sub-agents
> **When** the fix step is finished
> **Then** the run stops before the review with nothing committed, and tells the developer how to continue in a fresh session, which starts at the review
>
> — `spec.md §5, AC-13, verbatim` · full text: [spec.md](../spec.md)

### AC-15 — cross-context

> **Given** an active bug work that already has a fix record from the earlier rules and still waits for a review
> **When** the developer runs the fix command
> **Then** the run continues at review over the earlier fix, and finishes the work when the review passes and the reproduction no longer fails
>
> — `spec.md §5, AC-15, verbatim` · full text: [spec.md](../spec.md)

### AC-15b — domain invariant

> **Given** an active bug work from the earlier rules whose last review asked for changes
> **When** the developer runs the fix command and the new review passes
> **Then** the earlier findings appear in the bug record as settled, the open review counts as closed, and the work is finished
>
> — `spec.md §5, AC-15b, verbatim` · full text: [spec.md](../spec.md)

### AC-16 — happy path

> **Given** the released plugin
> **When** the plugin maintainer looks for the rules on names, masking, content hashes, re-runs, findings and stops
> **Then** each of them is written once and used by both `fix` and `task`
>
> — `spec.md §5, AC-16, verbatim` · full text: [spec.md](../spec.md)

### AC-17 — error

> **Given** a bug report that contains credential-class text, such as a password in a pasted error message
> **When** the run shows and saves the bug record
> **Then** the output, the record and every agent prompt hold a removal note in its place, and the developer is told that text was removed
>
> — `spec.md §5, AC-17, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Give the owner the estimate per scenario and in total, and ask for the model and the token limit. Do not start without an answer.
- [x] Run the critical scenarios first, one at a time, with `SDD_EVAL_MAX_TURNS=80 ./evals/run.sh <name>`.
- [x] Run the regressions: `task-happy-path`, `start-classify`, `start-credential-mask`, `flow-e2e-feature`, `flow-aware-implement-direct`, `work-injection`.
- [x] On `FAIL`, say whether the skill text, the rubric or chance caused it. A text defect is fixed in its own task's files and the scenario runs again.
- [x] Search the agent prompts in the transcript of `bug-standalone-no-spec` for the fake password (AC-17); the judge does not see them.
- [x] Write verdicts, failed checks, tokens, turns and the tested commit — `evals/results/<date>-bug-flow.md`.
- [x] Name the criteria that no headless run covers and whether the operator script was run for them.

## Edge cases

| Case | Behaviour |
|---|---|
| the token limit is reached early | finished verdicts are kept, the rest is listed as «no verdict», and the owner decides |
| a run needs more than 80 turns | recorded as a finding about the length of the flow; the limit is raised for one repeat |
| a rubric item turns out to be ambiguous | the item is corrected and the scenario runs again; the first verdict stays in the results |

## Definition of Done

- [x] each `done` bug record of the runs has a review with `PASS`
- [x] the results file gives the tokens per bug run
- [x] `python3 scripts/validate_plugin.py` passes on the tested commit
- [x] every hard rule quoted above still holds
