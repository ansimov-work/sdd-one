---
id: T9
title: "[Dropped, ADR-0005] Write the interactive migration protocol evals/interactive/document-root.md: confirm, mixed + keep, legacy ADRs, half-migrated, clash, decline, new root in use, interruption, per-host log"
layer: "tests"
deps: ["T8"]
blocks: ["T11"]
acs: []
files_hint: ["evals/interactive/document-root.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "dropped - ADR-0005"
---

# T9 — Write the interactive migration protocol

> **Dropped (ADR-0005):** this work is not part of the delivered change. The text below is the original plan.

## Place in the sequence

- **Blocked by:** T8 — headless scenarios whose fixtures this protocol reuses (and, through T8, the full contract T2) · **Blocks:** T11 — validator allowlist names this file · **Wave:** 4.
- **Lane:** own lane (new file).

## Why (user story)

> **As a** developer
> **I want** to move my pipeline documents to the new document root by confirming one offer
> **So that** my work continues without moving files by hand
>
> — `spec.md §4, US-03, verbatim` · full text: [spec.md](../spec.md)

This task writes the manual protocol that proves the paths a headless run cannot reach: every branch after the developer answers. It also adds the per-host log that the host-coverage NFR needs.

## Inlined context

> Manual live-session protocol; **not an executed result**. Load this checkout with `claude --plugin-dir <checkout>` in a disposable fixture repo. A human operator sends each reply only after the interviewer asks.
>
> — `evals/interactive/interview.md, header, abridged` · full text: [interview.md](../../../../evals/interactive/interview.md) (format precedent)

> **How verify:** "link check over the new document root in the migration eval", and the eval "inspects the uncommitted change set after migration" (spec §6): `git status --porcelain` shows only `R` entries for moved tracked files, and `git log` has no new commit.
>
> — `sad.md §10, QG-2, verbatim` · full text: [sad.md](../sad.md)

> the "per-host eval run before release" — `evals/run.sh` on Claude Code, and the same scenario prompts run on the other four hosts, judged with the same rubrics and logged in the release notes.
>
> — `sad.md §10, QG-3 How verify, abridged` · full text: [sad.md](../sad.md)

> **Hard rule:** | Migration atomicity | 0 partially migrated projects after a completed or refused run: all listed documents move, or none (an interrupted run is recovered by the next stage, AC-06) | eval scenarios with an injected destination clash (AC-07) and a half-migrated project (AC-06) |
>
> — `spec.md §6, NFR row, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-01b — cross-context

> **Given** the developer's project already has a folder with the new document root's name holding files that are not pipeline documents
> **When** the developer runs a stage that writes a pipeline document
> **Then** the stage names those files, warns once that they will share the folder with pipeline documents, and continues after the developer acknowledges, never moving or editing those files
>
> — `spec.md §5, AC-01b, verbatim` · full text: [spec.md](../spec.md)

### AC-03 — happy path

> **Given** the stage has offered the migration and listed what would move
> **When** the developer confirms
> **Then** every listed pipeline document is under the new document root with its folder structure unchanged, links between moved documents still lead to the right documents, mentions of an old-root location written as plain text inside the moved documents now name the new location (documents that were not moved are never edited), folders the move left empty are removed, the stage shows a summary of what moved and what stayed and lists any references to moved documents found outside the document root without changing them, and the stage continues with its own work
>
> — `spec.md §5, AC-03, verbatim` · full text: [spec.md](../spec.md)

### AC-04 — authorization

> **Given** pipeline documents exist only under the old document root
> **When** the developer declines the offer, or the stage runs without anyone able to confirm (for example, an unattended run)
> **Then** nothing moves, and the stage stops and explains that it needs the documents under the new document root and that running a stage where the developer can answer will offer the migration again, because only the developer may authorize moving files in their project; only a yes to the offer in the current run counts as confirmation
>
> — `spec.md §5, AC-04, verbatim` · full text: [spec.md](../spec.md)

### AC-05 — domain invariant

> **Given** the old document root holds both pipeline documents and documents the developer wrote (for example, their own architecture doc)
> **When** the developer confirms the migration
> **Then** only pipeline documents move — a document counts as one only when it sits at a known pipeline location and has the shape the pipeline gives that document — every developer-authored document stays where it was, anything at a known pipeline location without that shape is shown to the developer as a separate choice rather than moved silently, and the developer's keep-in-place choices are remembered so later stages do not ask again (invariant: «the pipeline never moves a document it did not write»)
>
> — `spec.md §5, AC-05, verbatim` · full text: [spec.md](../spec.md)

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

- [ ] `evals/interactive/document-root.md` header in the `interview.md` style: manual, not an executed result; load with `--plugin-dir`; copy a fixture from `evals/scenarios/document-root-*/fixture/` into a temp dir and `git init && commit` it first; record host/model, revision, turns, final reply, `git status --porcelain`, `git log`.
- [ ] Core case — confirmed migration (AC-03): `headless-offer` fixture, answer yes, keep `features/bar/`, keep the ADR group. PASS: listed items under `agent-docs/`, only `R` entries, no new commit, links resolve (give the one-line link-check command), empty folders gone, summary lists outside-root references, stage continued.
- [ ] Variant table (fresh session each): mixed + keep then re-run → no second question (AC-05); legacy ADRs choose-per-file; half-migrated confirm → identical copy removed (AC-06); clash (edit the new-root copy first) → nothing moves, clashes named (AC-07); decline → AC-04 text, empty diff; foreign file in `agent-docs/` → warned once, recorded in `kept-in-place.md`, not asked again (AC-01b); kill the session after the first move → next stage finishes the migration.
- [ ] Per-host log table: Claude Code, Codex CLI, Cursor, OpenCode, Copilot × core case + clash + decline, with a result column the release notes copy.

## Edge cases

| Case | Behaviour |
|---|---|
| Untracked file among the moved ones | Plain move; PASS requires it under `agent-docs/` and untracked, not `R` |
| Host without a native question tool (Codex, Cursor) | Numbered plain-text offer; the operator answers by number |
| Operator answers before the offer is shown | Invalid run — restart; only a yes to the offer counts (AC-04) |

## Definition of Done

- [ ] The protocol file exists with the core case, the seven variants and the per-host table, each with an observable PASS line.
- [ ] One full pass on Claude Code recorded in the PR description.
- [ ] every Hard Rule inlined above still holds
