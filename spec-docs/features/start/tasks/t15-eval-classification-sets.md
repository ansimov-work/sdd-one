---
id: T15
title: "Add the start classification eval (labelled and too-vague items)"
layer: "tests"
deps: ["T6"]
blocks: []
acs: ["AC-01", "AC-03", "AC-04"]
files_hint: ["evals/scenarios/start-classify/"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "—"
---

# T15 — Add the start classification eval (labelled and too-vague items)

## Scope change (owner decision, 2026-12-16)

The vague set and the nearest-flow offer are merged into `start-classify`. The recorded results cover the earlier, separate versions; the merged scenario has not run. Where the text below asks for more, this section wins.

## Place in the sequence

- **Blocked by:** T6 — start dialogue (classification runs end-to-end) · **Blocks:** — · **Wave:** 4.
- **Lane:** own lane (new scenario dirs only).

## Why (user story)

> **As a** developer
> **I want** to describe my work in a sentence and get one work type proposed with a one-line reason
> **So that** I don't have to know which skill begins which flow
>
> — `spec.md §4, US-01, verbatim` · full text: [spec.md](../spec.md)

This task proves the release accuracy targets for the first proposal and for rejecting vague descriptions.

## Inlined context

> | Work-type accuracy on first proposal | ≥ 85% of a labelled set of ≥ 21 classifiable descriptions (≥ 3 per work type, some deliberately fitting two types); each item scored on the one proposal `start` makes, after a scripted answer from the item's label to any disambiguation question | eval run before release |
> | Vague descriptions rejected | 100% of a separate set of ≥ 3 too-vague descriptions get no proposal and the AC-03 prompt | eval run before release |
>
> — `spec.md §6, NFR rows, verbatim` · full text: [spec.md](../spec.md)

> Interactive skill scenarios pin `--depth=easy` and state
>    «headless — no interactive user», because a headless run cannot answer `AskUserQuestion`.
>
> — `evals/README.md §How a scenario works, step 2, abridged` · full text: [evals/README.md](../../../../evals/README.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Proposal — one line, before `Q-TYPE`: `Proposed: <type> — <one-line reason>` · non-interactive outcome `start.not_saved_non_interactive` · vague outcome `start.description_vague`.

— `contracts/cli.md §4.2 + §8, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-01 — happy path

> **Given** a developer runs `start` with the description "the export button crashes when the report is empty"
> **When** `start` reads the description
> **Then** it proposes the bug work type with a one-line reason and offers the menu to choose a different work type
>
> — `spec.md §5, AC-01, verbatim` · full text: [spec.md](../spec.md)

### AC-03 — error

> **Given** a developer gives a description too vague to classify, such as "fix it"
> **When** `start` reads the description
> **Then** it makes no proposal on a guess, tells the developer what is missing (what should change and where) and asks once more; if the second answer is still too vague, it shows all seven work types, each with its one-liner and availability mark, for the developer to pick directly
>
> — `spec.md §5, AC-03, verbatim` · full text: [spec.md](../spec.md)

### AC-04 — happy path (disambiguation)

> **Given** a developer gives a description that fits two work types about equally, such as "add CSV export to the reports page"
> **When** `start` reads the description
> **Then** it asks one question that tells the two work types apart, and then proposes one work type with a one-line reason
>
> — `spec.md §5, AC-04, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `evals/scenarios/start-classify/`: a labelled list (≥ 21 items, ≥ 3 per type, some two-type items with the scripted disambiguation answer from the label), the AC-01 and AC-04 examples included; prompt + rubric scoring each item's single proposal; pass at ≥ 85%.
- [ ] `evals/scenarios/start-vague/`: ≥ 3 vague items incl. "fix it"; rubric: no proposal, names what is missing; 100%.
- [ ] Pick the runner shape (one scenario per item, or a batch prompt) and note it in the rubric; headless results prove classification only, never the interactive question flow.
- [ ] Run both scenarios; record the score.

## Edge cases

| Case | Behaviour |
|---|---|
| Headless run cannot answer `Q-DISAMBIG` | The prompt carries the scripted answer from the item's label (spec §6 scoring rule); if `start` cannot consume it headless, score via T17's interactive script and say so |
| AC-03 second-answer menu | Interactive — checked in T17, not here |
| Score 80–85% | Fail; tune `classify.md` (T5), not the labels |

## Definition of Done

- [ ] Classification set ≥ 21 items scores ≥ 85%; vague set ≥ 3 items scores 100%.
- [ ] Scores recorded in the run output kept for the release notes.
- [ ] every Hard Rule inlined above still holds
