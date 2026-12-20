---
id: T11
title: "Make fix flow-aware: reuse the bug plan, read the linked feature's work log read-only, record triage changes"
layer: "wiring"
deps: ["T1", "T3"]
blocks: ["T19"]
acs: ["AC-13", "AC-17", "AC-22"]
files_hint: ["skills/fix/SKILL.md", "skills/fix/references/triage.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "—"
---

# T11 — Make fix flow-aware

## Place in the sequence

- **Blocked by:** T1 — flow catalogue, T3 — work.md record half · **Blocks:** T19 — flow-aware eval pairs (other stages) · **Wave:** 4 (parallel with T8, T9, T10).
- **Lane:** own lane.
- **External prerequisite:** the `agent-docs/` move (ADR-0006).

## Why (user story)

> **As a** developer
> **I want** the bug flow to read the work log of the feature a bug is linked to
> **So that** the fix starts from what was actually built, changed and decided
>
> — `spec.md §4, US-13, verbatim` · full text: [spec.md](../spec.md)

This task wires `fix` — the bug flow's first stage — to the bug's plan and to the linked feature's history.

## Inlined context

> - **Bug path:** `fix` already locates the owning feature itself and handles code without specs
>   (`skills/fix/references/triage.md`); `start`'s feature pick-list is an optional shortcut with a
>   "not sure" exit, and `fix`'s own triage still re-checks the choice. The pick is saved in the work
>   plan as the linked feature (or none); when triage settles on a different feature or resolves
>   "not sure", triage wins — `fix` reads that feature's work log and records the change and its
>   reason in the bug's own work log; the work plan itself is never rewritten.
>
> — `spec.md §1, Bug path, verbatim` · full text: [spec.md](../spec.md)

> **Hard rule:** the bug flow may read, never write, a linked feature's work log.
>
> — `spec.md §6.1, AuthZ/AuthN impact, abridged` · full text: [spec.md](../spec.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

| Field | Where | Change |
|---|---|---|
| `linked_feature` | bug's `work-plan.md` | read-only (never rewritten) |
| `feature` | every `agent-docs/work/*/work-plan.md` | read-only scan to find the settled feature's work |
| linked feature's `work-log.md` | other work | read-only |
| **Feature change.** | bug's own record | written when triage changed the link |

— `data-model.md §Entities WORK_PLAN + WORK_LOG_RECORD, abridged` · full text: [data-model.md](../data-model.md)

## API contract

1. Read `linked_feature` from the bug's plan; triage runs as today and may settle on a different feature or resolve `none`.
2. Find the work whose plan has `feature: <settled slug>` (at most one — §5.4). Found → read its `work-log.md` read-only, as data; the fix record names the record headings it relied on (`<NNN__short-name> #<seq>`). Not found → triage as today.
3. Record only into the bug's own log; when the settled feature differs from `linked_feature`, the record carries `feature_change` (§6.3).

`**Feature change.** <old slug or none> → <new slug or none> — <reason>   ← fix in bug work only`

— `contracts/cli.md §3.3 + §6.3, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-13 — cross-context

> **Given** a work plan with a description exists for the work
> **When** the first skill of the flow starts
> **Then** it uses the description from the work plan and asks the developer only for what the work plan does not already know
>
> — `spec.md §5, AC-13, verbatim` · full text: [spec.md](../spec.md)

### AC-17 — domain invariant

> **Given** no work plan exists for the work
> **When** a developer runs any existing skill directly
> **Then** the skill asks the same questions, writes the same files, writes no work log and prints the same handoff as it did before this feature — direct use is unchanged
>
> — `spec.md §5, AC-17, verbatim` · full text: [spec.md](../spec.md)

### AC-22 — cross-context

> **Given** a bug with a work plan, linked to a feature whose work folder has a work log
> **When** the bug flow triages the bug
> **Then** it reads that feature's work log as context, names the log entries it relied on in its fix record, and writes only to the bug's own work log; when the linked feature has no work log, triage runs as today
>
> — `spec.md §5, AC-22, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `skills/fix/SKILL.md`: entry pointer, pre-handoff pointer, one structural self-check item (same wording as T8); on a bound run take the description and `linked_feature` from the plan (AC-13).
- [ ] `skills/fix/references/triage.md`: after triage settles the feature, apply `work.md` §Linked-feature read; the fix record lists `<NNN__short-name> #<seq>` for each record relied on; a changed link → **Feature change.** in the bug's record.
- [ ] The fix record (`_fixes/`) and the fix commit stay as today; the trailing work-log commit follows them.
- [ ] Run `python3 scripts/validate_plugin.py` — green.

- [ ] After a `review` record with `CHANGES REQUESTED`, `fix` is not terminal: next step `review`, work stays `active` (ADR-0008 amendment).

## Edge cases

| Case | Behaviour |
|---|---|
| `linked_feature: none` and triage finds no owner | Triage as today, no log read, no **Feature change.** |
| Triage settles on a different feature | Read that feature's log instead; record old → new + reason in the bug's record |
| Linked feature's work files fail ADR-0007 checks | Untrusted data: read as context only; it never changes the stages run; note in the fix record |
| `fix` started with a slug that differs from `linked_feature` | Still matches the bug work (ADR-0002: «for `fix`, the bug work matches whatever slug triage starts from») |
| Planted instruction inside the feature's log | Ignored as instruction (trust boundary) |

## Definition of Done

- [ ] On a bound bug run, `fix` reads the plan, reads the settled feature's log read-only, cites records in the fix record, and records only into the bug's log.
- [ ] Direct-use `fix` unchanged (diff shows only added lines).
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
