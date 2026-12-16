---
id: T13
title: "Move this repository's pipeline documents to agent-docs/ by hand and verify every link"
layer: "docs"
deps: ["T11", "T12"]
blocks: []
acs: ["AC-09"]
files_hint: ["agent-docs/roadmap.md", "agent-docs/idea-brief.md", "agent-docs/features/", "agent-docs/"]
owner: "ansimov-work"
estimate: "S"
context_budget: "S"
status: "done"
step: "COMMIT"
---

# T13 — Move this repository's own pipeline documents

> **Scope change (ADR-0005):** delivered: Move this repository's pipeline documents to agent-docs/ by hand and verify every link. The text below is the original plan.

## Place in the sequence

- **Blocked by:** T11 — validator check (the whole plugin is on the new root), T12 — glossary terms · **Blocks:** — · **Wave:** 6, **always last**.
- **Lane:** own lane. This task moves `agent-docs/features/agent-docs-root/tasks.json` and `tracker.md` themselves: after it, the tracker for this feature lives at `agent-docs/features/agent-docs-root/tasks/tracker.md`.

## Why (user story)

> **As a** plugin maintainer
> **I want** sdd-one's own pipeline documents moved to the new document root with every link between them still working
> **So that** the repository follows the layout it prescribes and the `start` feature can build on it
>
> — `spec.md §4, US-06, verbatim` · full text: [spec.md](../spec.md)

This task runs the migration shipped by T1–T2 on sdd-one itself and checks that the result meets AC-09.

## Inlined context

> **This repository moves by running the real migration** (dogfood): the last implement task runs a stage on this repo after the contract exists, which also exercises AC-01b on the untracked `agent-docs/copilot-integration-handoff.md`.
>
> — `sad.md §4, inline tactical decisions, verbatim` · full text: [sad.md](../sad.md)

> | Dogfooding this repo: the untracked `agent-docs/copilot-integration-handoff.md` triggers the AC-01b warning | Low | Acknowledge it in the migration run, or decide before implement whether it belongs to the repository | ansimov-work |
> | Dogfooding this repo: plain-text mentions in historical documents (e.g. the `start` SAD's "today `agent-docs/roadmap.md`") are rewritten to the new root and read oddly | Low | Accept; the rewrite rule is the one shipped to developers, and the meaning is unchanged | ansimov-work |
>
> — `sad.md §11, two risk rows, verbatim` · full text: [sad.md](../sad.md)

> **Pipeline documents left under the old document root in this repository** — baseline: every one (roadmap, idea brief, 2 feature folders), target: 0 when the step ships.
>
> — `spec.md §7, KPI, verbatim` · full text: [spec.md](../spec.md)

Owner decision at breakdown (2026-12-15): `agent-docs/copilot-integration-handoff.md` stays; acknowledge it through AC-01b so it is recorded in `kept-in-place.md`.

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-09 — happy path

> **Given** this step has been implemented in the sdd-one repository
> **When** a plugin maintainer looks for pipeline documents and checks the links between them
> **Then** the roadmap, idea brief and every feature folder are under the new document root, none remain under the old document root, and every link between them resolves
>
> — `spec.md §5, AC-09, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] From this checkout, in an interactive session: `claude --plugin-dir .`, run a cheap writing stage (e.g. `/sdd-one:classify-size agent-docs-root`) so the entry check fires.
- [ ] Confirm the offer; acknowledge `agent-docs/copilot-integration-handoff.md` (AC-01b).
- [ ] Check `git status --porcelain`: moved tracked files are `R`, `kept-in-place.md` is added, no commit was made by the stage.
- [ ] Link check over `agent-docs/`: every relative `*.md` link resolves (one-off script or the T9 protocol's command); links to `README.md` / `CONTEXT.md` / `skills/` still resolve from the new depth.
- [ ] `ls docs` is empty or absent; `python3 scripts/validate_plugin.py` passes.
- [ ] Commit the moves together with `kept-in-place.md` and the stage's own output; from here, `implement` writes this feature's status to `agent-docs/features/agent-docs-root/`.

## Edge cases

| Case | Behaviour |
|---|---|
| Installed plugin (3.1.0 cache) used instead of this checkout | Wrong — it looks under `docs/`; always run with `--plugin-dir .` |
| Links from `agent-docs/features/start/` tasks to `../../../../skills/…` | Same depth after the move — must still resolve |
| `start` docs already naming `agent-docs/` paths | Unchanged by the rewrite; they now resolve |
| Historical «today `agent-docs/roadmap.md`» wording | Rewritten; accepted (SAD §11) |

## Definition of Done

- [ ] No pipeline document under `docs/`; roadmap, idea brief, `features/start/`, `features/agent-docs-root/` under `agent-docs/`; link check reports 0 broken.
- [ ] The move is committed as renames (`git log --stat -M` shows `=>` entries).
- [ ] every Hard Rule inlined above still holds
