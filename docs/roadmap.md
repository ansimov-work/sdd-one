---
status: living
updated_at: "2026-12-14"
---

# Roadmap — sdd-one

> **A decomposition, not a promise.** The overall idea broken into incremental steps: what each
> step is, where it comes from, how big it is — or that nobody has looked at it yet — and in which
> order, and parallel lanes, we walk them. **No dates** (except shipped history), **no scores** —
> order is the prioritization. The *solution* for any step lives in its `docs/features/<slug>/`
> spec, not here.

## Destination

A developer runs `/sdd-one:start`, describes any piece of work, approves a short plan for the flow it proposes, and gets tested, independently reviewed results without walking the spec → design → tasks ceremony where the work type doesn't need it.

## Steps

| # | Step | Source | Size | Status |
|---|---|---|:---:|---|
| 1 | Start entry point — describe work (or be asked), get one of seven flows proposed with one-liners, approve a short plain-language plan; epic / feature / bug / new project hand off to `roadmap` / `specify` / `fix` / `survey`+`scaffold` with the first command; README "how to use" section for `start` | `docs/idea-brief.md` §7 Recommendation | S | idea |
| 2 | Task flow — an approved task becomes an on-disk task record, then clean-context test-writing, implementation and independent review in one session, with a short human-readable progress log as this flow's state; `start` routes "task" to it; README section for the flow | `docs/idea-brief.md` §7 Recommendation | M | idea |
| 3 | Refactor flow → see [Not yet specified](#not-yet-specified) | `docs/idea-brief.md` §7 Recommendation | fog | idea |
| 4 | Spike flow → see [Not yet specified](#not-yet-specified) | `docs/idea-brief.md` §7 Recommendation | fog | idea |

## Not yet specified

| Area | What we'd have to learn | Blocks | How it gets sharpened |
|---|---|:---:|---|
| Refactor flow shape | What a refactor run does that a task run doesn't (e.g. behaviour-pinning tests first, "no behaviour change" as the review bar), and where "small refactor" (one session) ends and a feature-sized refactor begins | 3 | Recon pass once the task flow exists: walk one real refactor through it and list what was missing |
| Spike flow shape | What a spike produces (findings doc? throwaway code? an ADR draft?), what "done" and "reviewed" mean without shipped code, and how its result feeds the next flow | 4 | Short grilling with the owner on two past spikes, then a recon pass against the task flow |

## Out of scope

- Changing the contracts of existing skills (`specify`, `design`, `tasks`, `implement`, `review`, `fix`, `roadmap`, `survey`, `scaffold`) — owner decision: new flows get new skills instead (`docs/idea-brief.md` §5).
- Lowering the feature flow's mandatory floor — follows from the line above (`docs/idea-brief.md` §5).
- Implementation design (skill layout, log format, classification heuristic) — belongs to each step's spec/design.

## Open decisions

| # | Question | Type | Owner | Blocks |
|---|---|:---:|:---:|:---:|
| D1 | Can the lead session chain skills in one session on each supported host, and what "in-flow" handoff replaces the mandatory `/clear` + next-command block mid-flow? | prototype | human | 2 |
| D2 | Do the new lightweight task-flow skills share references (`skills/_shared/`) with `implement` / `review`, or stay separate and accept drift between two quality bars? | grilling | human | 2 |
| D3 | Which signals does `start` use to propose a work type, and what is the re-route path when the proposal is wrong (e.g. a feature run as a task)? | grilling | human | 1 |
| D4 | Does a skill named `sdd-one` make bare `/sdd-one` work in a real Claude Code install, and is there any equivalent in Copilot CLI? | prototype | human | — |
| D5 | How long does one ordinary task take through today's `quick` route, so the task flow's saving can be measured? | task | human | — |

## Decisions so far

- One entry skill `start`, invoked with no args or a free-text description → [`docs/idea-brief.md` §7](idea-brief.md#7-recommendation)
- Seven v1 work types: four route to existing skills unchanged, task / refactor / spike are new flows → [`docs/idea-brief.md` §7](idea-brief.md#7-recommendation)
- Hybrid orchestration: short flows run end-to-end in one session, long flows keep per-stage handoffs; quality first even for small tasks → [`docs/idea-brief.md` §7](idea-brief.md#7-recommendation)
- Every task writes an on-disk handover record, even XS → [`docs/idea-brief.md` §7](idea-brief.md#7-recommendation)
- Progress log is source of truth only in the new flows; it mirrors, never writes, existing trackers → [`docs/idea-brief.md` §7](idea-brief.md#7-recommendation)
- Each flow step documents its own flow in the README's "how to use" content — no separate docs step → owner answer, this roadmap session
- Claude Code docs: a plugin skill is also invokable by its bare name unless another command claims it → [code.claude.com/docs/en/skills](https://code.claude.com/docs/en/skills) (confirmation tracked as D4)

## Dependency graph

```mermaid
flowchart LR
  s1["1 · Start entry point"] -->|task flow starts from start's approved-plan handover| s2["2 · Task flow"]
  s2 -->|reuses task record + progress log| s3["3 · Refactor flow (fog)"]
  s2 -->|reuses task record + progress log| s4["4 · Spike flow (fog)"]
```

## Execution path

Zones are a first cut: there is no `docs/architecture-map.md`. Every step that adds a skill also
bumps the validated "N atomic" skill count in `README.md` and the four plugin manifests
(`scripts/validate_plugin.py:276`) — a one-line conflict if two such lanes ever run in parallel.

| Wave | Steps | Zone per step (why parallel-safe) | Unlocks |
|:---:|---|---|---|
| 1 | 1 | 1: `skills/start/` (new) + `README.md` | 2 |
| 2 | 2 | 2: `skills/task-*/` (new) + `skills/start/` routing entry + `README.md` | 3, 4 (after their recon) |

## Shipped

| Step | Shipped | Link |
|---|---|---|
| — | — | — |
