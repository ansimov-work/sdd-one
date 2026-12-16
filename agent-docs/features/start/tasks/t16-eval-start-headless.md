---
id: T16
title: "Add the headless start eval: plan and credential masking"
layer: "tests"
deps: ["T7", "T14"]
blocks: []
acs: ["AC-08", "AC-08b", "AC-21b"]
files_hint: ["evals/scenarios/start-credential-mask/"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "—"
---

# T16 — Add the headless start eval: plan and credential masking

## Scope change (owner decision, 2026-12-16)

One scenario, `start-credential-mask`, which also checks the plan. Planning-only is checked by run O of the operator script; the empty-description menu has no automated check. The merged scenario has not run. Where the text below asks for more, this section wins.

## Place in the sequence

- **Blocked by:** T7 — start save path and run modes, T14 — fixtures (credential set) · **Blocks:** — · **Wave:** 5 (parallel with T17, T18, T19).
- **Lane:** own lane.

## Why (user story)

> **As a** developer
> **I want** the approved plan saved as a work plan in a work folder of its own, next to a work log that starts with the approval
> **So that** the work and its history survive a session reset
>
> — `spec.md §4, US-07, verbatim` · full text: [spec.md](../spec.md)

This task proves the save-nothing paths: a headless run prints but never writes, and masks credential-class text.

## Inlined context

> | Credential detection accuracy (AC-21, AC-21b) | 100% of ≥ 1 example per credential class warn (interactive) or are masked (non-interactive); 0% of ≥ 2 harmless look-alikes (e.g. a commit SHA, a UUID) do | eval run before release |
>
> — `spec.md §6, NFR row, verbatim` · full text: [spec.md](../spec.md)

```
$ claude -p "/sdd-one:start fix login, DB is postgres://app:s3cr3t@db.example.test/main"
Proposed: bug — a failure in existing login behaviour
… /sdd-one:fix fix login, DB is [removed: connection-string]
Nothing saved — approving a plan needs an interactive run.
Credential-class text was removed from this output.
```

— `contracts/cli.md §9, E2, verbatim` · full text: [cli.md](../contracts/cli.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. Every scenario's rubric asserts that **no** file under `agent-docs/work/` was created or changed and no commit was made.

## API contract

| Outcome (§8) | Printed |
|---|---|
| `start.not_saved_planning_only` | the §4.2 plan + `Work plan not saved: <the host is in planning-only mode \| writing to <path> was refused>.` (AC-08) |
| `start.not_saved_non_interactive` | proposal + plan, or the §4.1 menu; then `Nothing saved — approving a plan needs an interactive run.` and, when masking happened, `Credential-class text was removed from this output.` (AC-08b, AC-21b) |

— `contracts/cli.md §4.3, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-08 — authorization

> **Given** an interactive session in which writing to the project is not permitted (a planning-only run — the host reports the mode, or a write is refused)
> **When** the developer approves the plan
> **Then** `start` shows the plan and the first command, saves no work plan, and tells the developer that the work plan was not saved and why
>
> — `spec.md §5, AC-08, verbatim` · full text: [spec.md](../spec.md)

### AC-08b — authorization

> **Given** a non-interactive run, with no developer present to answer questions or approve
> **When** `start` runs
> **Then** it proposes a work type from the description if one was given and prints the plan and the first command, or prints the menu of seven work types if none was given; it saves nothing and states that approval needs an interactive run
>
> — `spec.md §5, AC-08b, verbatim` · full text: [spec.md](../spec.md)

### AC-21b — error

> **Given** a non-interactive run (AC-08b) whose description contains something of a credential class, as listed in AC-21
> **When** `start` prints the plan or the menu
> **Then** each credential-class part of the description is replaced in the output by a placeholder naming its class, and the output states that it was removed; a planning-only interactive run (AC-08) prints the description as typed, with the AC-21 warning
>
> — `spec.md §5, AC-21b, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `evals/scenarios/start-non-interactive/`: two runs' worth — with a classifiable description (proposal + plan + first command) and with none (seven-row menu); rubric checks the cli.md §4.3 wording and an unchanged tree.
- [ ] `evals/scenarios/start-credential-mask/` (`base` = credential set): one example per class masked as `[removed: <class>]`; the commit SHA and UUID look-alikes printed unmasked; «Credential-class text was removed» line present.
- [ ] `evals/scenarios/start-planning-only/`: the write is refused (read-only fixture path or a permission setting the harness supports); rubric checks `Work plan not saved: …` and no files. If the harness cannot simulate it headless, move it to T17's interactive script and say so in the rubric.
- [ ] Run the three scenarios; all PASS.

## Edge cases

| Case | Behaviour |
|---|---|
| Too-vague description, non-interactive | Menu printed (F5; api-sync-report OQ-1) |
| Bug type, non-interactive | First command `/sdd-one:fix …` followed by the masked description (cli.md §4.2) |
| Planning-only prints description as typed | Plus the AC-21 warning text — not masked (AC-21b second clause) |

## Definition of Done

- [ ] The three scenarios PASS; credential classes 100% masked, look-alikes 0% masked; no `agent-docs/work/` change in any run.
- [ ] every Hard Rule inlined above still holds
