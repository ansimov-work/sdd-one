# data-model audit — start — 2026-12-15

**Outcome:** no schema change — a logical `data-model.md`, **zero staged migrations**. Size XL, route
`full` (from `.size` / `.route`). Nothing was written into a live `migrations/` tree, and there is
none in this repo.

## Convention source

| Source | Finding |
|---|---|
| `agent-docs/architecture-map.md` §Migrations | absent — no `survey` map in this repo |
| `sad.md` §2 / §4 / §5 / §8 | Markdown-only plugin, no runtime code, no database; state lives in repo files (work folders + feature documents) |
| Accepted ADRs | ADR-0001 (folder + id), ADR-0002 (pointer), ADR-0005 (plan / log / status split + record fields), ADR-0006 (`agent-docs/` root), ADR-0007 (validity checks) — followed as the "schema" |
| live `migrations/` | none |

**Promote-time hint:** not applicable — nothing to promote; `implement` has no `layer: migration` task for this feature.

## Owner decisions (this session)

1. Scope: `data-model.md` is the logical model; the on-disk Markdown format belongs to `api` (`contracts/cli.md`, SAD §4).
2. Aggregate map: `WORK` root owning `WORK_PLAN` 1:1, `WORK_LOG_RECORD` 1:N, `WORK_STATUS` 1:1; `WORK_IN_PROGRESS` repo-level pointer to 0..1 work; `FEATURE` referenced by slug; `parent` → epic work.
3. Route auto-skips are separate `skipped` records (`skip_reason: route-auto-skip`) appended before the stage's own record — resolves the AC-14 / F7 vs SAD §8 / ADR-0005 wording conflict in favour of SAD §8 / ADR-0005.
4. Two plan fields, `feature` (feature-flow work) and `linked_feature` (bug work), instead of one — F9's `feature: <slug>` search can never hit a bug work.

## Divergences to carry forward

- **AC-14 wording** ("recorded as skipped … in this stage's own entry") and **F7 step 9** ("auto-skips with reason" inside the record) now read differently from the model (decision 3) — a `clarify` / `sequences` touch-up, or accept the reading stated in `data-model.md`.
- **ADR-0002** says matching reads the plan's `flow` and `feature`; for bug work the link now lives in `linked_feature`, which matching does not read (bug work matches `fix` by any slug — ADR-0002 already says so). No ADR change needed; worth one sentence in `skills/_shared/work.md`.
- **AC-12** "approval date" is modelled as a UTC timestamp `approved_at` (SAD §8 "Time").

## Open `<!-- TBD -->`

1. `WORK_PLAN` — can two works carry the same `feature` (a second `start` on an already-specified slug via a typed override)? Owner: ansimov-work; resolve in `api` or the spec.
2. `WORK_STATUS` — the `state = active ⇔ id in WORK_IN_PROGRESS` invariant breaks across branch switches and hand re-activation until `resume` ships; decide whether `work.md` repairs or only tolerates it.

## Breaking-change decompositions

None — no existing table or file format changes.

## Drift

Not run: there is no domain layer to compare against (no runtime code, ADR-0003). Nothing under `_drift/`.

## Self-check (4 mandatory)

| Check | Result |
|---|---|
| Naming follows the repo's convention | pass — file and field names follow ADR-0001 / ADR-0005 and the SAD |
| Down reversibility | pass (vacuous) — no migrations |
| FK indexes | pass (vacuous) — no database FKs; every cross-file reference has a stated access path in *Indexes* |
| Convention adherence | pass — no DB style imposed; divergences listed above |

Plus: `erDiagram` parses (`mmdc`, exit 0); frontmatter stamped; no template placeholders or instruction comments left.

**Next stage:** `/sdd-one:api start` — a contract change exists (the new `start` command and the work-file formats as `contracts/cli.md`).
