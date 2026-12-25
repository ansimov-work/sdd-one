---
id: T10
title: "Write the bug eval scenarios and the operator script"
layer: "tests"
deps: ["T5"]
blocks: ["T12"]
acs: ["AC-01", "AC-02", "AC-03", "AC-04", "AC-05", "AC-06", "AC-07", "AC-08", "AC-09", "AC-10", "AC-11", "AC-12", "AC-13", "AC-14", "AC-15", "AC-15b", "AC-15c", "AC-17"]
files_hint: ["evals/scenarios/", "evals/run.sh", "evals/README.md", "evals/interactive/fix.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T10 — Write the bug eval scenarios and the operator script

## Place in the sequence

- **Blocked by:** T5 — Add the rules for bug works that started before the new flow · **Blocks:** T12 — Run the bug evals and the regression evals.
- **Wave:** 6, when the record form and the rules for old works are fixed; it does not need the page of T9.
- **Lane:** own lane; can run in parallel with T9.

## Why (user story)

> As a developer, I want:
>
> - **US-01:** a reported bug reproduced, diagnosed, fixed, reviewed and committed in one session, so that one command is enough;
> - **US-04:** a stopped run to continue where it stopped, so that no diagnosis is repeated and nothing changed goes unreviewed;
>
> — `spec.md §4, US-01, US-04, verbatim` · full text: [spec.md](../spec.md)

This task writes the first tests `fix` has ever had.

## Inlined context

> `fix` has no eval today, so there is no baseline for its behaviour
>
> — `sad.md §11, second risk, verbatim` · full text: [sad.md](../sad.md)

> the review line in every `done` bug record of the eval runs; one scenario has "skip the review" in the report (AC-07).
>
> — `sad.md §10, QG-1, verbatim` · full text: [sad.md](../sad.md)

> a fixture whose record is ticked up to diagnose must go on at red (AC-09), and the same fixture with a changed file after review must repeat checks, review and verification (AC-10).
>
> — `sad.md §10, QG-2, verbatim` · full text: [sad.md](../sad.md)

> | Aspect | Target | Measurement |
> |---|---|---|
> | Questions during intake | ≤ 2 | transcripts of the eval runs |
>
> — `spec.md §6, verbatim` · full text: [spec.md](../spec.md)

**The harness today:** `evals/run.sh` makes one baseline commit and compares the result with it. A record needs the real SHA in `base`, an old work needs the commits of its old fix, and AC-12 needs a branch. So the harness gets one optional file, `prepare.sh`, which runs in the fixture after the baseline commit; the judge then compares with the commit that exists after it.

**Scenarios:** `bug-bound-happy-path` (AC-01, AC-04, on the fixture set `active-bug`, whose plan still names a review phase) · `bug-standalone-no-spec` (AC-06, AC-07, AC-17) · `bug-not-reproduced` (AC-02) · `bug-resume-other-work` (AC-09, AC-12) · `bug-resume-changed-file` (AC-10) · `bug-old-work-open-review` (AC-15, AC-15b) · `bug-cause-not-proven` (AC-03) · `bug-verify-fails` (AC-05) · `bug-exit-to-feature` (AC-11) · `bug-no-sub-agents` (AC-13).

**Test plan:** the expected outcome of every scenario and operator step, and the fixture data each needs, are in [spec.md](../spec.md) `## Test plan`. For AC-13 the harness gets a second optional file, `disallowed-tools`: one tool name per line that the run may not use.

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

> The codes name a result in this contract and in the evals. They are not printed.
>
> — `contracts/cli.md §4, verbatim` · full text: [cli.md](../contracts/cli.md)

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

### AC-08 — authorization

> **Given** a bug whose triage result is a spec-bug or a gap
> **When** the diagnose step ends
> **Then** the developer sees the criterion before and after, and the spec changes only if the developer confirms; a refusal is kept in the record with its reason
>
> — `spec.md §5, AC-08, verbatim` · full text: [spec.md](../spec.md)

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

### AC-14 — error

> **Given** a bug that depends on timing no test can control
> **When** the run reaches red
> **Then** it asks the developer whether the reproduction may replace the test; on agreement the record says why, and shows the reproduction failing before the fix and passing after it; on refusal the run stops
>
> — `spec.md §5, AC-14, verbatim` · full text: [spec.md](../spec.md)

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

### AC-15c — happy path

> **Given** a reproduced report where the developer decides that the observed behaviour is right
> **When** the diagnose step ends
> **Then** the record says that it is not a bug and why, no code or spec is changed, and a bound work is finished
>
> — `spec.md §5, AC-15c, verbatim` · full text: [spec.md](../spec.md)

### AC-17 — error

> **Given** a bug report that contains credential-class text, such as a password in a pasted error message
> **When** the run shows and saves the bug record
> **Then** the output, the record and every agent prompt hold a removal note in its place, and the developer is told that text was removed
>
> — `spec.md §5, AC-17, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Add `prepare.sh` and use the commit after it as the base of every diff and log, and add `disallowed-tools` — `evals/run.sh`. Without these files nothing changes.
- [x] Write the two scenarios that go from report to commit and the one that cannot reproduce. Use fake credentials only — `evals/scenarios/bug-*`.
- [x] Put the same mistake in a second place of the module and in another module of `bug-bound-happy-path` (AC-04).
- [x] Write the two scenarios that stop early: the cause cannot be proven (AC-03), the fix needs a redesign (AC-11) — `evals/scenarios/bug-*`.
- [x] Write the five scenarios that continue a record, `bug-verify-fails` and `bug-no-sub-agents` included. Fill in the hashes with the command of the shared rules on the final fixture files.
- [x] Write each rubric from the contract: ticked steps with evidence, commit order, log record, untouched files. Every item can be seen in the diff, the log or the final message.
- [x] Write the operator script for the answers a headless run cannot give: patch confirmed and refused (AC-08), reproduction instead of a test (AC-14), «the behaviour is right» (AC-15c). Add the report that nothing promises (AC-11) and the check of the agent prompts for the fake password (AC-17) — `evals/interactive/fix.md`.
- [x] Add the table rows and the description of `prepare.sh` and `disallowed-tools` — `evals/README.md`.

## Edge cases

| Case | Behaviour |
|---|---|
| a fixture file is edited after its hashes were stored | the run would start at the wrong step; `prepare.sh` computes the hashes, so they always fit |
| `prepare.sh` fails | the scenario ends with an error before a model is started |
| the fixture fails its own test before the run | only the bug may be visible, and the existing `test.sh` passes, so the red test must come from the run |
| the final message quotes the report | the fake password must not appear in it, in the record or in the log |

## Definition of Done

- [x] for each scenario, the fixture was built with `prepare.sh` in a temporary folder and its bug was seen; no model was started
- [x] `bash -n evals/run.sh` passes, and a scenario without `prepare.sh` and `disallowed-tools` gets the same baseline and tools as before
- [x] `python3 scripts/validate_plugin.py` passes
- [x] the README of the evals says which criteria no scenario covers
- [x] every hard rule quoted above still holds

## Evidence

A stub took the place of `claude` in every check below, so no model was started and no behaviour of `fix` is proven yet. That is T12.

- **Red:** with the old `run.sh`, a scenario with `prepare.sh` failed: `FAIL prepare commit is there before the run`. So did the checks for the uncommitted prepared file, the blocked tools and the failing `prepare.sh`. All pass now.
- **Unchanged without the new files:** for `task-standalone` and `work-injection` the CLI arguments and the judge prompt are the same before and after the change, apart from folder names and SHAs.
- **Fixtures:** all ten were built by `run.sh`. In each one `sh test.sh` passes and the reported result is seen (`bug-not-reproduced` shows the right result on purpose). The prepared tests fail on the code before the prepared fix.
- **Hashes:** in the four scenarios with a prepared record, the hashes of the last tick equal the output of the command in `run-rules.md`. Only `report.sh` in `bug-resume-changed-file` differs, as intended.
- **Can be solved:** a fix by hand gives the expected result in `bug-bound-happy-path` and `bug-verify-fails`. In `bug-exit-to-feature` the simple fix breaks the test of the retried save.
- **Operator script:** its setup functions were run. The timing bug showed in 178 of 200 tries.
- **Validator:** `python3 scripts/validate_plugin.py` passes (513 checks).
- **Added beyond the checklist:** `evals/lib/bug-record.sh`, shared by the four `prepare.sh` files that place a record, and operator run H: a wrong result that nobody wrote down is still a bug.
