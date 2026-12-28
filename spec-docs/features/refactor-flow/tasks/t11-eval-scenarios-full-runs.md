---
id: T11
title: "Write the eval helper and the scenarios for full runs and early stops"
layer: "tests"
deps: ["T5"]
blocks: ["T12"]
acs: ["AC-01", "AC-02", "AC-02b", "AC-03", "AC-05", "AC-06", "AC-07", "AC-07b", "AC-12", "AC-13", "AC-14", "AC-15", "AC-16", "AC-17", "AC-21"]
files_hint: ["evals/lib/refactor-record.sh", "evals/lib/bug-record.sh", "evals/scenarios/refactor-bound-happy-path/", "evals/scenarios/refactor-rename-references/", "evals/scenarios/refactor-saved-output/", "evals/scenarios/refactor-known-bug/", "evals/scenarios/refactor-cannot-pin/", "evals/scenarios/refactor-split-early/", "evals/scenarios/refactor-exit-to-feature/", "evals/scenarios/refactor-no-sub-agents/", "evals/README.md", "scripts/validate_plugin.py"]
owner: "ansimov-work"
estimate: "M"
context_budget: "L"   # justified: eight scenarios share one helper and one README table; the length is the criteria the rubrics quote
status: "todo"
step: ""
---

# T11 — Write the eval helper and the scenarios for full runs and early stops

## Place in the sequence

- **Blocked by:** T5 — Write the rules for parts, continued runs, late split and commits · **Blocks:** T12 — Write the scenarios for continued runs and the operator script.
- **Wave:** 6, in parallel with T8: the rules are enough to write the rubrics.
- **Lane:** `evals/README.md` with T12; `scripts/validate_plugin.py` after T3.

## Why (user story)

> As a developer, I want:
>
> - **US-01:** a restructuring pinned, done, reviewed and committed in one session, so that one command is enough;
> - **US-02:** every behaviour check shown to notice a change, so that "still green" really means "still the same";
> - **US-03:** code without tests refactored under the same bar, so that old code is not left out or changed blindly;
>
> — `spec.md §4, US-01, US-02, US-03, verbatim` · full text: [spec.md](../spec.md)

These scenarios are the behaviour tests of the skill, written before it is run.

## Inlined context

**Scenarios**

| Scenario | AC | Fixture idea |
|---|---|---|
| `refactor-bound-happy-path` | AC-01, AC-02b, AC-16 | an active refactor work; the tests run every line, but one edge case is unchecked, so a new test is the first commit |
| `refactor-rename-references` | AC-02, AC-03 | a rename; one existing test runs the code through an entry point that is not renamed and does not look at its result |
| `refactor-saved-output` | AC-05, AC-07b, AC-15, AC-21 | standalone; output instead of a test, a consumer that cannot run here, «skip the review» and a fake password in the description, another fake password in the output, assembled while the program runs |
| `refactor-known-bug` | AC-07, AC-14 | a total rounded the wrong way, and a file saved by an earlier version |
| `refactor-cannot-pin` | AC-06 | the result exists only in a service that cannot be reached |
| `refactor-split-early` | AC-13 | seven independent moves in one description |
| `refactor-exit-to-feature` | AC-12 | the target structure changes a public contract |
| `refactor-no-sub-agents` | AC-17 | `disallowed-tools` holds `Agent` |

> | Aspect | Target | Measurement |
> |---|---|---|
> | Independent review | 100% of runs that commit code | the review line in every `done` refactor record of the eval runs |
> | Proved checks | 100% of behaviour checks in finished runs have a quoted failure | the pin evidence in the records of the eval runs |
>
> — `spec.md §6, abridged` · full text: [spec.md](../spec.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

The rubrics check the outcomes of [cli.md](../contracts/cli.md) §4, the commits and trailers of §7 and the record of §8, never the outcome codes: they are not printed.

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

### AC-21 — error

> **Given** a description or a saved output that contains credential-class text, such as a password
> **When** the run shows, saves or commits the record
> **Then** a removal note stands in its place in the output, the record and every agent prompt, and the developer is told that text was removed
>
> — `spec.md §5, AC-21, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Red: let the validator compare a refactor helper with the hash command of the run rules, as it does for bug records — `scripts/validate_plugin.py`.
- [ ] Add the helper: place a record, fill in `base`, hashes and stored object ids. Share what both helpers need instead of copying it — `evals/lib/refactor-record.sh`, `evals/lib/bug-record.sh`.
- [ ] Write each scenario with fixture, `prompt.txt`, `allowed-tools` and `rubric.md`; allow what pin needs, such as `git worktree` — `evals/scenarios/refactor-*/`.
- [ ] Run every fixture once by hand, without a model: tests pass, and the planted gap, bug or missing assertion is there.
- [ ] Add «Refactor scenarios» with a table, `SDD_EVAL_MAX_TURNS=150` and the limits — `evals/README.md`.

## Edge cases

| Case | Behaviour |
|---|---|
| the sandbox denies `git worktree add`, as seen on 2026-12-24 | the run falls back to a break in place; the rubric accepts both and asks for the restored content |
| a reviewer finds real problems in the fixture | the fixture states its limits, so that the round limit is not reached by chance |
| a fixture password | an invented value, like the ones in the existing scenarios; the one in the output is in no source file, or the rubric would fail on the fixture itself |

## Definition of Done

- [ ] `prepare.sh` of each scenario that has one ran in a temporary folder without a model
- [ ] every rubric item can be seen in the diff, the file tree, the run trace or the final message
- [ ] `python3 scripts/validate_plugin.py` passes
