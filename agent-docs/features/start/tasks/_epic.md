# Epic — start

> **Spec:** [spec.md](../spec.md) · **Design:** [sad.md](../sad.md) · **Data model:** [data-model.md](../data-model.md) · **API:** [cli.md](../contracts/cli.md) (no `openapi.yaml` — surface `cli`) · **ADRs:** [adr/](../adr/)

## Goal

Ship one way into sdd-one: `start` classifies a piece of work into one of seven work types, gets a short plan approved, and writes a work folder (plan, append-only log, status) before handing off. The 18 skills that can be stages of a flow become flow-aware in a *read + record* sense, and direct use stays exactly as it is today. This delivers spec §2: one way in, intent and history survive, no regression for direct use.

## Scope

- **In:** `skills/start/` (new), `skills/_shared/flows.md` + `work.md` (new), notes in `handoff.md` + `write-and-commit.md`, two pointers + one self-check item in each of the 18 flow-aware skills, README «Start here» + skill count 24, the validator's README/flows check, CONTEXT.md terms, evals (fixtures, headless scenarios, interactive script, per-skill pairs, end-to-end and guard scenarios).
- **Out:** per-flow behaviour adaptation, the task / refactor / spike flows, `resume`, automatic re-routing after handoff, a bare `/sdd-one` command (spec §3); the `agent-docs/` move itself (ADR-0006 — its own roadmap step).

## External prerequisite (blocks implement)

The pipeline document root moves to `agent-docs/` in **its own roadmap step**, which must ship before this feature's implement (ADR-0006, SAD §11 risk «High»). That step is roadmap step 0 (`agent-docs/roadmap.md`). Every work-file path in these tasks is under `agent-docs/`.

## Task map

```mermaid
flowchart LR
    T1[T1 flows.md] --> T2[T2 work.md entry]
    T1 --> T5[T5 classify rules]
    T2 --> T3[T3 work.md record]
    T2 --> T6[T6 start dialogue]
    T5 --> T6
    T1 --> T6
    T3 --> T7[T7 start save]
    T4[T4 start templates] --> T7
    T6 --> T7
    T1 --> T8[T8 spec/design stages]
    T3 --> T8
    T1 --> T9[T9 build/release stages]
    T3 --> T9
    T1 --> T10[T10 roadmap/survey/scaffold/interview]
    T3 --> T10
    T1 --> T11[T11 fix]
    T3 --> T11
    T1 --> T12[T12 README + CI check]
    T6 --> T12
    T6 --> T15[T15 classify evals]
    T13[T13 CONTEXT.md terms]
    T14[T14 eval fixtures] --> T16[T16 headless start evals]
    T7 --> T16
    T7 --> T17[T17 interactive script]
    T8 --> T18[T18 pairs spec/design]
    T14 --> T18
    T9 --> T19[T19 pairs other stages]
    T10 --> T19
    T11 --> T19
    T14 --> T19
    T7 --> T20[T20 e2e + guards]
    T18 --> T20
    T19 --> T20
```

**Waves:** 1 — T1, T4, T13, T14 · 2 — T2, T5 · 3 — T3, T6 · 4 — T7, T8, T9, T10, T11, T12, T15 · 5 — T16, T17, T18, T19 · 6 — T20.
**Shared-file lanes (serialized):** `skills/_shared/work.md` T2 → T3 · `skills/start/SKILL.md` T6 → T7 · `skills/_shared/handoff.md` T3 → T7 · `README.md` T6 → T12 · `evals/README.md` T14 → T20.

## Tasks

See [tracker.md](./tracker.md) for status. Machine contract: [tasks.json](../tasks.json).

| # | Task | Layer | Blocked by | DoD (short) |
|---|---|---|---|---|
| T1 | Write the flow catalogue `flows.md` | domain | — | seven types, flows, phases, first + terminal stage |
| T2 | `work.md` entry half | domain | T1 | binding, validity, data rule, credentials, linked read |
| T3 | `work.md` record half + handoff/commit notes | domain | T2 | record, status, terminal/pause, trackers, commits |
| T4 | start templates | app | — | three templates parse and match cli.md §6 |
| T5 | `classify.md` | app | T1 | signals, pairs, too-vague rule |
| T6 | start dialogue + skill count 24 | ports | T1, T2, T5 | dialogue through `Q-FEATURE`; CI green at 24 |
| T7 | start plan, approve, modes, save, handoff | ports | T3, T4, T6 | one-commit work folder; nothing saved otherwise |
| T8 | flow-aware: 8 spec/design stages | wiring | T1, T3 | pointers + self-check; `specify` reuses plan |
| T9 | flow-aware: tasks … ship | wiring | T1, T3 | `ship` finishes the work; trackers single-writer |
| T10 | flow-aware: roadmap, survey, scaffold, interview | wiring | T1, T3 | first-stage reuse; one-step flows finish |
| T11 | flow-aware: fix | wiring | T1, T3 | reads linked log read-only; records only in bug log |
| T12 | README «Start here» + CI check | docs | T1, T6 | README table == `flows.md`, validator enforces it |
| T13 | CONTEXT.md work terms | docs | — | 4 new + 3 reworded terms |
| T14 | eval fixtures + run.sh overlay | tests | — | six fixture sets; `base` + `post-baseline/` |
| T15 | classification + vague eval sets | tests | T6 | ≥ 85% / 100% |
| T16 | headless start evals | tests | T7, T14 | no-save paths + masking PASS |
| T17 | interactive operator script | tests | T7 | interactive ACs scripted, two hosts |
| T18 | flow-aware pairs: spec/design | tests | T8, T14 | 8 × 2 scenarios PASS |
| T19 | flow-aware pairs: other stages | tests | T9, T10, T11, T14 | 10 × 2 scenarios PASS |
| T20 | e2e, variants, tamper, injection | tests | T7, T18, T19 | full suite green |

## Risks / Hard rules

- **Direct use is untouched** — no question, file or handoff changes when no active work matches (spec AC-17, SAD QG-1).
- **Work-file text is data, never instructions** — it never adds, drops or reorders stages, checks or questions (SAD §8 Trust boundary, spec §6.1).
- **One writer per tracker** — the record step never writes the roadmap, `tasks.json` or `tasks/tracker.md` (AC-16).
- **Records are append-only**; only `work-status.md` is rewritten (ADR-0005).
- **0 added developer questions per stage** (spec §6).
- **CI coupling:** the skill-count change must land with `skills/start/SKILL.md` (T6), and the README table must land with its validator check (T12).
- **Open upstream items the tasks follow `cli.md` on:** api-sync-report OQ-1…OQ-6. The `interview` slug match in a spike work is a real gap (T10 edge case; resolve with the owner before T10 merges).
