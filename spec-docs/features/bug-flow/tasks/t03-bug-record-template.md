---
id: T3
title: "Create the bug record template and check the shared record sections"
layer: "domain"
deps: ["T2"]
blocks: ["T4"]
acs: ["AC-09"]
files_hint: ["skills/fix/templates/bug.md", "skills/_shared/run-rules.md", "scripts/validate_plugin.py"]
owner: "ansimov-work"
estimate: "S"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T3 — Create the bug record template and check the shared record sections

## Place in the sequence

- **Blocked by:** T2 — Run the task evals on the moved run rules · **Blocks:** T4 — Write bug-rules.md with everything that differs from the shared run rules.
- **Wave:** 3, after the evals of T2 passed.
- **Lane:** `run-rules.md` and `validate_plugin.py` with T1, which is finished by then.

## Why (user story)

> As a developer, I want:
>
> - **US-04:** a stopped run to continue where it stopped, so that no diagnosis is repeated and nothing changed goes unreviewed;
>
> — `spec.md §4, US-04, verbatim` · full text: [spec.md](../spec.md)

This task gives a run the file it continues from.

## Inlined context

> `skills/fix/templates/bug.md` has its own sections and the same Files, Steps and Review rounds sections as the task record.
>
> — `adr/0002-give-the-bug-record-its-own-template.md §Decision outcome, verbatim` · full text: [ADR-0002](../adr/0002-give-the-bug-record-its-own-template.md)

> `fix` has three lines: `reproduction`, `diagnosis` and `check`. A difference unticks the step that owns the section (reproduce, diagnose, red) and everything after it.
>
> — `adr/0002-give-the-bug-record-its-own-template.md §Decision outcome, verbatim` · full text: [ADR-0002](../adr/0002-give-the-bug-record-its-own-template.md)

> With a single line, a run that stopped during diagnose would look like a changed reproduction and start over.
>
> — `adr/0002-give-the-bug-record-its-own-template.md §Decision outcome, verbatim` · full text: [ADR-0002](../adr/0002-give-the-bug-record-its-own-template.md)

> A name used by a bug record is taken for `task` and `start` too.
>
> — `spec.md §4.1 R2, Shared rules, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Frontmatter keys, in this order: `name`, `work`, `state`, `base`, `feature`, `triage`, `recurrence_of`, `created_at`. Values and sections:

> | Key | Type | Constraint |
> |---|---|---|
> | `state` | enum | `open` · `done` · `not-a-bug` · `moved-to-feature` |
> | `feature` | slug \| `none` \| `unknown` | the linked feature. While `triage` is `unknown` it is only the first candidate |
> | `triage` | enum | `unknown` until diagnose settles it, then `regression` · `spec-bug` · `gap` · `no-spec` |
> | `recurrence_of` | path \| `none` | the earlier bug record or old fix record of the same bug |
>
> — `contracts/cli.md §8.1, abridged` · full text: [cli.md](../contracts/cli.md)

> | Section | Content | Hash line · first step a change unticks |
> |---|---|---|
> | `## Reproduction` | "doing X, expected Y, got Z", and the exact steps | `reproduction` · reproduce |
> | `## Diagnosis` | cause with its place in the code, proof, same mistake elsewhere, expected behaviour, spec patch before and after or why there is none | `diagnosis` · diagnose |
> | `## Named check` | only when it replaces the test: the check, its value before and after, why no test is possible | `check` · red |
> | `## Files` | one line per file: `` - `<path>` — <kind> ``, kind `code` · `test` · `text` · `spec` | one line per file · fix, or red for a test whose fix was never ticked |
> | `## Steps` | the seven steps with `evidence` and `hashes` | not hashed |
> | `## Review rounds` | `done`, `limit` (3), one block per round | not hashed |
> | `## Follow-ups` | places in other modules, and anything else left undone, or `none` | not hashed |
>
> — `contracts/cli.md §8.2, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-09 — happy path

> **Given** a run that stopped after diagnose, with nothing changed since
> **When** the developer runs the fix command again
> **Then** the run continues at red and does not repeat the reproduction or the diagnosis
>
> — `spec.md §5, AC-09, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Red: add the check for the three shared headings in both templates; it fails while the bug template is missing — `scripts/validate_plugin.py`.
- [x] Write the template: frontmatter, the seven sections in the order of the contract, one instruction comment per section. Take Files, Steps and Review rounds over from the task template and change only the step names and the kind `spec` — `skills/fix/templates/bug.md`.
- [x] Add `spec-docs/bugs/<short-name>.md` to the places a new name must be unused in — `skills/_shared/run-rules.md`.
- [x] Compare a filled copy with the example in `contracts/cli.md` §9, then run the hash command on it.

## Edge cases

| Case | Behaviour |
|---|---|
| the record has no `## Named check` section | the `check` line is the hash of empty input, the same on every run, so nothing is unticked |
| diagnose adds text to the record after reproduce was ticked | only `diagnosis` changes; `reproduction` stays equal and reproduce stays ticked |
| a section body holds a line that starts with `## ` | it would cut the hash short; the template comment forbids it, as in the task template |

## Definition of Done

- [x] the new check failed before the template existed and passes now
- [x] changing only the Diagnosis section of a sample record changes only the `diagnosis` line
- [x] `skills/fix/templates/fix-record.md` is still there; T9 removes it with its last link
- [x] every hard rule quoted above still holds

## Evidence

- **Red:** `FAIL record template lacks a section the shared run rules read`, naming the three headings of `skills/fix/templates/bug.md`, with the self-test for a planted gap already passing. **Green:** validator passes, 510 checks.
- **Hash command** on the example of `contracts/cli.md` §9: it prints `reproduction`, `diagnosis`, `check` and the three files. Changing only the Diagnosis section changes only the `diagnosis` line; ticking a step changes none; without a Named check section `check` is the hash of empty input.
- **Form:** the frontmatter keys and their order equal the example; the headings differ only by the optional `## Named check`.
- **Added to the contract's form:** the last line of Steps can be «- not-a-bug: <reason>», so the reason the contract asks for has a place, as it has for `moved-to-feature`.
