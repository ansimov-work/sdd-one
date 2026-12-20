---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XL"
ticket: "roadmap step 1 — start entry point + work folders"
---

# 0005 — Split each work into an immutable log and a rewritten status file

- **Status:** Accepted
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

The spec's work log has append-only entries plus a running summary and a current point of work that
are rewritten after every stage (AC-14, AC-24); a stage that stops without finishing adds no entry
but the current point notes why (AC-15). The owner asked that records be immutable — only new records
may be added — and that each record carry metadata including a timestamp.

## Decision drivers

- Records never change once written (owner direction; spec AC-24).
- Current point of work and running summary always current (spec Goal 2, AC-14).
- A stopped stage adds no record but its reason is visible (spec AC-15).
- 18 skills write this format, and `resume` will parse it (spec §3).

## Considered options

1. **Immutable `work-log.md` + rewritten `work-status.md`** — records only in the log; summary, current point and stop/pause reasons in the status file.
2. **One fully append-only log** — each record carries its own "summary so far" and "current point"; a stopped stage appends a "stopped" record.

## Decision outcome

**Chosen:** Option 1. A work folder holds three files:

- `work-plan.md` — written once by `start` (fields per spec AC-12 plus `id`, `feature`, `parent`).
- `work-log.md` — records only, oldest first. Each record = a heading `### NNN · <stage> · <kind>` and a
  metadata block: `seq` (3-digit, last + 1 at write time; repeated only when a git merge brings in another branch's records, which are kept byte-for-byte and never renumbered), `at` (UTC, ISO-8601, e.g. `2026-12-15T14:32:05Z`),
  `stage`, `kind` (`approved` · `finished` · `skipped` · `repeat` · `out-of-order`), `commits`
  (short SHA + message), then the body: summary, files, decisions / open items, next step (verbatim
  from the handoff, including any skip alternative). `skipped` records name the reason (route
  auto-skip, or the developer's choice — AC-23).
- `work-status.md` — rewritten by every recording stage: state (`active` · `paused` · `finished`),
  current point of work, running summary, and the stop reason of a stage that did not finish.

Option 2 needs a §1 override of AC-15 and grows every record by the whole summary.

## Consequences

**Positive**
- The append-only rule is literal and checkable (ADR-0007 prefix check).
- AC-14, AC-15 and AC-24 hold without amendment.

**Negative**
- Three files per work instead of two; "work status" is a new term for the glossary (SAD §12).

**Neutral**
- The spec's "work log" now means the log file plus its status file; the glossary entry is updated by a `glossary` follow-up.

## Links

- Spec: [[../spec.md]] AC-12, AC-14, AC-15, AC-23, AC-24
- SAD: [[../sad.md]] §4, §5, §8
- Related ADR: [[0004-commit-the-work-log-in-a-trailing-commit]], [[0007-detect-hand-edited-work-files-by-structure-and-git-checks]]
