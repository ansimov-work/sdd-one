---
status: Superseded
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XS"
ticket: "roadmap step 0 — move pipeline documents to agent-docs/"
---

# 0001 — Detect the old document root at every stage's entry through one shared contract

- **Status:** Superseded by [[0005-no-migration-existing-projects-move-their-documents-by-hand]]
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

Every stage that reads or writes pipeline documents must notice an old-layout project before doing
its own work, and offer the migration (spec AC-02). The owner fixed that detection runs inside every
stage, not in a separate command (spec §1). That is 22 of the 23 skills (`config` touches no pipeline
document), running on five hosts, in a plugin that ships Markdown only (SAD §2). The question is where
the detection, recognition, offer and move logic lives so that 22 skills behave identically.

## Decision drivers

- One behaviour on all five hosts (spec §6 "Host coverage").
- Detection adds at most 1 s to a stage start on a project with ≤ 500 pipeline documents (spec §6).
- The plugin convention: cross-skill rules live once in `skills/_shared/` with a one-line pointer per skill (SAD §2 Conventions; `start` ADR-0003 chose the same shape).
- Only `skills/` and `agents/` are distributed to hosts; `scripts/` stays maintainer-side (SAD §2 Technical).

## Considered options

1. **One shared Markdown contract the model follows**: `skills/_shared/document-root.md`, with a one-line entry pointer in each of the 22 skills, run before the skill's own gate.
2. **A helper script shipped under `skills/_shared/`**: a shell script (plus a `.cmd` twin for Windows) that the model runs to detect, plan and move files, with each skill's pointer telling the model to call it.

## Decision outcome

**Chosen:** Option 1. It keeps the plugin Markdown only and identical on every host. It reuses the existing pointer convention, and the host's model already has file and git tools. A script would need two implementations (POSIX and Windows), its own non-interactive guard per host, and a distribution change, all for a check that runs once per stage start.

## Consequences

**Positive**
- One place to change detection, recognition, the offer wording and the move protocol; 22 skills change by one line each.
- No new runtime, so no new install or permission surface on any host.

**Negative**
- The model interprets the contract, so drift between hosts is possible; the per-host eval run (SAD §10 QG-3) is the guard.
- Moves are a sequence of model tool calls, not one deterministic program; ADR-0004 makes every step safe to repeat.

**Neutral**
- If the contract proves unreliable on a host, a helper script can later replace the move step behind the same pointer.

## Links

- Spec: [[../spec.md]] §1, US-02, AC-02
- SAD: [[../sad.md]] §4, §5
- Related ADR: [[0002-recognize-pipeline-documents-by-location-and-template-signature]], [[0004-preflight-rewrite-then-move-so-a-rerun-finishes-an-interrupted-migration]]
