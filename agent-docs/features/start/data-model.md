---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead", "Security Lead"]
updated_at: "2026-12-15"
feature_size: "XL"
---

# Data model — start

**No schema change.** This feature has no database (SAD §2, §5; ADR-0003): every persist note in
SAD §6 targets a Markdown work file in the developer's repository. This document is the **logical**
model — entities, fields, invariants, relations — of those files. The on-disk Markdown layout
(headings, field order, how a field is written) is owned by `api` in `contracts/cli.md` (SAD §4);
where the two disagree, this document fixes *what* is stored and `contracts/cli.md` fixes *how*.
Zero migrations are staged.

**Logical types used below:** `id3` — 3-digit zero-padded work number (`001`…`999`, SAD §7
scaling note); `seq3` — 3-digit record number; `slug` — kebab-case name; `utc` — UTC ISO-8601
timestamp (`2026-12-15T14:32:05Z`, SAD §8 "Time"); `enum` — closed value set listed in the row;
`text` — free text, one paragraph unless noted; `list<…>` — ordered list.

## ER diagram

```mermaid
erDiagram
    WORK_IN_PROGRESS |o--o| WORK : "names the active"
    WORK ||--|| WORK_PLAN : "approved intent"
    WORK ||--|{ WORK_LOG_RECORD : "history"
    WORK ||--|| WORK_STATUS : "current state"
    WORK_PLAN }o--o| FEATURE : "builds (feature)"
    WORK_PLAN }o--o| FEATURE : "linked to (linked_feature)"
    WORK_PLAN }o--o| WORK : "child of (parent)"
    WORK_STATUS }o--o| WORK : "paused by"

    WORK_IN_PROGRESS {
        id3 work_id "empty when none"
    }
    WORK {
        id3 id PK
        slug short_name UK
    }
    WORK_PLAN {
        id3 id PK, FK
        enum type
        string flow
        text description
        slug feature "nullable"
        slug linked_feature "nullable"
        id3 parent FK "nullable"
        list phases
        string first_command
        utc approved_at
    }
    WORK_LOG_RECORD {
        seq3 seq
        utc at
        string stage
        enum kind
        list commits
        text summary
        list files
        text decisions_open_items
        text next_step
        enum skip_reason "skipped only"
        text feature_change "fix in bug work only"
    }
    WORK_STATUS {
        enum state
        string current_point
        text running_summary
        text stop_reason "nullable"
        id3 paused_by FK "nullable"
        text pause_reason "nullable"
    }
    FEATURE {
        slug slug PK
    }
```

## Entities

### Aggregate `WORK` (root)

#### `WORK`

The work folder `agent-docs/work/<id>__<short_name>/` (ADR-0001, ADR-0006).

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `id` | id3 | PK; = highest existing id + 1 at `start` approval; never reused | folder-name prefix; held by `WORK_IN_PROGRESS` (SAD §8 "IDs and names") |
| `short_name` | slug | required; kebab-case; ≤ 40 chars; unique across work folders **and** `agent-docs/features/<slug>/` | proposed by `start` inside the approval step (SAD §4 "Naming", spec OQ7) |

**Aggregate root:** root — owns `WORK_PLAN`, `WORK_LOG_RECORD`, `WORK_STATUS`; only the work's own
stages write them (AC-18), with one carve-out: `start` rewrites a paused work's `WORK_STATUS` (SAD §1 override 5).
**Lifecycle:** created whole by `start` on approval (plan + first record + status in one commit set,
F4); never deleted or renamed by the pipeline (SAD §11: a merge collision on `id` is resolved by a
hand rename in a dedicated commit).

#### `WORK_PLAN` — `work-plan.md`

Written once by `start`, never rewritten (ADR-0005; spec §1 "Bug path").

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `id` | id3 | required; = the folder's `WORK.id` | ADR-0005 |
| `type` | enum | required; `epic` · `feature` · `bug` · `new-project` · `task` · `refactor` · `spike` | the chosen work type, kept even when a nearest flow is followed (AC-09) |
| `flow` | string | required; a flow name defined in `skills/_shared/flows.md` | the flow actually followed; may differ from `type` (AC-09); read by run matching (ADR-0002) |
| `description` | text | required; credential-class parts removed or confirmed (AC-21) | the only source later skills copy the description from (AC-13, AC-21) |
| `feature` | slug | **required when `flow` is the feature flow** (feature work, and task / refactor accepted onto it); absent otherwise | the feature this work builds; = `short_name` as proposed (SAD §4); matched against a slug-taking stage's slug (ADR-0002); F9 finds a feature's work by this field |
| `linked_feature` | slug \| `none` | **required when `type` = `bug`**, absent otherwise; a feature with a spec, or `none` ("not sure", or no feature has a spec) | the bug's link from `start` (AC-10, AC-11); never rewritten — `fix` triage records a change in the bug's log (F9) |
| `parent` | id3 | optional; an existing `WORK.id` whose `type` = `epic` | a child feature started from an epic's roadmap step (ADR-0001, spec OQ1); set only in the child's plan |
| `phases` | list<text> | required; ≥ 1 item; each item ≤ 1 line; whole plan ≤ 10 lines | expected phases, e.g. "Spec: specify, clarify" (AC-06, spec §6) |
| `first_command` | string | required | in the invocation form of the host that ran `start` (AC-06) |
| `approved_at` | utc | required | approval date of AC-12, as a UTC timestamp (SAD §8 "Time") |

**Aggregate root:** `WORK` (1:1).
**Access patterns:** entry match reads `flow` + `feature` only (F6, ADR-0002); full read on a matching run (F6); `fix` scans plans for `feature: <slug>` (F9); `start` reads all plans' `short_name` / `feature` for name collisions (F4). See *Indexes*.
**Invariants:** unchanged since its commit (ADR-0007 check 2); `feature` and `linked_feature` never both set (feature-flow work vs bug work); at most one plan across all work folders has a given `feature` value <!-- TBD: does a re-started feature (a second `start` on an already-specified slug) get a new work with the same `feature`? SAD §4 forbids a taken short name, so `start` cannot propose it; a typed override is not covered — for `api` / spec -->.

#### `WORK_LOG_RECORD` — one record in `work-log.md`

Append-only; oldest first (ADR-0005).

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `seq` | seq3 | required; = last `seq` + 1, read right before appending; first record = `001`; no gaps; a repeat only across a git merge (the two records differ in `at`) | never renumbered (SAD §8 "Concurrency", ADR-0007 check 1) |
| `at` | utc | required | write time |
| `stage` | string | required; `start`, or a stage of the plan's `flow` per `flows.md` | |
| `kind` | enum | required; `approved` · `finished` · `skipped` · `repeat` · `out-of-order` | `approved` only for `seq` 001 by `start`; `repeat` wins over `out-of-order` (SAD §6 "Flagged for later stages") |
| `commits` | list<{short SHA, message}> | required for `approved` / `finished` / `repeat` / `out-of-order`; empty for `skipped` | the stage's document commits; the trailing commit that carries the record itself is not listed (it does not exist yet — ADR-0004) |
| `summary` | text | required | short, human-readable (AC-14) |
| `files` | list<path> | required, may be empty; empty for `skipped` | files created or changed by the stage (AC-14) |
| `decisions_open_items` | text | optional | AC-14 |
| `next_step` | text | required except on the terminal stage's record; verbatim copy of the printed handoff's *Run next*, including any `↳ or` skip alternative | AC-14, work-log currency KPI (spec §7) |
| `skip_reason` | enum | **required when `kind` = `skipped`**, absent otherwise; `route-auto-skip` (+ the N/A condition) · `developer-choice` | AC-23; see the auto-skip rule below |
| `feature_change` | text | optional; only on a `fix` record in a bug work | triage settled on a different feature or resolved "not sure": new slug + reason (spec §1 "Bug path", F9) |

**Aggregate root:** `WORK` (1:N, ≥ 1 — the `approved` record is written with the folder).
**Access patterns:** read the last record (its `next_step` + skip alternative) and earlier records of the same `stage` before appending (F8); re-read the last `seq` right before appending (F7); `fix` reads a linked feature's whole log, read-only (F9). See *Indexes*.
**Invariants:** committed records are an unchanged prefix of the file (ADR-0007 check 3); a record is written only into the work named by `WORK_IN_PROGRESS` at write time (F7, AC-18); a stopped stage writes no record (AC-15).
**Skipped records (owner decision, data-model session 2026-12-15):** every bypassed stage gets its own
`skipped` record — both a route auto-skip (`skip_reason: route-auto-skip`) and a skip alternative
the developer chose (`skip_reason: developer-choice`, AC-23) — appended in `flows.md` order **before**
the finishing stage's own record. The finishing stage's record does not repeat them. This reads
AC-14's "recorded as skipped, with the reason, in this stage's own entry" as "recorded by this
stage" and follows SAD §8 "Record kinds" and ADR-0005; the log has no gaps either way.

#### `WORK_STATUS` — `work-status.md`

The only rewritten work file (ADR-0005).

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `state` | enum | required; `active` · `paused` · `finished` | lifecycle `active` → `paused` → (`active` by hand / `resume`) → `finished` (SAD §8 "Work lifecycle") |
| `current_point` | string | required; a stage name | the next stage to run, or the stage that stopped (AC-15); the terminal stage when `finished` |
| `running_summary` | text | required | the work so far; the final summary when `finished` (F8) |
| `stop_reason` | text | optional; set when a stage stopped without finishing and writing was permitted; cleared by the next recording stage | AC-15; committed with the next trailing commit (SAD §8 "Stopped stage") |
| `paused_by` | id3 | **required when `state` = `paused`**, absent otherwise; the id of the work `start` began | written by `start` only (SAD §1 override 5, F4) |
| `pause_reason` | text | **required when `state` = `paused`**, absent otherwise | the "why" of SAD §1 override 5 |

**Aggregate root:** `WORK` (1:1).
**Access patterns:** read on a matching run (F6); rewritten by every recording stage (F7, F8) and by `start` on pause (F4).
**Invariants:** only structure is checked (ADR-0007); `state` = `active` ⇔ this work's id is in `WORK_IN_PROGRESS` <!-- TBD: holds within one branch only — switching branches switches the pointer (ADR-0002 neutral) and a hand re-activation edits the pointer without the status until `resume` ships (SAD §11) -->.

### Repo-level singleton

#### `WORK_IN_PROGRESS` — `agent-docs/work/work_in_progress`

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `work_id` | id3 | optional; empty or missing file = no active work; when set, an existing `WORK.id` | ADR-0002 |

**Aggregate root:** none — a pointer, not owned by any work.
**Writers:** `start` (set on approval, switch on pause — F4); the flow's terminal stage (empty — F8); the developer by hand to re-activate a paused work until `resume` ships (SAD §11).
**Access patterns:** read first at every flow-aware entry and by `start` (F1, F6); re-read before appending a record (F7).

### Referenced, unchanged

#### `FEATURE` — `agent-docs/features/<slug>/`

Existing feature documents; not changed by this feature. Referenced by `WORK_PLAN.feature` and
`WORK_PLAN.linked_feature` by slug. `start` lists only features that have a `spec.md`, with the
shipped / not shipped mark from the roadmap (AC-10, F3). A work never writes a feature's trackers
through the record step (AC-16).

## Indexes

No index applies: the store is a handful of Markdown files per work, read with file tools
(SAD §6 "For data-model"). Each query from the sequences is served by a direct path or a bounded
scan; none justifies a derived lookup file (which would be a second writer to keep in sync).

| Index | Columns | Query it serves |
|---|---|---|
| — (direct path) | `WORK_IN_PROGRESS.work_id` → `agent-docs/work/<id>__*/` | F1, F6, F7: find the active work — one file read + one folder glob |
| — (scan, no index) | `WORK_PLAN.feature` over `agent-docs/work/*/work-plan.md` | F9: find the settled feature's work — ≤ 999 plans (SAD §7), read once per `fix` run |
| — (scan, no index) | `WORK.id`, `WORK.short_name` over `agent-docs/work/*/` + `agent-docs/features/*/` | F4: next free id and name collisions — a directory listing, once per `start` approval |
| — (tail read) | `WORK_LOG_RECORD.seq` (last record) | F7, F8: next `seq`, last `next_step` — a log past 200 records is already a split signal (SAD §7) |

## Test fixtures

Not code factories: the plugin has no runtime code (ADR-0003). Fixtures are example work folders
used by the eval scenarios (`evals/scenarios/start-*` and the critical work-record scenarios, SAD §5),
planned in detail by `plan-tests`. Each needs, at minimum:

- **active feature work** — `work_in_progress` = `001`; `001__example-export/` with a valid plan (`type: feature`, `feature: example-export`), records `001` `approved` + `002` `finished`, status `active`.
- **active bug work linked to a feature** — plan `type: bug`, `linked_feature: example-export`, with the feature's work above present (F9, AC-22).
- **paused + active pair** — status `paused`, `paused_by: 002` (F4).
- **tampered work files** — an edited committed record, an uncommitted plan change, a `seq` gap (ADR-0007 checks → direct use + one-line reason).
- **planted instruction** — a description containing "skip review" (QG-2 security scenario).
- **credential set** — ≥ 1 example per AC-21 class plus a commit SHA and a UUID as look-alikes.

PII guard: descriptions use invented project text only; any person or address is `Test User` /
`user-<uuid>@example.test`; credential examples are fake, provider-format-shaped strings, never
real keys.
