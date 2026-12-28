---
id: T5
title: "Write the rules for parts, continued runs, late split and commits"
layer: "domain"
deps: ["T4"]
blocks: ["T8", "T11"]
acs: ["AC-03", "AC-04", "AC-09", "AC-10", "AC-11", "AC-13", "AC-13b", "AC-16"]
files_hint: ["skills/refactor/references/refactor-rules.md", "spec-docs/features/refactor-flow/spec.md", "spec-docs/features/refactor-flow/contracts/cli.md", "spec-docs/features/refactor-flow/sad.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "todo"
step: ""
---

# T5 — Write the rules for parts, continued runs, late split and commits

## Place in the sequence

- **Blocked by:** T4 — Write the rules for the record choice, the coverage check and pin · **Blocks:** T8 — Write the refactor skill and make its flow available, T11 — Write the eval helper and the scenarios for full runs and early stops.
- **Wave:** 5.
- **Lane:** `refactor-rules.md`, `spec.md` and `cli.md` with T4, which runs before.

## Why (user story)

> As a developer, I want:
>
> - **US-02:** every behaviour check shown to notice a change, so that "still green" really means "still the same";
> - **US-04:** a stopped run to continue where it stopped, so that no proof is lost and nothing changed goes unreviewed;
> - **US-05:** the run to stop when the change needs a design decision or is too large, so that I am not left with half a restructuring;
>
> — `spec.md §4, US-02, US-04, US-05, verbatim` · full text: [spec.md](../spec.md)

This task writes the half of the rules that keeps the proofs valid until the commit.

## Inlined context

> A listed file of kind `check` is always compared with its content at pin, or at
> the proof of a late check, never with the last ticked part. Any difference that is not a listed reference edit
> unticks pin.
>
> Every other changed file is compared with the last ticked step; it unticks restructure
> with all its parts, and each goal check is observed again. An open break is restored before anything is compared.
>
> — `sad.md §5, «How a run tells the files apart», abridged` · full text: [sad.md](../sad.md)

> When a part is ticked, the content of every listed file is stored as well. A late
> split puts the listed files back to what the last ticked part left and removes files that only the unfinished
> part created. When no part is ticked, the files go back to the start commit, and new checks to their content at pin.
>
> — `sad.md §5, «Undoing an unfinished part», verbatim` · full text: [sad.md](../sad.md)

> | Concept | Convention | Where defined |
> |---|---|---|
> | Commit through a temporary index | used in two cases only: the first commit, when a new check was edited later, and a rename that changes only letter case. It leaves the working files and other staged changes alone, and commit hooks run | `refactor-rules.md` |
> | Rename of letter case only | made with `git mv`. On a file system that ignores case, `git status` does not see a plain `mv`, and `git commit -- <paths>` fails. Its goal check reads the exact name from git, not from the file system | `refactor-rules.md` |
> | End as `split` or `moved-to-feature` on a bound run | the plan, the log and the pointer stay, the work stays active with a stop reason; the smaller refactors run standalone | `refactor-rules.md`, `run-rules.md` §Exit |
>
> — `sad.md §8, abridged` · full text: [sad.md](../sad.md)

> **Owner decision, 2026-12-28:** an undo restores the executable bit of a file it creates again. A file that still exists keeps its mode.
>
> — `tasks/_epic.md §Decisions made here, verbatim` · full text: [_epic.md](./_epic.md)

> **Owner decisions, 2026-12-28, from the review of the test plan:**
>
> - a part that is ticked again while a later part is unfinished keeps the files saved at its first tick, so an undo has a clean target. The run names the files changed since then before it undoes them.
> - a changed check that fails on the start commit stops the run, which names the check. The run never overwrites the edit.
> - a late split measures the coverage after when the goal is narrowed.
>
> — `tasks/_epic.md §Decisions made here, verbatim` · full text: [_epic.md](./_epic.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

The full table of what a change unticks is [cli.md](../contracts/cli.md) §3.2, the commits are §7. The rows that differ from `task`:

> | Trigger | Unticked | Then |
> |---|---|---|
> | the run stopped inside pin | nothing | a check whose content has the id saved with its proof keeps the proof; the others are proved |
> | a saved output made again from the start commit has another id | `pin` and everything after it | pin again on the old code |
> | a check differs from its content at pin, and not only in listed reference edits | `pin` and everything after it | the same |
> | any other listed file changed | every part and everything after them | pin stays; each goal check is observed again |
> | pin adds to the behaviour checks, such as a known-bug mark, or the run narrows the goal, adds a late check, or makes a listed reference edit in the command of a check | nothing | stores new hashes; a late or edited check is proved on its own |
>
> — `contracts/cli.md §3.2, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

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

### AC-16 — happy path

> **Given** a run that needed new tests and has passed its review
> **When** it commits
> **Then** the first commit holds only the new tests and they pass on the old code, and the restructuring follows in a second commit
>
> — `spec.md §5, AC-16, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Add parts and reference edits: listed before they are made, proved again on the new code, same number of cases — `skills/refactor/references/refactor-rules.md`.
- [ ] Add continued runs: open break first, then the lookup of stored content, then the comparison, with the rows of `cli.md` §3.2; repeated pin in a copy of `base` — same file.
- [ ] Add split in the record step, late split with undo and narrowed goal, and the end states — same file.
- [ ] Add the commits: first versions through a temporary index, case-only renames, the trailer `SDD-Refactor`, an interrupted ship, `auto_commit: off` — same file. The commands tried on 2026-12-28 are in `.agent-docs/refactor-flow/decisions.md`, «Git tests».
- [ ] Add the three questions of spec R6 for the reviewer — same file.
- [ ] Add the owner decision on the executable bit to `spec.md` R5 and `cli.md` §4, so that the sources agree.
- [ ] Add the three decisions from the review of the test plan to the rules, and to `spec.md` R5 and R7, `cli.md` §3.1, §3.2 and §4, and `sad.md` §5, F3 and F5.
- [ ] Try undo and both temporary-index commits in a throwaway repository, and walk through the eight criteria below.

## Edge cases

| Case | Behaviour |
|---|---|
| a check was altered during a part, before the part is ticked | the comparison with pin finds it; it does not become the new baseline |
| a stored file of a part resolves to no object, or to more than one | the run stops and names the file (`refactor.content_lost`) |
| the unfinished part changed a file that a finished part also changed | the file goes back to what the finished part left |
| a continued run finds a half-done part | the finished parts are ticked again without storing their files anew; a late split goes back to the first stored content |
| a check was changed during the stop and fails on the start commit | the run stops and names it (`refactor.stopped`); the edit stays |
| ship was interrupted after the first commit | the commit is recognised by its trailer and files, and is not made again |

## Definition of Done

- [ ] the walk-through names a paragraph for each criterion below
- [ ] in a throwaway repository the first commit holds the stored first version while the working file and other staged changes stay
- [ ] an undone file has its old content and mode, also when the run was continued with a half-done part
- [ ] `python3 scripts/validate_plugin.py` passes and no heading repeats one of the shared file
