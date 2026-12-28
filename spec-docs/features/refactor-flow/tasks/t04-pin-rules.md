---
id: T4
title: "Write the rules for the record choice, the coverage check and pin"
layer: "domain"
deps: ["T3"]
blocks: ["T5"]
acs: ["AC-02", "AC-02b", "AC-05", "AC-06", "AC-07", "AC-07b", "AC-08", "AC-14"]
files_hint: ["skills/refactor/references/refactor-rules.md", "spec-docs/features/refactor-flow/spec.md", "spec-docs/features/refactor-flow/contracts/cli.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T4 — Write the rules for the record choice, the coverage check and pin

## Place in the sequence

- **Blocked by:** T3 — Create the refactor record template and state what refactor supplies · **Blocks:** T5 — Write the rules for parts, continued runs, late split and commits.
- **Wave:** 4.
- **Lane:** `refactor-rules.md`, `spec.md` and `cli.md` with T5, which runs next.

## Why (user story)

> As a developer, I want:
>
> - **US-02:** every behaviour check shown to notice a change, so that "still green" really means "still the same";
> - **US-03:** code without tests refactored under the same bar, so that old code is not left out or changed blindly;
> - **US-06:** a bug found on the way kept and reported, so that the refactor stays pure and the bug is not forgotten;
>
> — `spec.md §4, US-02, US-03, US-06, verbatim` · full text: [spec.md](../spec.md)

This task writes the half of the rules that proves today's behaviour before anything is restructured.

## Inlined context

> | Concept | Convention | Where defined |
> |---|---|---|
> | Saved content | stored with `git hash-object -w --no-filters`, read with `git cat-file blob <id>`; the full id is in the record and is checked before use. Exception: the listed files as a part left them are named by the 12-character hashes of its tick; git must resolve each to exactly one object before use | `skills/refactor/references/refactor-rules.md`, ADR-0001 |
> | Comparison of output | one command prints the result, its error output and its exit code, without the named varying parts; the same command on the new code, apart from listed reference edits, must give the same id | `refactor-rules.md` |
> | Coverage check | in the record step, on the code to be restructured only: the project's own coverage tool, or reading the branches when there is none; nothing is installed. Files the tool writes stay outside the repository or are removed. Every gap becomes a behaviour check; the percentage is evidence, not a gate | `refactor-rules.md`, spec R3 |
> | Deliberate break | in a temporary git worktree of the start commit; for a check edited later, with the listed files of the present state copied into it. In place only when the project cannot run there: first the content is stored and the open break is in the record, then the file is changed | `refactor-rules.md` |
>
> — `sad.md §8, abridged` · full text: [sad.md](../sad.md)

> - **Proof.** For each behaviour check, existing tests included, the code is changed for a moment so that this behaviour is wrong. The check must fail because of the wrong result; a missing name or a compile error proves nothing. The failing line is quoted. A check that does not fail is strengthened, or does not count.
>
> - **Pin on the old code.** The first pin is ticked only when the production code equals the start commit.
>
> — `spec.md §4.1 R3, abridged` · full text: [spec.md](../spec.md)

> **Owner decision, 2026-12-28:** a helper file that checks share is listed with kind `check`. A proof also holds the ids of the helper files its check uses, and a change to one of them means those checks are proved again.
>
> — `tasks/_epic.md §Decisions made here, verbatim` · full text: [_epic.md](./_epic.md)

> **Owner decision, 2026-12-28:** every behaviour check runs twice on the old code before its proof. One whose result varies does not count until the varying part is removed or left out by name.
>
> — `tasks/_epic.md §Decisions made here, verbatim` · full text: [_epic.md](./_epic.md)

**Order for a break in place:** store the content, write `` - open break: `<path>` <id> `` to disk, change the file, run the check, put the content back, compare its id, remove the line (SAD §6 F2).

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Which record a run uses and what its state means are the tables of [cli.md](../contracts/cli.md) §1.2 and §1.3. The stops written here are `refactor.cannot_start`, `refactor.cannot_pin` and `refactor.nothing_to_do`:

> | Code | When | Record | Commits | *Run next* |
> |---|---|---|---|---|
> | `refactor.cannot_start` | no git repository, no commit, or a file to be listed has uncommitted changes, before the record is saved | none | none | `/sdd-one:refactor <description>`, once the developer has cleared it |
> | `refactor.cannot_pin` | neither a test nor a comparison of output can check a behaviour of the restructured code | `open`; what cannot be pinned and why | none; production code unchanged | `/sdd-one:refactor <short-name>` |
> | `refactor.nothing_to_do` | a goal check already holds before the change and cannot be corrected | `open` with the reason | none; production code unchanged | the same |
>
> — `contracts/cli.md §4, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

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

### AC-14 — happy path

> **Given** code that rounds a total the wrong way
> **When** the run finds this while pinning
> **Then** the finished refactor still gives the same wrong total, the check is marked as a known bug, and the developer gets the command that starts a bug fix for it
>
> — `spec.md §5, AC-14, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Add «Which refactor record» from `cli.md` §1.2 and §1.3 — `skills/refactor/references/refactor-rules.md`.
- [x] Add the coverage check: which tool, what a gap is, where files of the tool go, what is evidence — same file.
- [x] Add pin: level and entry point of a new test, saved output with its exact commands, the proof, the deliberate break, known bugs, when to stop — same file.
- [x] Add the two owner decisions there, and to `spec.md` R3 and `cli.md` §3.2 and §3.3, so that the sources agree.
- [x] Try every git command of the text in a throwaway repository and note the output.
- [x] Walk through the eight criteria below: name the paragraph that gives each outcome.

## Edge cases

| Case | Behaviour |
|---|---|
| the project has no coverage tool | the run reads the branches; it installs nothing |
| the check fails on the broken code because a name is missing | it proves nothing; another break is made |
| a command would send data out or reach outside the repository | it is named and not run; what only it could show cannot be pinned |
| the run stops between storing the content and breaking the file | the open break names content equal to the file; restoring it changes nothing |
| submodules, Git LFS, very large output | no rule; named as limits in the epic |

## Definition of Done

- [x] the walk-through names a paragraph for each criterion below
- [x] storing, breaking and restoring a file gives the same object id before and after, shown in a throwaway repository
- [x] `spec.md` and `cli.md` state the two owner decisions
- [x] `python3 scripts/validate_plugin.py` passes
