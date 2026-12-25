# Flows — the catalogue of work types and their stages

> **Reference-only.** Not a skill. The one place that says which work types exist, which flows are
> available, and what each flow's stages, phases, first and terminal stage are. `start` reads it to
> build a plan, `work.md` reads it to match a run to a work, and the README's work-type table must
> equal the one below. Change a flow here and nowhere else.

Stage order and optional stages follow [`handoff.md`](./handoff.md) §Canonical sequence and
[`size-matrix.md`](./size-matrix.md) §The N/A conditions. Commands are shown in Claude Code form;
print them in the running host's form ([`tool-adapters.md`](./tool-adapters.md)).

## Work types

| # | Work type | What it is for | Availability |
|---|---|---|---|
| 1 | epic | a large goal to break down into ordered steps before building any of them | available |
| 2 | feature | new or changed behaviour that needs its own spec and acceptance criteria | available |
| 3 | bug | something that already exists behaves wrongly and has to be fixed | available |
| 4 | new-project | an empty repository that needs its stack, foundation and skeleton | available |
| 5 | task | a small, well-understood change that adds no new behaviour to specify | available |
| 6 | refactor | restructuring code while its behaviour stays the same | not yet available — offers the feature flow |
| 7 | spike | a time-boxed investigation that answers a question before anything is built | not yet available — offers interview |

## Menu

Always all seven rows, in this order and numbering:

```
1. epic — a large goal to break down into ordered steps before building any of them
2. feature — new or changed behaviour that needs its own spec and acceptance criteria
3. bug — something that already exists behaves wrongly and has to be fixed
4. new-project — an empty repository that needs its stack, foundation and skeleton
5. task — a small, well-understood change that adds no new behaviour to specify
6. refactor — restructuring code while its behaviour stays the same (not yet available — offers the feature flow)
7. spike — a time-boxed investigation that answers a question before anything is built (not yet available — offers interview)
```

## Flow followed by each work type

The work plan records `type` (what the developer chose) and `flow` (what is actually followed).

| Work type | `flow` | Nearest-flow offer |
|---|---|---|
| epic | `epic` | — |
| feature | `feature` | — |
| bug | `bug` | — |
| new-project | `new-project` | — |
| task | `task` | — |
| refactor | `feature` | the feature flow, `quick` route recommended |
| spike | `interview` | `interview` as a one-step flow |

The `quick` route is a recommendation, never a promise: the feature flow confirms its own route.

## Flow names

A flow also starts by the name of its work type. A flow name is a short skill that follows another one and
adds nothing. It has the same `model`, `effort` and `agents` as the skill it follows.

| Flow name | Follows | What happens |
|---|---|---|
| `epic` | `start` | the plan, with the type already picked |
| `feature` | `start` | the plan, with the type already picked |
| `bug` | `fix` | the fix runs at once, without a plan |
| `new-project` | `start` | the plan, with the type already picked |

`task` needs no row: its only stage already has the name of the type. A type gets a flow name when its own
flow becomes available, so `refactor` and `spike` have none. Flow names are not stages: they are never in a
flow's **Stages**, a work plan or a work log.

## Flows

Every phase is one line of a work plan. The **first stage** takes the description from the plan. The
work is finished when the **terminal stage** records.

### `epic` flow

- **Stages:** `roadmap`
- **Phases:**
  - Roadmap: roadmap
- **First stage:** `roadmap`
- **Terminal stage:** `roadmap` (one-step flow)
- **First command:** `/sdd-one:roadmap`

### `feature` flow

- **Stages:** `specify` → `clarify` (optional) → `ux-flows` (optional) → `design` → `sequences` (optional) → `data-model` (optional) → `api` (optional) → `screens` (optional) → `tasks` → `plan-tests` (optional) → `implement` → `review` → `ship`
- **Phases:**
  - Spec: specify, clarify
  - Design: ux-flows, design, sequences, data-model, api, screens
  - Build: tasks, plan-tests, implement
  - Release: review, ship
- **First stage:** `specify`
- **Terminal stage:** `ship`
- **First command:** `/sdd-one:specify <short-name>`

`glossary` in `clarify`'s handoff is a utility, not a stage: the stage after `clarify` is `ux-flows`.

### `bug` flow

- **Stages:** `fix`
- **Phases:**
  - Fix: fix
- **First stage:** `fix`
- **Terminal stage:** `fix` (one-step flow)
- **First command:** `/sdd-one:fix <linked_feature>`, or `/sdd-one:fix` when the linked feature is `none`

A plan written by an earlier version may name a second phase. It stays valid and is not rewritten: the
stages above decide.

### `new-project` flow

- **Stages:** `survey` → `scaffold`
- **Phases:**
  - Foundation: survey, scaffold
- **First stage:** `survey`
- **Terminal stage:** `scaffold` — the `specify` it suggests next starts a new work
- **First command:** `/sdd-one:survey`

### `task` flow

- **Stages:** `task`
- **Phases:**
  - Task: task
- **First stage:** `task`
- **Terminal stage:** `task` (one-step flow)
- **First command:** `/sdd-one:task <short-name>`

### `interview` flow

- **Stages:** `interview`
- **Phases:**
  - Interview: interview
- **First stage:** `interview`
- **Terminal stage:** `interview` (one-step flow)
- **First command:** `/sdd-one:interview <short-name>`

## Stage → flows index

A run can belong to a work only if the skill is listed here under the work plan's `flow`.

| Skill | Flows |
|---|---|
| `interview` | `interview` |
| `roadmap` | `epic` |
| `survey` | `new-project` |
| `scaffold` | `new-project` |
| `specify` | `feature` |
| `clarify` | `feature` |
| `ux-flows` | `feature` |
| `design` | `feature` |
| `sequences` | `feature` |
| `data-model` | `feature` |
| `api` | `feature` |
| `screens` | `feature` |
| `tasks` | `feature` |
| `plan-tests` | `feature` |
| `implement` | `feature` |
| `review` | `feature` |
| `ship` | `feature` |
| `fix` | `bug` |
| `task` | `task` |

The utilities `config`, `classify-size`, `glossary`, `decide-adr` and `design-system` are in no flow
and record nothing of their own.
