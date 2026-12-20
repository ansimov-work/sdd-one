# Epic — agent-docs-root

> **Spec:** [spec.md](../spec.md) · **Design:** [sad.md](../sad.md) · **Data model:** none (no schema) · **API:** none — surface `cli`; no `contracts/cli.md` was produced on route `quick`, so the offer / summary / `kept-in-place.md` wording is defined in `skills/_shared/document-root.md` (T1, T2) · **ADRs:** [adr/](../adr/)

> **Scope change (ADR-0005):** the migration was dropped. Delivered: the rename (T4–T7), the fresh-project eval (T8), README, agents and 4.0.0 (T10), the validator check (T11) and this repository's move by hand (T13). T1–T3, T9 and T12 are dropped. The plan below is the original one.

## Goal

Every pipeline document lives under one root, `agent-docs/`, separate from the developer's own `docs/`. A project started on an earlier version keeps working: the first stage it runs offers to move the pipeline documents, moves them all or none after a yes, and never touches what the developer wrote. The validator stops the rename from regressing, and sdd-one itself moves too (spec §2 Goals 1–3, US-06).

## Scope

- **In:** the new shared contract `skills/_shared/document-root.md`; the guard in `write-and-commit.md` and the note in `handoff.md`; one entry pointer + the path rename in the 22 document-touching skills; agents, README (plus an upgrade section) and version 4.0.0; existing eval fixtures moved; new headless `document-root-*` scenarios and an interactive migration protocol; the validator's «document root» check; four `CONTEXT.md` terms; this repository's own move.
- **Out:** a permanent read path for the old root; moving or editing developer-authored documents; rewriting references outside the document root; anything belonging to `start` (spec §3). Per-host manual runs on Codex, Cursor, OpenCode and Copilot are release work for `ship` (T9 supplies the log table).

**Size note.** `.size` says XS / route `quick` (owner's choice, spec §1). The breakdown has 13 tasks across 6 waves — XS in the size matrix means 1 PR in ≤ 1 day. The scope was kept as specified; re-run `/sdd-one:classify-size agent-docs-root` if the route should change.

## Task map

```mermaid
flowchart LR
    T1[T1 contract: detect + offer] --> T2[T2 contract: move protocol]
    T1 --> T3[T3 commit guard + handoff]
    T1 --> T4[T4 pointer + rename: entry skills]
    T1 --> T5[T5 pointer + rename: design skills]
    T1 --> T6[T6 pointer + rename: build skills]
    T4 --> T7[T7 existing eval fixtures]
    T5 --> T7
    T6 --> T7
    T2 --> T8[T8 headless evals]
    T4 --> T8
    T8 --> T9[T9 interactive protocol]
    T2 --> T10[T10 README + agents + 4.0.0]
    T3 --> T11[T11 validator check]
    T4 --> T11
    T5 --> T11
    T6 --> T11
    T7 --> T11
    T8 --> T11
    T9 --> T11
    T10 --> T11
    T11 --> T13[T13 dogfood move]
    T12[T12 CONTEXT terms] --> T13
```

**Waves:** 1 — T1, T12 · 2 — T2, T3, T4, T5, T6 · 3 — T7, T8, T10 (T7 and T8 share `evals/README.md`, so they run one after the other) · 4 — T9 · 5 — T11 · 6 — T13.

## Tasks

See [tracker.md](./tracker.md) for status. Machine contract: [tasks.json](../tasks.json).

| # | Task | Layer | Blocked by | DoD (short) |
|---|---|---|---|---|
| T1 | Contract: probe, catalogue, legacy ADRs, offer, unattended stop, AC-01b, `kept-in-place.md` | domain | — | `document-root.md` detection half + pointer line exist; validator green |
| T2 | Contract: preflight, rewrite, `git mv` + re-stage, prune, identity, clash, summary | domain | T1 | Move protocol covers every AC-03/06/07 clause by a named step |
| T3 | Commit guard + handoff migration line; `handoff.md` paths | domain | T1 | Guard row + handoff rule present; `handoff.md` has no old-root path |
| T4 | Pointer + rename: `_shared` rest, roadmap, survey, scaffold, interview, specify, clarify, glossary, classify-size | wiring | T1 | 8 skills carry the pointer; grep empty |
| T5 | Pointer + rename: design, sequences, data-model, api, screens, ux-flows, design-system, decide-adr | wiring | T1 | 8 skills carry the pointer; grep empty |
| T6 | Pointer + rename: tasks, plan-tests, implement, review, ship, fix | wiring | T1 | 6 skills carry the pointer; grep empty |
| T7 | Existing eval fixtures + prompts + rubrics → `agent-docs/` | tests | T4, T5, T6 | Touched scenarios pass `evals/run.sh` |
| T8 | Headless `document-root-*` scenarios (fresh, offer, half-migrated, 500-doc probe) | tests | T2, T4 | Four scenarios pass `evals/run.sh` |
| T9 | Interactive migration protocol + per-host log table | tests | T8 | Protocol file written; one Claude Code pass recorded |
| T10 | README paths + upgrade section, agents, version 4.0.0 | docs | T2 | Upgrade section present; 5 manifests 4.0.0; validator green |
| T11 | Validator «document root» check + allowlist | wiring | T3–T10 | Green on the tree; seeded leftover fails with `path:line` |
| T12 | `CONTEXT.md`: four new terms | docs | — | Four terms with NOT-references |
| T13 | Dogfood: migrate this repository | docs | T11, T12 | Nothing under `docs/`; 0 broken links; committed as renames |

## Risks / Hard rules

- **Authorization (spec §6.1):** files move only after the developer's explicit yes in the current session; no unattended path moves files — T1, T8, T9.
- **Atomicity (spec §6):** all listed documents move or none; a clash refuses everything; never overwrite — T2, T9.
- **Version-control history (spec §6):** moved tracked files are staged renames, never committed by the stage — T2, T3, T13.
- **Detection overhead (spec §6):** ≤ 1 s on ≤ 500 pipeline documents — existence checks only (T1); T8 measures a proxy (tool-call shape + `duration_ms`), because LLM wall-clock noise is larger than 1 s.
- **Validator lands last (T11):** landing it earlier turns CI red until every rename is in.
- **Headless evals cannot confirm.** `evals/run.sh` runs `claude -p`, which counts as unattended (AC-04), so every confirmed-migration path (AC-01b, AC-03, AC-05, AC-07) is proven by the manual protocol T9, not by `run.sh`. This refines SAD §5's list of `document-root-*` scenarios.
- **T13 is last and moves this feature's own `tasks.json` / `tracker.md`**; run it from this checkout (`--plugin-dir .`), never the installed 3.1.0.
- SAD §11: hosts may follow the contract differently (per-host log, T9); catalogue drift from templates (T1 rule: change the row in the same change).
