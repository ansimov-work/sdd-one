---
id: T11
title: "Describe the bug flow in the README"
layer: "docs"
deps: ["T9"]
blocks: ["T12"]
acs: ["AC-11", "AC-13"]
files_hint: ["README.md"]
owner: "ansimov-work"
estimate: "S"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T11 — Describe the bug flow in the README

## Place in the sequence

- **Blocked by:** T9 — Rewrite skills/fix/SKILL.md as the seven-step bug flow · **Blocks:** T12 — Run the bug evals and the regression evals.
- **Wave:** 7, after the final wording of the command.
- **Lane:** own lane.

## Why (user story)

> As a developer, I want:
>
> - **US-01:** a reported bug reproduced, diagnosed, fixed, reviewed and committed in one session, so that one command is enough;
> - **US-05:** the run to stop when the report is really a request for new behaviour or needs a redesign, so that it gets a proper spec;
>
> — `spec.md §4, US-01, US-05, verbatim` · full text: [spec.md](../spec.md)

This task tells the developer what one command now does and what to do when it stops.

## Inlined context

> One command takes a bug from report to a reviewed commit, with or without a linked feature.
>
> — `spec.md §2, verbatim` · full text: [spec.md](../spec.md)

> **Pushing, opening the pull request, merging or updating the roadmap.** These stay with the developer.
>
> — `spec.md §3, verbatim` · full text: [spec.md](../spec.md)

> Bound run: `bug.md` in the work folder. Standalone run: `spec-docs/bugs/<short-name>.md`.
>
> — `spec.md §4.1 R2, Place, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

> | Host | Form |
> |---|---|
> | Claude Code | `/sdd-one:fix [argument]` |
> | Codex CLI | `$sdd-one-fix [argument]` |
> | Cursor | type `/`, pick `sdd-one-fix`, then the argument |
> | OpenCode | `/sdd-one-fix [argument]` |
> | GitHub Copilot (CLI · app) | `/sdd-one:fix [argument]` (file install without the CLI: `/sdd-one-fix [argument]`) |
>
> — `contracts/cli.md §1.1, verbatim` · full text: [cli.md](../contracts/cli.md)

> | Code | When | Record | Commits | *Run next* |
> |---|---|---|---|---|
> | `fix.moved_to_feature` | nothing promises the behaviour, or the fix needs a redesign; at any step | `moved-to-feature` with the reason | none; code already written is named and left in place | `/sdd-one:start <description>`, with the advice to choose type feature |
> | `fix.not_reproduced` | the failure does not appear | `open`; what was tried, what is missing | none | `/sdd-one:fix <short-name>` |
> | `fix.cause_not_proven` | no observation proves a cause | `open`; the causes ruled out | none | the same |
>
> — `contracts/cli.md §4, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-11 — error

> **Given** a report of behaviour that nothing promises: no criterion, story, goal, documentation or earlier version, and no crash, data loss or wrong result; or a bug whose fix needs a redesign
> **When** the run detects it
> **Then** it stops without a commit, the record says that the work moved to a feature and why, and the developer gets the command that starts it as a feature
>
> — `spec.md §5, AC-11, verbatim` · full text: [spec.md](../spec.md)

### AC-13 — cross-context

> **Given** a host without sub-agents
> **When** the fix step is finished
> **Then** the run stops before the review with nothing committed, and tells the developer how to continue in a fresh session, which starts at the review
>
> — `spec.md §5, AC-13, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Named check: `grep -c '^## Bugs' README.md` prints 0 before and at least 1 after.
- [x] Add the section «Bugs: `fix`» next to «Small changes: `task`», in the same form: two ways to run it, host forms, the seven steps, continuing, a short example — `README.md`.
- [x] Change the alt text of the flow picture, the entry of `fix` in the list of utilities and the sentence on command detection where they no longer fit.
- [x] Add the stops of `fix` to the troubleshooting tables: cannot reproduce, cause not proven, no test possible, moved to a feature.
- [x] Search the README for «optional review» and «wide» and correct what is left.

## Edge cases

| Case | Behaviour |
|---|---|
| a developer has a bug work from an earlier version | one sentence: run `/sdd-one:fix` again, it finishes the work |
| a developer looks for the old records in `_fixes/` | the README says that they stay and are still searched |
| a host without sub-agents | the section says that the run stops before review and prints the command for a fresh session |

## Definition of Done

- [x] the named check passes, and `grep -n -i 'optional review' README.md` finds nothing about bugs
- [x] `python3 scripts/validate_plugin.py` passes, links and work-type table included
- [x] the README says nothing the skill does not do (compared with `skills/fix/SKILL.md`)
- [x] every hard rule quoted above still holds

## Evidence

- **Red:** `grep -c '^## Bugs' README.md` printed 0. Now it prints 1. `grep -n -i 'optional review' README.md` finds nothing.
- **Validator:** `python3 scripts/validate_plugin.py` passes (513 checks), links and work-type table included.
- **Compared with the skill** (by reading): every statement of the section has its rule in `skills/fix/SKILL.md`, `bug-rules.md`, `triage.md` or `run-rules.md`. AC-11 is in the last paragraph and the last row of the `fix` stop table, AC-13 in «Continue a stopped run».
- **Added beyond the checklist:** `bug.md` in the picture of the work folder, `fix` in the paragraph on the settings that `task` uses, and `run-rules` in the list of shared files.
