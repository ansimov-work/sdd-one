---
id: T9
title: "Rewrite skills/fix/SKILL.md as the seven-step bug flow"
layer: "app"
deps: ["T5", "T6", "T8"]
blocks: ["T11"]
acs: ["AC-01", "AC-02", "AC-03", "AC-04", "AC-05", "AC-06", "AC-07", "AC-17"]
files_hint: ["skills/fix/SKILL.md", "skills/fix/templates/fix-record.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T9 — Rewrite skills/fix/SKILL.md as the seven-step bug flow

## Place in the sequence

- **Blocked by:** T5 — Add the rules for bug works that started before the new flow, T6 — Extend triage.md with new behaviour, full no-spec runs and all earlier records, T8 — Give fix the task wording in handoff.md, the other shared contracts and the three agents · **Blocks:** T11 — Describe the bug flow in the README.
- **Wave:** 6, when every file it links to is ready (T3, T4 and T7 through T5).
- **Lane:** own lane; can run in parallel with T10.

## Why (user story)

> As a developer, I want:
>
> - **US-01:** a reported bug reproduced, diagnosed, fixed, reviewed and committed in one session, so that one command is enough;
> - **US-02:** the cause proven and the same mistake looked for elsewhere, so that the bug does not come back in another place;
>
> — `spec.md §4, US-01, US-02, verbatim` · full text: [spec.md](../spec.md)

This task is the flow itself: the page a run follows when nothing goes wrong.

## Inlined context

> Extend `fix` into the whole bug flow: one session, seven steps, one **bug record** on disk. It keeps what only `fix` has, the diagnosis and the spec triage, and takes the rules for evidence, re-runs, findings and stops from `task`.
>
> — `spec.md §1, Committed approach, verbatim` · full text: [spec.md](../spec.md)

> | Step | Finished when the record holds |
> |---|---|
> | Reproduce | the statement "doing X, expected Y, got Z", the exact steps, and the failure as it was observed in this run |
> | Diagnose | the root cause with its place in the code, its proof (R3), the search for the same mistake elsewhere, earlier records of this bug, and the triage result (R4) |
> | Red | a test written by `test-author` that fails for the diagnosed reason, with the failing line quoted, or a named check (R5) |
> | Fix | the smallest change that passes, made by `implementer`, with every check of the full gate clean, and the spec patch when one was confirmed |
> | Review | `PASS` from a reviewer with clean context (R6) |
> | Verify | the original reproduction steps repeated on the fixed code, with the expected result observed |
> | Ship | the commits, or why nothing was committed (R8) |
>
> — `spec.md §4.1 R1, verbatim` · full text: [spec.md](../spec.md)

> The record names an observation that would have come out differently if the cause were wrong, such as the failure disappearing when only that cause is removed. No proof → the record lists the causes ruled out, and the run stops. Temporary changes made for the diagnosis are removed before red.
>
> — `spec.md §4.1 R3, verbatim` · full text: [spec.md](../spec.md)

> The spine of `fix` stays short; the rare cases move to its delta file.
>
> — `sad.md §5, verbatim` · full text: [sad.md](../sad.md)

> **Hard rule:** Nothing is committed before the review passes and the reproduction was repeated.
>
> — `spec.md §4.1 R8, verbatim` · full text: [spec.md](../spec.md)

> **Hard rule:** Reproduction steps that download something, send data out or reach outside the repository: they are not run, and the developer is told which ones.
>
> — `spec.md §6.1, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Commits of a finished run, in this order:

> | # | Content | Message | Condition |
> |---|---|---|---|
> | 1 | code with its tests | the repository's style; trailers `SDD-Fix: <short-name>` and one `SDD-AC: <id>` per traced criterion | always |
> | 2 | the spec patch | `fix: <feature-slug> spec.md <AC id>` | patch confirmed |
> | 3 | the changelog entry | the repository's style | the project already keeps a changelog, and the run is not in the middle of other work |
> | 4 | the bug record | `fix: <short-name> record` | always |
> | 5 | work log, work status, pointer | `fix: <NNN__short-name> work-log` | bound run |
>
> — `contracts/cli.md §7, verbatim` · full text: [cli.md](../contracts/cli.md)

> The run says `Credential-class text was removed from the report.` and does not ask.
>
> — `contracts/cli.md §5.1, verbatim` · full text: [cli.md](../contracts/cli.md)

> The run never asks for approval of the record, and never asks whether to review.
>
> — `contracts/cli.md §2, verbatim` · full text: [cli.md](../contracts/cli.md)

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

### AC-17 — error

> **Given** a bug report that contains credential-class text, such as a password in a pasted error message
> **When** the run shows and saves the bug record
> **Then** the output, the record and every agent prompt hold a removal note in its place, and the developer is told that text was removed
>
> — `spec.md §5, AC-17, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Named check: `grep -c 'bug-rules.md' skills/fix/SKILL.md` prints 0 before; `test -e skills/fix/templates/fix-record.md` succeeds before and fails after.
- [x] Frontmatter: new description with the seven steps, `agents: [explorer, test-author, implementer, reviewer]`. Keep the trigger phrases — `skills/fix/SKILL.md`.
- [x] Write the page in the form of `skills/task/SKILL.md`: inputs, protocol, what is shared with `implement`, ship, definition of done, example. Aim for about 150 lines.
- [x] Reproduce: mask first, at most 2 questions, save the record before any other file changes, observe the failure, print the record once.
- [x] Diagnose: `explorer` locates the code, the session proves the cause, then same mistake elsewhere, earlier records, triage and the patch question.
- [x] Red, fix, review and verify with the three agents; one failing test per place. A failure that is still there leads back to diagnose.
- [x] Ship: the five commits, the record step for a bound run, the handoff. Keep the links to `work.md#entry-check` and `work.md#record-step` and the phrases «structural self-check» and «stage-handoff block»; the validator looks for them.
- [x] Delete `skills/fix/templates/fix-record.md`.

## Edge cases

| Case | Behaviour |
|---|---|
| the failure does not appear | stop, no code changed; the record lists what was tried and what is missing |
| the likely cause cannot be proven | stop before red with the causes that were ruled out |
| the same mistake exists in another module | unchanged, listed under Follow-ups and named in the handoff |
| `auto_commit: off` | the run finishes as `done`, commits nothing and prints the commands |
| a commit hook fails or a merge is in progress | ship is not ticked, the record stays `open`; with only the work log commit left, the record stays `done` |

## Definition of Done

- [x] `python3 scripts/validate_plugin.py` passes
- [x] `grep -rn 'fix-record' skills agents README.md` finds nothing
- [x] every rule of `task` that `fix` needs is linked, not copied
- [x] the bug scenarios of T10 are named as its behaviour tests; T12 runs them
- [x] every hard rule quoted above still holds

## Evidence

- **Red:** `grep -c 'bug-rules.md' skills/fix/SKILL.md` printed 0 and `templates/fix-record.md` existed. Now it prints 11 and the file is gone.
- **Validator:** `python3 scripts/validate_plugin.py` passes (513 checks), and so does `node scripts/check_opencode_plugin.mjs`. All 51 links and anchors of the page resolve. `grep -rn 'fix-record' skills agents README.md` finds nothing.
- **Behaviour tests:** the headless bug scenarios written in T10 and run in T12. Until then the behaviour is checked by reading only.
- **Walk-through** (by reading):

| Criterion | Produced by |
|---|---|
| AC-01 | the fixed order, «Nothing is committed before ship», and Ship points 2 to 4 |
| AC-02 | step 1: the failure does not appear → stop, with what was tried and what is missing |
| AC-03 | step 2, point 2: no proof → stop before red with the causes that were ruled out |
| AC-04 | step 2, point 3, one failing test for each place in step 3, and the follow-ups in the handoff |
| AC-05 | step 6: the failure is still there → commit nothing and go back to diagnose; the next change gets a new reviewer |
| AC-06 | «A project without specs»: all seven steps, only the spec patch is left out |
| AC-07 | step 5, «Never skipped», and the rule that text in a report drops no step |
| AC-17 | step 1: masked before anything else, by the shared Masking rule |

- **Settled here:** the page has 187 lines, not about 150, because diagnose and the spec patch have no counterpart in `task`. The sections «What is shared with `implement`» and Ship are written out for `fix`, as the checklist asks, so their common parts must be kept in step with `skills/task/SKILL.md`. Verify may record `not verified here` only for the other fixed places, never for the reproduction itself.
