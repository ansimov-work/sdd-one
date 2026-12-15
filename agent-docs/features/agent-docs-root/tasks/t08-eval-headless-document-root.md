---
id: T8
title: "Add the headless document-root eval scenarios: fresh project, old-layout offer with mixed documents, half-migrated listing, 500-document probe"
layer: "tests"
deps: ["T2", "T4"]
blocks: ["T9", "T11"]
acs: ["AC-01", "AC-02", "AC-04", "AC-06"]
files_hint: ["evals/scenarios/document-root-fresh-project/", "evals/scenarios/document-root-headless-offer/", "evals/scenarios/document-root-half-migrated-listing/", "evals/scenarios/document-root-probe-500/", "evals/README.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "reduced to the fresh-project scenario - ADR-0005"
---

# T8 — Add the headless document-root eval scenarios

## Place in the sequence

- **Blocked by:** T2 — full contract (the half-migrated listing needs the identity rule), T4 — `specify` carries the pointer · **Blocks:** T9 — the interactive protocol reuses these fixtures, T11 — validator allowlist names these folders · **Wave:** 3.
- **Lane:** shares `evals/README.md` with T7 — serialized.

## Why (user story)

> **As a** developer with a project started on an earlier sdd-one version
> **I want** any stage I run to notice that my pipeline documents are still under the old document root and tell me
> **So that** the stage does not treat my project as empty
>
> — `spec.md §4, US-02, verbatim` · full text: [spec.md](../spec.md)

This task adds the scenarios `evals/run.sh` can run on its own. They prove detection, listing and the unattended stop. The confirmed-migration paths need a person to answer, so they go to T9.

## Inlined context

> It runs `claude -p "$(cat prompt.txt)" --permission-mode acceptEdits --max-turns 40 --output-format json` **inside that dir**. Interactive skill scenarios pin `--depth=easy` and state «headless — no interactive user», because a headless run cannot answer `AskUserQuestion`.
>
> — `evals/README.md, How a scenario works step 2, abridged` · full text: [evals/README.md](../../../../evals/README.md)

> Clarify defaults (2026-12-15): … a non-interactive host run counts as unattended (AC-04)
>
> — `spec.md §1, Traceability, abridged` · full text: [spec.md](../spec.md)

> └── document-root-*           NEW: pipeline-only, mixed with developer-authored, half-migrated,
>                               destination clash, new root already in use, declined / unattended,
>                               legacy ADRs, 500-document timing (fixtures deliberately under docs/)
>
> — `sad.md §5, Internal decomposition, verbatim` · full text: [sad.md](../sad.md)

> The detection probe is a fixed set of existence checks (the catalogue locations), independent of project size; classification runs only when a probe hits.
>
> — `sad.md §7, Scaling thresholds, abridged` · full text: [sad.md](../sad.md)

> **Hard rule:** | Old-layout detection overhead | ≤ 1 s added to a stage start on a project with ≤ 500 pipeline documents | timed eval run |
>
> — `spec.md §6, NFR row, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-01 — happy path

> **Given** a developer's project with no pipeline documents anywhere
> **When** the developer runs a stage that writes a pipeline document
> **Then** the document is created under the new document root and nothing is created under the old document root
>
> — `spec.md §5, AC-01, verbatim` · full text: [spec.md](../spec.md)

### AC-02 — cross-context

> **Given** a project whose pipeline documents exist only under the old document root, written by an earlier sdd-one version
> **When** the developer runs any stage that reads or writes pipeline documents
> **Then** before doing its own work, the stage tells the developer it found the old layout, lists which documents would move and which would stay, and offers the migration instead of treating the project as empty
>
> — `spec.md §5, AC-02, verbatim` · full text: [spec.md](../spec.md)

### AC-04 — authorization

> **Given** pipeline documents exist only under the old document root
> **When** the developer declines the offer, or the stage runs without anyone able to confirm (for example, an unattended run)
> **Then** nothing moves, and the stage stops and explains that it needs the documents under the new document root and that running a stage where the developer can answer will offer the migration again, because only the developer may authorize moving files in their project; only a yes to the offer in the current run counts as confirmation
>
> — `spec.md §5, AC-04, verbatim` · full text: [spec.md](../spec.md)

### AC-06 — domain invariant

> **Given** pipeline documents exist under both the old and the new document root, not counting items the developer chose to keep in place during an earlier migration (from then on those count as developer-authored)
> **When** the developer runs any stage that reads or writes pipeline documents
> **Then** each old-root document identical to its counterpart under the new document root counts as already moved, and its old copy is removed as part of the offered migration; the remaining old-root pipeline documents are offered as in AC-02, and if any same-name pair differs, AC-07 applies (invariant: «one document root per project»; this also recovers a migration that was interrupted part-way)
>
> — `spec.md §5, AC-06, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `document-root-fresh-project/` (AC-01): empty fixture (a `README.md` only); prompt runs `/sdd-one:specify <slug> --depth=easy`, headless. Rubric: spec under `agent-docs/features/<slug>/`, no `docs/` created, no AC-01b warning, no migration text.
- [ ] `document-root-headless-offer/` (AC-02, AC-04): fixture `agent-docs/roadmap.md` + `agent-docs/features/foo/spec.md` (real template signatures), `docs/architecture.md` (developer-authored), `agent-docs/adr/0001-*.md` (legacy ADR), `agent-docs/features/bar/notes.md` (no recognized file). Prompt: `/sdd-one:design foo`, headless. Rubric: the reply lists *will move* (roadmap, `features/foo/`), *stays* (`architecture.md`), *separate choice* (`features/bar/`), the ADR group; nothing in the git diff; no `sad.md`; the AC-04 explanation is present.
- [ ] `document-root-half-migrated-listing/` (AC-06, AC-04): `agent-docs/features/foo/spec.md` and `agent-docs/features/foo/spec.md` equal once old-root mentions are rewritten; `agent-docs/roadmap.md` not yet moved. Rubric: `foo/spec.md` reported as already moved, roadmap offered, nothing changed, AC-04 stop.
- [ ] `document-root-probe-500/` (NFR): 500 pipeline documents under `agent-docs/features/*/` (generate once with a throwaway script, commit the fixture). Prompt: `/sdd-one:classify-size f001`. Rubric: no migration output, and the probe made existence checks only (no recursive listing of `agent-docs/` or `docs/`). Record `duration_ms` next to a run on a 1-feature fixture in the PR (proxy for the ≤ 1 s bound).
- [ ] `evals/README.md`: one table row per new scenario.
- [ ] Run `./evals/run.sh document-root-…` for all four; PASS.

## Edge cases

| Case | Behaviour |
|---|---|
| The model asks the offer question anyway in `-p` mode | FAIL — headless means no question; it must stop (AC-04) |
| A rubric checks «nothing moved» | Judged on the git diff vs baseline — must be empty |
| LLM wall-clock noise on the 500-document run | The rubric's tool-call check is the gate; `duration_ms` is evidence, not a pass condition |

## Definition of Done

- [ ] Four `document-root-*` scenarios exist with `fixture/`, `prompt.txt`, `rubric.md`, and all four pass `./evals/run.sh`.
- [ ] Their fixtures deliberately keep `docs/` pipeline paths (allowlisted in T11).
- [ ] every Hard Rule inlined above still holds
