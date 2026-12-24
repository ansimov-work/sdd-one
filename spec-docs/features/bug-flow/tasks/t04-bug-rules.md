---
id: T4
title: "Write bug-rules.md with everything that differs from the shared run rules"
layer: "domain"
deps: ["T3"]
blocks: ["T5"]
acs: ["AC-09", "AC-10", "AC-12", "AC-13", "AC-14"]
files_hint: ["skills/fix/references/bug-rules.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T4 — Write bug-rules.md with everything that differs from the shared run rules

## Place in the sequence

- **Blocked by:** T3 — Create the bug record template and check the shared record sections · **Blocks:** T5 — Add the rules for bug works that started before the new flow.
- **Wave:** 4, because it names the sections and hash lines of T3.
- **Lane:** `skills/fix/references/bug-rules.md` with T5, serialized after this task.

## Why (user story)

> As a developer, I want:
>
> - **US-04:** a stopped run to continue where it stopped, so that no diagnosis is repeated and nothing changed goes unreviewed;
> - **US-06:** to fix a bug in the middle of other work, so that the other work's records and release stay untouched.
>
> — `spec.md §4, US-04, US-06, verbatim` · full text: [spec.md](../spec.md)

This task holds the rare cases, so that the page of `fix` stays short.

## Inlined context

> | Point | `fix` |
> |---|---|
> | Which record a run uses | the seven lines of spec R2 |
> | Any other changed listed file unticks | fix and everything after it |
> | A red test that fails for another reason than the diagnosed one | unticks diagnose and every step after it (R1) |
> | A failed verification | unticks diagnose and every step after it; the review rounds stay |
> | Other end states | `not-a-bug` (R4) |
>
> — `sad.md §5, «What the shared rules leave to each skill», fix column, abridged` · full text: [sad.md](../sad.md)

> The fix changes only text, configuration values or metadata → a named check replaces the test, as in `task`.
>
> — `spec.md §4.1 R5, verbatim` · full text: [spec.md](../spec.md)

> If they agree, the reproduction becomes the named check: it must fail before the fix and pass after it, and the record says why no test is possible. If they refuse, or nobody can be asked, the run stops.
>
> — `spec.md §4.1 R5, verbatim` · full text: [spec.md](../spec.md)

> 1. Does the change remove the diagnosed cause, or only hide the symptom? 2. Would the test fail if the bug came back? 3. Is anything near the change broken now?
>
> — `spec.md §4.1 R6, verbatim` · full text: [spec.md](../spec.md)

> The run stops, whatever the step, when the expected behaviour was never promised (R4), or the fix needs a redesign: a schema or public contract change that no accepted document already describes, or a change of responsibilities between modules.
>
> — `spec.md §4.1 R7, verbatim` · full text: [spec.md](../spec.md)

> When another work is active and the current branch is not the default one, a standalone run commits to the current branch, leaves out the changelog entry and the pull request command, and names that work's next step as *Run next*.
>
> — `spec.md §4.1 R8, verbatim` · full text: [spec.md](../spec.md)

> made only in files without uncommitted changes, otherwise in a temporary git worktree; `git status` must show the same as before diagnose
>
> — `sad.md §8, Temporary changes in diagnose, verbatim` · full text: [sad.md](../sad.md)

> **Hard rule:** a session that wrote any part of the change never reviews it
>
> — `spec.md §4.1 R6, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

What the argument means (first matching row) and what continuing means:

> | # | Situation | Result |
> |---|---|---|
> | 1 | the active work follows the `bug` flow, and the argument is empty, the work's short name or a feature slug | **bound** run, record `bug.md` in the work folder. A slug is the first candidate in triage |
> | 2 | the name of a standalone bug record | by its state, see §1.3 |
> | 3 | the short name of a bug work that is not active | says that it is finished, or that it continues once `work_in_progress` names it. Stops |
> | 4 | empty | one open standalone record → continue it; several → `Q-RECORD`; none → `Q-REPORT` |
> | 5 | a feature slug | `Q-REPORT`, then a new standalone record with the feature as first candidate |
> | 6 | another single word, or words joined only by hyphens | says that it names nothing, lists the open standalone records. Stops |
> | 7 | anything else | a bug report → a new standalone record |
>
> — `contracts/cli.md §1.2, verbatim` · full text: [cli.md](../contracts/cli.md)

> | `state` | Result |
> |---|---|
> | `done`, `not-a-bug` | says so and stops. Exception: the record belongs to the active bug work, and that work is not finished → only the missing log record is added (§6) |
> | `moved-to-feature` | prints the exit handoff again and stops |
>
> — `contracts/cli.md §1.3, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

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

## Checklist

- [x] Named check: the file does not exist, so the heading check does not cover it yet. After this task the validator reports it as checked.
- [x] Write «Which bug record»: the seven rows, the four states, and the notes under the table in `contracts/cli.md` §1.2 — `skills/fix/references/bug-rules.md`.
- [x] Write the hash lines and the table of `contracts/cli.md` §3.2 as the skill's part of the shared re-run rule. Keep the review rounds in every row.
- [x] Write the rules for diagnose (temporary changes, causes ruled out) and for bugs no test can pin.
- [x] Write the additions to the reviewer prompt: the linked feature's criteria if there is one, and the three questions.
- [x] Write the exit list, the `not-a-bug` ending and shipping in the middle of other work.
- [x] Read the file against the shared rules and remove everything already written there.

## Edge cases

| Case | Behaviour |
|---|---|
| a bug report is given while a bug work is active | a new standalone run; the active work is not touched |
| row 1 matches, but the work files fail the validity check | the entry note is printed, that work's record stays as it is, and the run asks for the report |
| a slug is followed by a report | the whole text is the report |
| non-interactive run at the question about the named check | the run stops with the question as its reason |
| the wrong diagnosis is found at red or verify | diagnose and everything after it are unticked, reproduce stays ticked, the review rounds and their count stay |

## Definition of Done

- [x] `python3 scripts/validate_plugin.py` passes and no heading repeats one of the shared file
- [x] walk-through: for each criterion below, the section that produces the outcome is named
- [x] `grep -n 'content hash\|masking' skills/fix/references/bug-rules.md` shows links to the shared rules, not copies
- [x] every hard rule quoted above still holds

## Evidence

- **Named check:** before, `bug-rules.md` did not exist and the heading check skipped it. Now the validator passes (510 checks), and a planted `## Masking` in the file makes it fail with the file and the heading.
- **Links:** every link and anchor of the file resolves. The `grep` for copied rules finds nothing.
- **Walk-through:**

| Criterion | Produced by |
|---|---|
| AC-09 | «Which bug record» rows 1, 2 and 4, state `open` → shared Re-run, row «none»; «Hash lines»: nothing after diagnose changes `reproduction` or `diagnosis` |
| AC-10 | shared Re-run, row «anything else», with fix as the build step («What fix supplies») |
| AC-12 | «In the middle of other work» |
| AC-13 | shared Hosts without sub-agents, with the command and steps of «What fix supplies» |
| AC-14 | «Bugs no test can pin», second row |

- **Settled here:** several changed hash lines → the earliest step wins. A wrong cause is handled as a changed `diagnosis` line, so red is repeated even when an earlier fix had passed. A review finding that disproves the cause goes the same way.
- **Also changed:** the comment on Named check in `skills/fix/templates/bug.md`. `After` is the expected value, because an observed value written after red would change the `check` hash and untick red.
