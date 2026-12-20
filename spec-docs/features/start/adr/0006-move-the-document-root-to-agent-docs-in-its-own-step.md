---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XL"
ticket: "roadmap step 1 — start entry point + work folders"
---

# 0006 — Move the pipeline document root to agent-docs/ in its own roadmap step first

- **Status:** Accepted, partly superseded by [agent-docs-root ADR-0005](../../agent-docs-root/adr/0005-no-migration-existing-projects-move-their-documents-by-hand.md) (no migration; projects move documents by hand)
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

The owner decided that the pipeline's document root is renamed from `docs/` to `agent-docs/` for the
whole framework — every skill, agent, README section, eval and validator path. Existing projects that
already used sdd-one hold their specs, roadmap and architecture map under `docs/`; a rename without
migration makes every skill see an "empty" project, which breaks direct use (spec AC-17) for every
existing user. The current `start` spec has no acceptance criterion for that migration.

## Decision drivers

- Owner direction: one root, `agent-docs/`, for all pipeline documents including work folders.
- Direct use unchanged for existing projects (spec Goal 3, AC-17).
- A breaking change needs its own acceptance criteria (migration, old-layout detection, versioning).

## Considered options

1. **Own roadmap step, sequenced before `start`'s implement** — `start`'s SAD assumes `agent-docs/`.
2. **Inside this feature, with a legacy read path** — skills read `docs/` when `agent-docs/` is missing and advise moving.
3. **Inside this feature, hard switch** — existing projects move the folder by hand.

## Decision outcome

**Chosen:** Option 1. A new roadmap step "Move pipeline documents to agent-docs/" is added ahead of
step 1's implementation, with its own spec covering migration of existing projects, detection of the
old layout and the version bump. This SAD writes every path under `agent-docs/`
(`agent-docs/work/…`, `agent-docs/features/<slug>/…`, `agent-docs/roadmap.md`,
`agent-docs/architecture-map.md`); this feature's own documents still sit under `docs/features/start/`
until that step moves them. Options 2 and 3 hide a framework-wide breaking change inside `start`'s
acceptance criteria, which do not test it.

## Consequences

**Positive**
- The breaking change gets its own specification, ACs and evals.
- `start`'s scope stays at the 18 flow-aware skills plus the new skill.

**Negative**
- `start`'s implement is blocked until the rename step ships (SAD §11).
- `agent-docs/roadmap.md` must gain the new step and the dependency edge (`roadmap` follow-up).

**Neutral**
- If the rename step is dropped, only the root prefix in this SAD changes; the work-folder design is unaffected.

## Links

- Spec: [[../spec.md]] §1, AC-17
- SAD: [[../sad.md]] §1 (overrides), §4, §11
- Related ADR: [[0001-keep-work-folders-under-agent-docs-work]]
