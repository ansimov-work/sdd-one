---
id: T12
title: "Add the README «Start here» section and the CI check that its work-type table equals flows.md"
layer: "docs"
deps: ["T1", "T6"]
blocks: []
acs: ["AC-19"]
files_hint: ["README.md", "scripts/validate_plugin.py"]
owner: "ansimov-work"
estimate: "M"
context_budget: "S"
status: "done"
step: "—"
---

# T12 — Add the README «Start here» section and its CI check

## Place in the sequence

- **Blocked by:** T1 — flow catalogue (the source table), T6 — start skill exists (README documents it; count already 24) · **Blocks:** — · **Wave:** 4.
- **Lane:** shares `README.md` with T6 — serialized after it. README table and validator check land together, or CI goes red.

## Why (user story)

> **As a** plugin maintainer
> **I want** the README to document `start` and every flow with the same one-liners the menu shows
> **So that** docs and behaviour can't drift apart
>
> — `spec.md §4, US-11, verbatim` · full text: [spec.md](../spec.md)

This task writes the README section and makes CI fail when its table drifts from `flows.md`.

## Inlined context

> The CI validator compares the README's work-type table with it.
>
> — `adr/0008-keep-one-flow-catalogue-in-shared-flows.md, Decision outcome, abridged` · full text: [ADR-0008](../adr/0008-keep-one-flow-catalogue-in-shared-flows.md)

> | A paused work cannot be re-activated until `resume` ships (ADR-0002) | Medium | README documents writing the id back into `work_in_progress` by hand; `resume` (roadmap step 6) replaces it | ansimov-work |
> | Spec open question OQ4 (bare `/sdd-one`, roadmap D4) stays open | Low | Resolve before the README section is written in `implement`; default: document only `/sdd-one:start` and the per-host forms | ansimov-work |
>
> — `sad.md §11, two risk rows, verbatim` · full text: [sad.md](../sad.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

- README table columns: `# | Work type | What it is for | Availability`, the last cell `available` or the same `not yet available — offers <nearest>` text.

— `contracts/cli.md §4.1, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-19 — happy path

> **Given** a release that includes `start`
> **When** a plugin maintainer compares the README with the menu `start` shows
> **Then** every work type appears in both with the same one-liner and the same availability mark
>
> — `spec.md §5, AC-19, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `README.md`: a «Start here» section before the pipeline table — `/sdd-one:start [description]` with the per-host forms (cli.md §1.1), the seven-row table copied from `flows.md`, the work folder layout, and how to re-activate a paused work by hand until `resume`.
- [ ] Confirm OQ4 (bare `/sdd-one`) with the owner; default: document only `/sdd-one:start` and per-host forms.
- [ ] `scripts/validate_plugin.py`: new group «README work types» — parse the table from `skills/_shared/flows.md` and the README «Start here» table; fail naming the differing row (one-liner or availability), per SAD F10.
- [ ] Run `python3 scripts/validate_plugin.py` — green; then change one README one-liner locally and confirm the check fails naming that row; revert.

## Edge cases

| Case | Behaviour |
|---|---|
| Row order differs | Fail — the menu order is fixed 1–7 |
| Whitespace / markdown emphasis differences | Normalize whitespace only; any word difference fails |
| `flows.md` table missing | Fail with «flows.md work-type table not found» |

## Definition of Done

- [ ] README «Start here» section exists with the seven rows identical to `flows.md`.
- [ ] The validator fails on a one-liner or availability drift and passes on the committed tree.
- [ ] every Hard Rule inlined above still holds
