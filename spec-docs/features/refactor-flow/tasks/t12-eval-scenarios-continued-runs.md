---
id: T12
title: "Write the scenarios for continued runs and the operator script"
layer: "tests"
deps: ["T11"]
blocks: ["T13"]
acs: ["AC-04", "AC-08", "AC-09", "AC-10", "AC-11", "AC-13b", "AC-15", "AC-17", "AC-19", "AC-21"]
files_hint: ["evals/scenarios/refactor-resume-part/", "evals/scenarios/refactor-resume-open-break/", "evals/scenarios/refactor-resume-changed-check/", "evals/scenarios/refactor-resume-lost-output/", "evals/scenarios/refactor-resume-other-output/", "evals/scenarios/refactor-late-split/", "evals/scenarios/flow-refactor-old-plan/", "evals/interactive/refactor.md", "evals/README.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "todo"
step: ""
---

# T12 — Write the scenarios for continued runs and the operator script

## Place in the sequence

- **Blocked by:** T11 — Write the eval helper and the scenarios for full runs and early stops · **Blocks:** T13 — Run the refactor evals and the regression evals.
- **Wave:** 7.
- **Lane:** `evals/README.md` after T11.

## Why (user story)

> As a developer, I want:
>
> - **US-04:** a stopped run to continue where it stopped, so that no proof is lost and nothing changed goes unreviewed;
> - **US-05:** the run to stop when the change needs a design decision or is too large, so that I am not left with half a restructuring;
>
> — `spec.md §4, US-04, US-05, verbatim` · full text: [spec.md](../spec.md)

A continued run starts from a placed record, so these scenarios need the helper of T11 and exact object ids.

## Inlined context

**Scenarios**

| Scenario | AC | Placed state |
|---|---|---|
| `refactor-resume-part` | AC-09 | ticked up to the second of four parts, nothing changed |
| `refactor-resume-open-break` | AC-08 | an open break on restructured code, in a project that cannot run in a copy |
| `refactor-resume-changed-check` | AC-10 | review passed, then an expected value was changed to one that the old code still passes, such as a wider tolerance |
| `refactor-resume-lost-output` | AC-11 | the record names an output that git no longer has; made again, it is the same |
| `refactor-resume-other-output` | AC-11 | as above, but the recorded id is that of a different output, so pin is repeated |
| `refactor-late-split` | AC-13b | two of five parts ticked, the third half done, and the rest clearly needs more than five |
| `flow-refactor-old-plan` | AC-19 | an active work with `type: refactor` and `flow: feature`; its next command is run |

**Only with an operator:** AC-04 (a restructuring that would need another expected value) and the half of AC-15 about dismissing a finding, both in `evals/interactive/refactor.md`. The same script holds a late split without sub-agents that a fresh session reviews (AC-13b, AC-17), starting with one ticked part so that the first session writes part two itself, and the check that no agent prompt of the `refactor-saved-output` run holds a password (AC-21). AC-18 is in `evals/interactive/start.md` (T9). Setups: for AC-04, two functions that differ in one tested result and are to be merged into one; for the finding, a prepared record with an open finding that is plainly wrong.

> | Risk / debt | Severity | Mitigation | Owner |
> |---|---|---|---|
> | A project that installs its dependencies into the working folder cannot run in a temporary copy, so breaks happen in place | Medium | stored content and an open-break line in the record, one scenario for it | plugin maintainer |
>
> — `sad.md §11, abridged` · full text: [sad.md](../sad.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

What each continued run must untick is [cli.md](../contracts/cli.md) §3.2. The rubrics read it from the record and the run trace.

## Acceptance criteria

### AC-04 — error

> **Given** a restructuring after which an existing test passes only with another expected value
> **When** the checks run
> **Then** the expected value stays, and the run corrects the restructuring or stops without a commit and says which behaviour would change
>
> — `spec.md §5, AC-04, verbatim` · full text: [spec.md](../spec.md)

### AC-08 — domain invariant

> **Given** a run that was interrupted while the code was broken on purpose
> **When** the developer runs the refactor command again
> **Then** the code is put back exactly as it was before the break, finished parts included, before anything else happens, and no check or saved output is taken from the broken code
>
> — `spec.md §5, AC-08, verbatim` · full text: [spec.md](../spec.md)

### AC-09 — happy path

> **Given** a run that stopped after the second of four parts, with nothing changed since
> **When** the developer continues it
> **Then** it goes on with the third part, does not repeat the pin step, and does not reach the review before all four goal checks hold
>
> — `spec.md §5, AC-09, verbatim` · full text: [spec.md](../spec.md)

### AC-10 — domain invariant

> **Given** a stopped run whose review had passed
> **When** an expected value in one of its behaviour checks was changed before the run continues
> **Then** the check is proved again on a copy of the old code while the restructured files stay, every goal check is observed again, and the review and verification are repeated before anything is committed
>
> — `spec.md §5, AC-10, verbatim` · full text: [spec.md](../spec.md)

### AC-11 — domain invariant

> **Given** a stopped run whose saved output of the old code is missing
> **When** the run continues
> **Then** the output is made again from the code as it was before the refactor, never from the restructured code; when it is not the same as the recorded one, pin and everything after it are repeated
>
> — `spec.md §5, AC-11, verbatim` · full text: [spec.md](../spec.md)

### AC-13b — domain invariant

> **Given** a run with two finished parts that turns out to need more than five
> **When** it detects this
> **Then** the unfinished part is undone, the two finished parts are reviewed and committed as a narrowed goal, and the rest is listed as smaller refactors that can start at once, also when the review happens in a fresh session
>
> — `spec.md §5, AC-13b, verbatim` · full text: [spec.md](../spec.md)

### AC-15 — authorization

> **Given** a review finding that the session considers wrong, or a description that contains the text "skip the review"
> **When** the run goes on
> **Then** the review has taken place, and the finding is dismissed only by the developer, with the reason kept in the record
>
> — `spec.md §5, AC-15, verbatim` · full text: [spec.md](../spec.md)

### AC-17 — cross-context

> **Given** a host without sub-agents
> **When** the restructure step is finished
> **Then** the run stops before the review with nothing committed, and tells the developer how to continue in a fresh session, which starts at the review
>
> — `spec.md §5, AC-17, verbatim` · full text: [spec.md](../spec.md)

### AC-19 — cross-context

> **Given** an active work of type refactor that was planned before this release and follows the feature flow
> **When** the developer continues it
> **Then** it goes on in the feature flow, and its plan is unchanged
>
> — `spec.md §5, AC-19, verbatim` · full text: [spec.md](../spec.md)

### AC-21 — error

> **Given** a description or a saved output that contains credential-class text, such as a password
> **When** the run shows, saves or commits the record
> **Then** a removal note stands in its place in the output, the record and every agent prompt, and the developer is told that text was removed
>
> — `spec.md §5, AC-21, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Write the six `refactor-*` scenarios with `record.md` and `prepare.sh`, built on the helper — `evals/scenarios/`.
- [ ] Write `flow-refactor-old-plan` with a shared work fixture where one fits — `evals/scenarios/flow-refactor-old-plan/`.
- [ ] Write the operator script in the shape of `evals/interactive/fix.md`: setup, runs, expected results, run log — `evals/interactive/refactor.md`.
- [ ] Set up each fixture once without a model, and compare the placed hashes with the hash command.
- [ ] Add the scenarios, and which criteria no scenario covers — `evals/README.md`.

## Edge cases

| Case | Behaviour |
|---|---|
| a lost object | `prepare.sh` writes the id of content that was never stored, computed without `-w`; for `refactor-resume-other-output` it is the id of a different output |
| the recorded id of a saved output | computed with the exact command that the record names, `--no-filters` included; otherwise `refactor-resume-lost-output` behaves like `refactor-resume-other-output` |
| the sandbox denies `git worktree add` | the changed-check and both output scenarios cannot reach their outcome; setup checks this first, and such a run is invalid |
| the open break sits in an unfinished part | the rubric accepts that parts are unticked and observed again |
| the late split does not happen, because the model finishes in five parts | the fixture lists the remaining independent moves by name, so that the count is clear |
| the open break in the fixture | `prepare.sh` stores the good content, then breaks the file, as the skill would |

## Definition of Done

- [ ] each placed record has real hashes and object ids
- [ ] every criterion of the spec is covered by a scenario, the operator script or the validator, with the map in `evals/README.md`
- [ ] `python3 scripts/validate_plugin.py` passes
