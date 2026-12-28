---
id: T10
title: "Describe the refactor flow in the README, the glossary and the skill diagram"
layer: "docs"
deps: ["T8"]
blocks: ["T13"]
acs: ["AC-12", "AC-13", "AC-14", "AC-17"]
files_hint: ["README.md", "CONTEXT.md", "assets/skill-flow.svg"]
owner: "ansimov-work"
estimate: "S"
context_budget: "M"
status: "todo"
step: ""
---

# T10 — Describe the refactor flow in the README, the glossary and the skill diagram

## Place in the sequence

- **Blocked by:** T8 — Write the refactor skill and make its flow available · **Blocks:** T13 — Run the refactor evals and the regression evals.
- **Wave:** 7, in parallel with T9.
- **Lane:** `README.md` after T8.

## Why (user story)

> As a developer, I want:
>
> - **US-05:** the run to stop when the change needs a design decision or is too large, so that I am not left with half a restructuring;
> - **US-06:** a bug found on the way kept and reported, so that the refactor stays pure and the bug is not forgotten;
>
> — `spec.md §4, US-05, US-06, verbatim` · full text: [spec.md](../spec.md)

This task tells a developer when to use the command, what it proves, and how a run can end.

## Inlined context

> - One command takes a restructuring from its description to a reviewed commit, without a spec or an architecture document.
> - "The behaviour is the same" is shown by checks that would have noticed a change, not assumed.
> - A refactor that needs a design decision, or is too large for one run, is stopped before it is half done.
>
> — `spec.md §2, verbatim` · full text: [spec.md](../spec.md)

> - **Small** means: the target structure fits a few lines in the record, it needs no architecture decision that is hard to reverse, and it is done in at most 5 parts with all checks passing after each.
>
> — `spec.md §4.1 R5, verbatim` · full text: [spec.md](../spec.md)

**Limit to state:** `refactor` needs a git repository with at least one commit (SAD §2).

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Host forms for the table in the README:

> | Host | Form |
> |---|---|
> | Claude Code | `/sdd-one:refactor [argument]` |
> | Codex CLI | `$sdd-one-refactor [argument]` |
> | Cursor | type `/`, pick `sdd-one-refactor`, then the argument |
> | OpenCode | `/sdd-one-refactor [argument]` |
> | GitHub Copilot (CLI · app) | `/sdd-one:refactor [argument]` (file install without the CLI: `/sdd-one-refactor [argument]`) |
>
> — `contracts/cli.md §1.1, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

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

### AC-17 — cross-context

> **Given** a host without sub-agents
> **When** the restructure step is finished
> **Then** the run stops before the review with nothing committed, and tells the developer how to continue in a fresh session, which starts at the review
>
> — `spec.md §5, AC-17, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Add «Restructuring: `refactor`» after the section on `fix`, in the same shape: two ways to run it, host forms, the six steps, continuing, how a run can end, a short example — `README.md`.
- [ ] Add `refactor.md` and `spec-docs/refactors/` to «Where the work is saved» — same file.
- [ ] Only spike is still to come before 1.0.0; add `refactor` to the list of all skills — same file.
- [ ] Add pin, part, reference edit, open break, saved content and run rules with a NOT-reference; correct entries that say refactor has no flow — `CONTEXT.md`.
- [ ] Add `refactor` next to `task` and `fix` — `assets/skill-flow.svg`.

## Edge cases

| Case | Behaviour |
|---|---|
| a reader has a bug or wants new behaviour | the section points to `fix` and to `start` |
| a reader has no sub-agents | the section says that the run stops before review and how it goes on |

## Definition of Done

- [ ] `grep -n -i 'refactor and spike' README.md` finds nothing
- [ ] the four criteria below are each told in one named place of the README
- [ ] the rendered diagram has no overlapping text
- [ ] `python3 scripts/validate_plugin.py` passes
