---
id: T2
title: "[Dropped, ADR-0005] Write the move half of skills/_shared/document-root.md: preflight, rewrite, git mv + re-stage, prune, AC-06 identity, clash stop, summary and outside-root scan"
layer: "domain"
deps: ["T1"]
blocks: ["T8", "T10"]
acs: []
files_hint: ["skills/_shared/document-root.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "superseded by ADR-0005 (migration dropped)"
---

# T2 — Write the move half of `skills/_shared/document-root.md`

> **Dropped (ADR-0005):** this work is not part of the delivered change. The text below is the original plan.

## Place in the sequence

- **Blocked by:** T1 — detection half of the contract · **Blocks:** T8 — headless eval scenarios (and through it T9, the interactive protocol), T10 — README upgrade section · **Wave:** 2.
- **Lane:** shares `skills/_shared/document-root.md` with T1 — serialized after it.

## Why (user story)

> **As a** developer
> **I want** to move my pipeline documents to the new document root by confirming one offer
> **So that** my work continues without moving files by hand
>
> — `spec.md §4, US-03, verbatim` · full text: [spec.md](../spec.md)

This task fills the `## Move protocol` section T1 left as a stub: what happens after the developer says yes.

## Inlined context

> **Chosen:** Option 1. The preflight gives AC-07's "nothing moves" for free. With `git mv` each document is in exactly one place at every moment, so no duplicates arise. Because the rewrite happens before the move, an interrupted run leaves documents still under `docs/` that the next stage simply offers again (AC-02/AC-06), with no extra state to trust.
>
> — `adr/0004, Decision outcome, abridged` · full text: [ADR-0004](../adr/0004-preflight-rewrite-then-move-so-a-rerun-finishes-an-interrupted-migration.md)

> After an interruption, some documents still under `docs/` already name `agent-docs/`. This is harmless and is completed by the next run, but for AC-06 "identical" has to mean identical once old-root mentions are rewritten.
>
> — `adr/0004, Consequences / Negative, verbatim` · full text: [ADR-0004](../adr/0004-preflight-rewrite-then-move-so-a-rerun-finishes-an-interrupted-migration.md)

> | Move tool | `git mv` for tracked files, then stage the moved file again so the rewrite is staged with the rename (`git status` shows `R`, not `RM`); plain move for untracked files or outside a git repository; never commit, never overwrite |
> | Rewrite rules | Inside listed documents only: plain-text mentions of old-root pipeline paths → `agent-docs/`; links from a moved document to one that stays are re-pointed; relative links between moved documents are unchanged (same depth) |
> | Identity (AC-06) | An old-root document counts as already moved when it equals its new-root counterpart once old-root mentions are rewritten; its old copy is removed in the migration |
> | Outside-root references | After moving, the stage searches the project's text files outside `agent-docs/` (excluding `.git/`) for paths of moved documents and lists them without editing |
> | Kept and acknowledged items | `agent-docs/kept-in-place.md`: one line per kept old-root path or acknowledged new-root file (path, date, stage) |
> | Errors | A failed move step stops the migration and says which step failed; the next stage's detection finishes it (ADR-0004); a stage never continues its own work on a half-moved project |
>
> — `sad.md §8, six rows (Where-defined column dropped), abridged` · full text: [sad.md](../sad.md)

> else confirmed in this run → Root->>New: preflight, every destination free or identical → alt a destination clashes → Root-->>Dev: names the clashes, project unchanged, stops · else all clear → Root->>Old: rewrites old-root mentions and cross-root links in listed documents → Root->>Git: moves each listed file and stages it with its rewrite → Root->>Old: removes identical old copies and emptied folders → Root->>New: records kept items in kept-in-place.md → Root-->>Dev: summary of moved, stayed and outside-root references → Root-->>Stage: proceed, commit nothing this run
>
> — `sad.md §6, Critical flow 1, confirmed branch, abridged` · full text: [sad.md](../sad.md)

> **Hard rule:** | Migration atomicity | 0 partially migrated projects after a completed or refused run: all listed documents move, or none (an interrupted run is recovered by the next stage, AC-06) | eval scenarios with an injected destination clash (AC-07) and a half-migrated project (AC-06) |
> | Link integrity after migration | 100% of links between moved documents resolve | link check over the new document root in the migration eval |
> | Version-control history of moved documents | 100% of moved tracked files appear as staged renames in the developer's working tree (moved and staged, never committed), not delete + add | eval inspects the uncommitted change set after migration |
>
> — `spec.md §6, three NFR rows, verbatim` · full text: [spec.md](../spec.md)

> **Hard rule:** A destination file that already exists: never overwritten; the whole migration is refused (AC-07).
>
> — `spec.md §6.1, Abuse cases, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. Writes `agent-docs/kept-in-place.md` (format from T1) as the last move step, staged with the migration.

## API contract

Internal — no API surface. The clash message and the summary wording are defined in this contract file.

## Acceptance criteria

### AC-03 — happy path

> **Given** the stage has offered the migration and listed what would move
> **When** the developer confirms
> **Then** every listed pipeline document is under the new document root with its folder structure unchanged, links between moved documents still lead to the right documents, mentions of an old-root location written as plain text inside the moved documents now name the new location (documents that were not moved are never edited), folders the move left empty are removed, the stage shows a summary of what moved and what stayed and lists any references to moved documents found outside the document root without changing them, and the stage continues with its own work
>
> — `spec.md §5, AC-03, verbatim` · full text: [spec.md](../spec.md)

### AC-06 — domain invariant

> **Given** pipeline documents exist under both the old and the new document root, not counting items the developer chose to keep in place during an earlier migration (from then on those count as developer-authored)
> **When** the developer runs any stage that reads or writes pipeline documents
> **Then** each old-root document identical to its counterpart under the new document root counts as already moved, and its old copy is removed as part of the offered migration; the remaining old-root pipeline documents are offered as in AC-02, and if any same-name pair differs, AC-07 applies (invariant: «one document root per project»; this also recovers a migration that was interrupted part-way)
>
> — `spec.md §5, AC-06, verbatim` · full text: [spec.md](../spec.md)

### AC-07 — error

> **Given** the developer confirmed the migration and a document with the same name but different content already exists at its destination under the new document root
> **When** the migration runs
> **Then** no document moves at all, existing files are not overwritten, the developer is told which documents clash and that the project is unchanged, and the stage stops as in AC-04
>
> — `spec.md §5, AC-07, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `skills/_shared/document-root.md` §Move protocol, in this order, each step stated as safe to repeat:
  1. **Preflight** — for every listed item, destination absent or identical (identity rule); any differing destination → name every clash, change nothing, stop as in AC-04.
  2. **Rewrite** — inside listed documents only: old-root pipeline paths → `agent-docs/`; links to documents that stay are re-pointed so they still reach the same file; relative links between moved documents untouched (same depth).
  3. **Move** — tracked: `git mv`, then `git add` the destination; untracked or no git: plain move. Never `--force`, never commit.
  4. **Remove** identical old copies (AC-06) — `git rm` when tracked.
  5. **Prune** folders the move left empty under `docs/` (never `docs/` itself if it still holds anything).
  6. **Record** kept choices in `agent-docs/kept-in-place.md` and stage it.
  7. **Summary** — moved · stayed · separate choices kept · outside-root references (search text files outside `agent-docs/`, excluding `.git/`; list, never edit).
- [ ] §Identity rule: compare after applying the rewrite rules to the old copy.
- [ ] §Errors: a failed step stops, names the step, and the stage does not continue its own work.
- [ ] §After a migration: the stage proceeds with its own work and commits nothing this run — point at `write-and-commit.md` (the guard itself is T3).

## Edge cases

| Case | Behaviour |
|---|---|
| Same-name pair identical before rewrite, or after rewrite | Counts as already moved; old copy removed (AC-06) |
| Same-name pair differs | Whole migration refused, nothing moves, clashes named (AC-07) |
| Project is not a git repository | Plain moves; summary says nothing is staged |
| Mix of tracked and untracked files | `git mv` + re-stage for tracked, plain move for the rest |
| Session killed between move steps | Next stage's probe finds the rest; identical pairs cleared via AC-06 |
| Link from a moved doc to `docs/architecture.md` (stays) | Re-pointed: in `features/x/spec.md`, `../../architecture.md` → `../../../docs/architecture.md` |
| Old-root path mentioned in a developer README | Listed under outside-root references, not edited (spec §3) |

## Definition of Done

- [ ] §Move protocol present with all seven steps, the identity rule and the error rule; the T1 stub heading is filled, not duplicated.
- [ ] A dry read-through against the AC-03 / AC-06 / AC-07 text above finds every clause handled by a named step.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
