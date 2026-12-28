---
status: living
updated_at: "2026-12-28"
---

# Roadmap — sdd-one

> **A decomposition, not a promise.** The overall idea broken into incremental steps: what each
> step is, where it comes from, how big it is — or that nobody has looked at it yet — and in which
> order, and parallel lanes, we walk them. **No dates** (except shipped history), **no scores** —
> order is the prioritization. The *solution* for any step lives in its `spec-docs/features/<slug>/`
> spec, not here.

## Destination

A developer runs `/sdd-one:start`, describes any piece of work, approves a short plan for the flow it proposes, and gets tested, independently reviewed results without walking the spec → design → tasks ceremony where the work type doesn't need it.

## Steps

| # | Step | Source | Size | Status |
|---|---|---|:---:|---|
| 0 | Move pipeline documents to `agent-docs/` — rename the document root from `docs/` to `agent-docs/` across every skill, agent, eval, the README and `scripts/validate_plugin.py`; move this repo's own documents; README instructions for moving an existing project's `docs/` by hand (no migration, [ADR-0005](features/agent-docs-root/adr/0005-no-migration-existing-projects-move-their-documents-by-hand.md)); version bump → [spec](features/agent-docs-root/spec.md) | [ADR-0006 §Decision outcome](features/start/adr/0006-move-the-document-root-to-agent-docs-in-its-own-step.md#decision-outcome) | L | shipped |
| 1 | Start entry point + work folders — describe work (or be asked), get one of seven work types proposed with one-liners, approve a short plain-language plan saved as a work plan in a work folder with a step-by-step work log; epic / feature / bug / new project hand off to `roadmap` / `specify` / `fix` / `survey`+`scaffold`; existing skills on those flows become flow-aware (read the work plan, append to the work log; `fix` reads a linked feature's log); README "how to use" section for `start` → [spec](features/start/spec.md) | `spec-docs/idea-brief.md` §7 Recommendation + owner correction ([spec §1](features/start/spec.md#1-context)) | L | building |
| 2 | Task flow — an approved task becomes an on-disk task record, then clean-context test-writing, implementation and independent review in one session, with the record holding the run's state; a run started through `start` adds one record to the work log introduced by step 1; `start` routes "task" to it; README section for the flow → [spec](features/task-flow/spec.md) | `spec-docs/idea-brief.md` §7 Recommendation | M | shipped |
| 3 | Refactor flow — a `refactor` skill takes one restructuring from a refactor record to a reviewed commit in one session: behaviour checks pass before and after and are proved to notice a change, goal checks show the new structure; too many parts are split into smaller refactors, a design decision goes to the feature flow; `start` routes refactor to it → [spec](features/refactor-flow/spec.md) | `spec-docs/idea-brief.md` §7 Recommendation, work 003 ([spec §1](features/refactor-flow/spec.md#1-context)) | S | building |
| 4 | Spike flow → see [Not yet specified](#not-yet-specified) | `spec-docs/idea-brief.md` §7 Recommendation | fog | idea |
| 5 | Per-flow adaptation in existing skills → see [Not yet specified](#not-yet-specified) | owner correction ([spec §3](features/start/spec.md#3-non-goals)) | fog | idea |
| 6 | `resume` command → see [Not yet specified](#not-yet-specified) | owner correction ([spec §3](features/start/spec.md#3-non-goals)) | fog | idea |
| 7 | Rename the document root from `agent-docs/` to `spec-docs/` across every skill, agent, eval, diagram, the README, the glossary and the validator; move this repository's own documents (work in progress included); no detection or migration in developer projects, README upgrade note; version 4.2.0 → [spec](features/rename-docs-root/spec.md) | owner request, work 001 ([spec §1](features/rename-docs-root/spec.md#1-context)) | XS | shipped |
| 8 | Bug flow — `fix` becomes the whole bug flow in one session (reproduce, diagnose, red, fix, independent review, verify, ship) with one resumable bug record on disk; works with or without a linked feature; the `bug` flow no longer uses `review`; the rules `fix` and `task` share are written once → [spec](features/bug-flow/spec.md) | owner request, work 002 ([spec §1](features/bug-flow/spec.md#1-context)) | S | shipped |

## Not yet specified

| Area | What we'd have to learn | Blocks | How it gets sharpened |
|---|---|:---:|---|
| Per-flow adaptation | Which existing skills should behave differently per flow, and how — none is named yet | 5 | Owner lists concrete adaptations once step 1 has run on real work; each becomes a spec item |
| `resume` command | How unfinished work is listed and picked, and how finished work is reopened for changes or bugs from its work folder and work log | 6 | Short grilling with the owner after step 1 ships, reading real work logs |
| Spike flow shape | What a spike produces (findings doc? throwaway code? an ADR draft?), what "done" and "reviewed" mean without shipped code, and how its result feeds the next flow | 4 | Short grilling with the owner on two past spikes, then a recon pass against the task flow |

## Out of scope

- Lowering the feature flow's mandatory floor — not part of steps 1–4; any per-flow lightening of existing skills belongs to step 5 (`spec-docs/idea-brief.md` §5, as narrowed by the owner correction in [spec §1](features/start/spec.md#1-context)).
- Implementation design (skill layout, log format, classification heuristic) — belongs to each step's spec/design.

## Open decisions

| # | Question | Type | Owner | Blocks |
|---|---|:---:|:---:|:---:|
| D4 | Does a skill named `sdd-one` make bare `/sdd-one` work in a real Claude Code install, and is there any equivalent in Copilot CLI? | prototype | human | — |
| D5 | How long does one ordinary task take through today's `quick` route, so the task flow's saving can be measured? | task | human | — |

## Decisions so far

- One entry skill `start`, invoked with no args or a free-text description → [`spec-docs/idea-brief.md` §7](idea-brief.md#7-recommendation)
- Seven v1 work types: four route to existing skills unchanged, task / refactor / spike are new flows → [`spec-docs/idea-brief.md` §7](idea-brief.md#7-recommendation)
- Hybrid orchestration: short flows run end-to-end in one session, long flows keep per-stage handoffs; quality first even for small tasks → [`spec-docs/idea-brief.md` §7](idea-brief.md#7-recommendation)
- Every task writes an on-disk handover record, even XS → [`spec-docs/idea-brief.md` §7](idea-brief.md#7-recommendation)
- Progress log is source of truth only in the new flows; it mirrors, never writes, existing trackers → [`spec-docs/idea-brief.md` §7](idea-brief.md#7-recommendation)
- Each flow step documents its own flow in the README's "how to use" content — no separate docs step → owner answer, this roadmap session
- D3 resolved: `start` proposes one work type with a one-line reason, asks one question when two fit equally, the developer can override; re-route = run `start` again → [spec §1](features/start/spec.md#1-context)
- Reversal of brief §5 / the §7 rejected "flow mode": existing skills become flow-aware (read + record only); every piece of work gets a work folder with a work plan and a work log; adaptation deferred to step 5 → [spec §1](features/start/spec.md#1-context)
- The pipeline document root becomes `agent-docs/` in its own step, shipped before step 1's implement → [ADR-0006](features/start/adr/0006-move-the-document-root-to-agent-docs-in-its-own-step.md)
- Claude Code docs: a plugin skill is also invokable by its bare name unless another command claims it → [code.claude.com/docs/en/skills](https://code.claude.com/docs/en/skills) (confirmation tracked as D4)
- `1.0.0` is released once all seven work types have their own released flow (steps 2–4 still to come; steps 5 and 6 don't block it); until then versions stay on `0.x`, restarted at `0.1.0` → owner decision, 2026-12-22
- D1 resolved for the task flow: the `task` skill starts its agents itself and chains no skills; on a host without sub-agents it stops before review and hands over to a fresh session → [spec §1](features/task-flow/spec.md#1-context), [R6](features/task-flow/spec.md#r6-hosts-and-run-modes)
- D2 resolved: the `task` skill links to `implement`'s test-loop and command-detection references instead of copying them → [spec §1](features/task-flow/spec.md#1-context)
- Every available flow starts by the name of its work type, `/sdd-one:<work type>`, in every release and on every host; steps 3 and 4 add `refactor` and `spike` when their flows ship → owner decision, 2026-12-25; rule in [`CONTRIBUTING.md`](../CONTRIBUTING.md#every-flow-starts-by-its-name)
- `fix` is extended into the whole bug flow, with a review that is never skipped; for `fix` only, this replaces "existing skills unchanged" from brief §5 → [spec §1](features/bug-flow/spec.md#1-context)
- Refactor flow shape settled: a skill of its own; the limit is the need for design and at most 5 parts, not a number of files → [spec §4.1](features/refactor-flow/spec.md#41-rules)

## Dependency graph

```mermaid
flowchart LR
  s0["0 · Move to agent-docs/"] -->|start's SAD writes every path under agent-docs/, per ADR-0006| s1
  s1["1 · Start entry point"] -->|task flow starts from start's approved-plan handover| s2["2 · Task flow"]
  s2 -->|reuses task record + work log| s3["3 · Refactor flow"]
  s2 -->|reuses task record + work log| s4["4 · Spike flow (fog)"]
  s1 -->|adapts the flow-aware skills step 1 introduces| s5["5 · Per-flow adaptation (fog)"]
  s1 -->|reads work folders + work logs| s6["6 · resume command (fog)"]
  s2 -->|reuses the task flow's run rules| s8["8 · Bug flow"]
```

## Execution path

Zones are a first cut: there is no `spec-docs/architecture-map.md`. Every step that adds a skill also
bumps the validated "N atomic" skill count in `README.md` and the four plugin manifests
(`scripts/validate_plugin.py:276`) — a one-line conflict if two such lanes ever run in parallel.

| Wave | Steps | Zone per step (why parallel-safe) | Unlocks |
|:---:|---|---|---|
| 1 | 0 | 0: every zone — `skills/`, `agents/`, `evals/`, `scripts/`, `README.md`, `docs/` → `agent-docs/` (runs alone: touches everything) | 1 |
| 2 | 1 | 1: `skills/start/` (new) + the existing skills on the epic / feature / bug / new-project flows and `interview` (read + record) + `skills/_shared/` + `evals/` + `README.md` | 2, 5, 6 |
| 3 | 2 | 2: `skills/task/` (new) + `skills/start/` routing entry + `skills/_shared/` + `evals/` + `README.md` | 3, 4 (after their recon) |
| 4 | 8 | 8: `skills/fix/` + the run rules shared with `skills/task/` + the bug parts of `skills/_shared/` and `skills/start/` + `evals/` + `README.md` | — |
| 5 | 3 | 3: `skills/refactor/` (new) + `skills/start/` routing + `skills/_shared/` (run rules, flows) + `scripts/validate_plugin.py` + `evals/` + `README.md` + `assets/` | — |

## Shipped

| Step | Shipped | Link |
|---|---|---|
| 0 · Move pipeline documents to `agent-docs/` | 2026-12-16 | [changelog](features/agent-docs-root/changelog.md) |
| 7 · Rename the document root to `spec-docs/` | 2026-12-20 | [PR #13](https://github.com/ansimov-work/sdd-one/pull/13) |
| 2 · Task flow | 2026-12-24 | [changelog](features/task-flow/changelog.md) |
| 8 · Bug flow | 2026-12-25 | [changelog](features/bug-flow/changelog.md) |
