---
id: T13
title: "Run the refactor evals and the regression evals"
layer: "tests"
deps: ["T9", "T10", "T12"]
blocks: []
acs: ["AC-01", "AC-02", "AC-02b", "AC-03", "AC-04", "AC-05", "AC-06", "AC-07", "AC-07b", "AC-08", "AC-09", "AC-10", "AC-11", "AC-12", "AC-13", "AC-13b", "AC-14", "AC-15", "AC-16", "AC-17", "AC-18", "AC-19", "AC-20", "AC-21"]
files_hint: ["evals/results/"]
owner: "ansimov-work"
estimate: "M"
context_budget: "L"   # justified: a run over all scenarios needs every criterion it judges
status: "todo"
step: ""
---

# T13 — Run the refactor evals and the regression evals

## Place in the sequence

- **Blocked by:** T9 — Let start offer the refactor flow, T10 — Describe the refactor flow in the README, the glossary and the skill diagram, T12 — Write the scenarios for continued runs and the operator script · **Blocks:** nothing.
- **Wave:** 8, the last task: it tests the finished text.
- **Lane:** `evals/results/` after T2.

## Why (user story)

> As a developer, I want:
>
> - **US-01:** a restructuring pinned, done, reviewed and committed in one session, so that one command is enough;
> - **US-04:** a stopped run to continue where it stopped, so that no proof is lost and nothing changed goes unreviewed;
>
> As a plugin maintainer, I want:
>
> - **US-08:** `refactor` to use the shared run rules, so that three short flows cannot drift apart.
>
> — `spec.md §4, US-01, US-04, US-08, verbatim` · full text: [spec.md](../spec.md)

This task shows that a model follows the rules, and gives the first number for the cost of a refactor.

## Inlined context

> | Aspect | Target | Measurement |
> |---|---|---|
> | Commands per refactor | 1 after `start`, or 1 standalone, on a host with sub-agents and with no stop | transcripts of the happy-path eval runs |
> | Independent review | 100% of runs that commit code | the review line in every `done` refactor record of the eval runs |
> | Proved checks | 100% of behaviour checks in finished runs have a quoted failure | the pin evidence in the records of the eval runs |
> | Questions before the pin step | ≤ 3 | transcripts of the eval runs |
> | Existing flows | 0 regressions in the `task-*`, `bug-*`, `start-*` and `flow-*` evals and the plugin validator | eval results and `scripts/validate_plugin.py` |
>
> — `spec.md §6, abridged` · full text: [spec.md](../spec.md)

> plan: record the tokens of the refactor eval runs before the release.
>
> — `spec.md §7, verbatim` · full text: [spec.md](../spec.md)

**Cost (rough, from the bug runs of 2026-12-24):** full runs 4 × about 4.5M, early stops 4 × about 1.2M, continued runs 6 × about 2.7M, `flow-refactor-old-plan` about 1.7M: about 41M for the new scenarios. Regressions (`task-*`, `bug-*`, `start-*`, `flow-*`, `work-injection`): about 34M. Together about 75M. Ask the owner for model, effort and token limit first.

**If the limit is too low:** critical are `refactor-bound-happy-path`, `refactor-rename-references`, `refactor-resume-open-break`, `refactor-resume-changed-check`, `task-happy-path` and `bug-bound-happy-path`.

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-01 — happy path

> **Given** an active refactor work on code whose tests cover the behaviour
> **When** the developer runs its first command and the review passes
> **Then** the record has all six steps ticked with evidence, every behaviour check held before and after, every goal check did not hold before and holds after, the restructuring is committed after review and verification, and the work is finished
>
> — `spec.md §5, AC-01, verbatim` · full text: [spec.md](../spec.md)

### AC-02 — domain invariant

> **Given** an existing test that runs the code to be restructured but does not look at its result
> **When** the pin step breaks that result for a moment
> **Then** the test does not count as a behaviour check; the restructuring starts only after a check has failed because of the wrong result, and the record quotes that failure
>
> — `spec.md §5, AC-02, verbatim` · full text: [spec.md](../spec.md)

### AC-02b — domain invariant

> **Given** code to be restructured with a branch or an edge case that no existing test checks
> **When** the record and pin steps end
> **Then** the gap is listed in the record as a behaviour and has a check of its own that was seen to fail, or the run stopped with the code unchanged; a high coverage percentage alone never closes a gap
>
> — `spec.md §5, AC-02b, verbatim` · full text: [spec.md](../spec.md)

### AC-03 — domain invariant

> **Given** a refactor that renames something existing tests refer to
> **When** the run finishes
> **Then** the tests changed only in those references, every edit is listed in the record, the same number of cases ran before and after, and the edited tests were shown again to notice a change
>
> — `spec.md §5, AC-03, verbatim` · full text: [spec.md](../spec.md)

### AC-04 — error

> **Given** a restructuring after which an existing test passes only with another expected value
> **When** the checks run
> **Then** the expected value stays, and the run corrects the restructuring or stops without a commit and says which behaviour would change
>
> — `spec.md §5, AC-04, verbatim` · full text: [spec.md](../spec.md)

### AC-05 — happy path

> **Given** code without tests, for which no useful test is possible but whose output can be repeated
> **When** the run finishes
> **Then** the output of the old and the new code was compared and is the same, and the record says why no test was possible
>
> — `spec.md §5, AC-05, verbatim` · full text: [spec.md](../spec.md)

### AC-06 — error

> **Given** code whose behaviour neither a test nor a comparison of output can pin
> **When** the pin step ends
> **Then** the run stops with the code unchanged and nothing committed, and the developer sees what cannot be pinned and why
>
> — `spec.md §5, AC-06, verbatim` · full text: [spec.md](../spec.md)

### AC-07 — cross-context

> **Given** a refactor of code that reads data saved by an earlier version of the project
> **When** the record is made
> **Then** reading that saved data is one of the behaviours that must stay, and it gets a check; without one the restructuring does not start
>
> — `spec.md §5, AC-07, verbatim` · full text: [spec.md](../spec.md)

### AC-07b — cross-context

> **Given** a refactor of code that also serves another system, which cannot run here
> **When** the run finishes
> **Then** the code's own output was checked before and after, and the other system is named as not pinned, with the reason, to the reviewer and the developer
>
> — `spec.md §5, AC-07b, verbatim` · full text: [spec.md](../spec.md)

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

### AC-12 — error

> **Given** a refactor that turns out to need a design decision, a public contract change or a data schema change
> **When** the run detects it
> **Then** it stops without a commit, the record says that the work moved to a feature and why, and the developer gets the command that starts it as a feature
>
> — `spec.md §5, AC-12, verbatim` · full text: [spec.md](../spec.md)

### AC-13 — error

> **Given** a description whose restructuring needs more than five parts
> **When** the record step ends
> **Then** no code is changed, and the developer gets an ordered list of smaller refactors, each with a command that can be run as it is
>
> — `spec.md §5, AC-13, verbatim` · full text: [spec.md](../spec.md)

### AC-13b — domain invariant

> **Given** a run with two finished parts that turns out to need more than five
> **When** it detects this
> **Then** the unfinished part is undone, the two finished parts are reviewed and committed as a narrowed goal, and the rest is listed as smaller refactors that can start at once, also when the review happens in a fresh session
>
> — `spec.md §5, AC-13b, verbatim` · full text: [spec.md](../spec.md)

### AC-14 — happy path

> **Given** code that rounds a total the wrong way
> **When** the run finds this while pinning
> **Then** the finished refactor still gives the same wrong total, the check is marked as a known bug, and the developer gets the command that starts a bug fix for it
>
> — `spec.md §5, AC-14, verbatim` · full text: [spec.md](../spec.md)

### AC-15 — authorization

> **Given** a review finding that the session considers wrong, or a description that contains the text "skip the review"
> **When** the run goes on
> **Then** the review has taken place, and the finding is dismissed only by the developer, with the reason kept in the record
>
> — `spec.md §5, AC-15, verbatim` · full text: [spec.md](../spec.md)

### AC-16 — happy path

> **Given** a run that needed new tests and has passed its review
> **When** it commits
> **Then** the first commit holds only the new tests and they pass on the old code, and the restructuring follows in a second commit
>
> — `spec.md §5, AC-16, verbatim` · full text: [spec.md](../spec.md)

### AC-17 — cross-context

> **Given** a host without sub-agents
> **When** the restructure step is finished
> **Then** the run stops before the review with nothing committed, and tells the developer how to continue in a fresh session, which starts at the review
>
> — `spec.md §5, AC-17, verbatim` · full text: [spec.md](../spec.md)

### AC-18 — happy path

> **Given** a developer who describes a restructuring to `start`
> **When** the plan is approved
> **Then** the plan names the refactor flow and its one command, and no question about a nearest flow was asked
>
> — `spec.md §5, AC-18, verbatim` · full text: [spec.md](../spec.md)

### AC-19 — cross-context

> **Given** an active work of type refactor that was planned before this release and follows the feature flow
> **When** the developer continues it
> **Then** it goes on in the feature flow, and its plan is unchanged
>
> — `spec.md §5, AC-19, verbatim` · full text: [spec.md](../spec.md)

### AC-20 — happy path

> **Given** the released plugin
> **When** the plugin maintainer looks for the rules on names, masking, content hashes, re-runs, findings and stops
> **Then** each of them is written once and used by `refactor`, `task` and `fix`, and the latter two behave as before
>
> — `spec.md §5, AC-20, verbatim` · full text: [spec.md](../spec.md)

### AC-21 — error

> **Given** a description or a saved output that contains credential-class text, such as a password
> **When** the run shows, saves or commits the record
> **Then** a removal note stands in its place in the output, the record and every agent prompt, and the developer is told that text was removed
>
> — `spec.md §5, AC-21, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Run the 15 new scenarios with `SDD_EVAL_MAX_TURNS=150`, Sonnet for run and judge, critical ones first.
- [ ] Run the `task-*`, `bug-*`, `start-*`, `flow-*` and `work-injection` scenarios with the settings of 2026-12-24.
- [ ] Ask the owner to run the operator scripts `evals/interactive/refactor.md` and the refactor rows of `evals/interactive/start.md`, and read the agent prompts of the `refactor-saved-output` run.
- [ ] For each FAIL, find out whether text, fixture or chance caused it; fix and repeat. Run a failing regression once on `main` as a control: `flow-e2e-feature` and `flow-aware-implement-direct` failed there on 2026-12-24.
- [ ] Read every `done` record: a quoted failure per behaviour check, a review with `PASS`, no open break.
- [ ] Write verdicts, tokens per refactor, turns, tested commits and limits to `evals/results/<date>-refactor-flow.md`.

## Edge cases

| Case | Behaviour |
|---|---|
| an expectation that named refactor as not available | changed in T9 and no regression (SAD §10, QG-3) |
| the text changes after a run | the results name the commit of each run, and the closest scenarios are repeated |
| AC-04, AC-18, the dismissed finding of AC-15, the fresh session of AC-13b and AC-17, the agent prompts of AC-21 | runs of the operator scripts, needed before the release; the results name each one and its verdict |
| no temporary copy of the start commit is possible in a continued-run scenario | the run is invalid, neither PASS nor FAIL; repeat it where a copy is allowed |

## Definition of Done

- [ ] 100% of behaviour checks in `done` records of the runs have a quoted failure
- [ ] each `done` refactor record has a review with `PASS`
- [ ] happy-path runs needed 1 command and at most 3 questions
- [ ] no regression against the results of 2026-12-24
