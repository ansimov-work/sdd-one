---
id: T7
title: "Move the existing eval scenarios to the new root: fixture docs/ pipeline trees → agent-docs/, prompts, rubrics and evals/README.md"
layer: "tests"
deps: ["T4", "T5", "T6"]
blocks: ["T11"]
acs: ["AC-01"]
files_hint: ["evals/scenarios/api-fastlane-no-datamodel/", "evals/scenarios/api-schema-change-refusal/", "evals/scenarios/clarify-judgment-sonnet/", "evals/scenarios/classify-size/", "evals/scenarios/design-commit-per-document/", "evals/scenarios/design-gate-refusal/", "evals/scenarios/interview-headless-no-writes/", "evals/scenarios/researcher-fact-check-conflict/", "evals/scenarios/roadmap-fog-unsized/", "evals/scenarios/roadmap-same-zone-wave/", "evals/scenarios/specify-brief-reuse/", "evals/scenarios/specify-happy-path/", "evals/scenarios/tasks-compile-coupled-lane/", "evals/scenarios/ux-flows-code-mode/", "evals/README.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "S"
status: "done"
step: "evals: 13/15 pass; specify-happy-path + roadmap-same-zone-wave fail identically on main"
---

# T7 — Move the existing eval scenarios to the new root

## Place in the sequence

- **Blocked by:** T4, T5, T6 — the skills these scenarios run must already write under `agent-docs/`, or the moved fixtures fail · **Blocks:** T11 — validator check · **Wave:** 3, parallel with T10 (T8 shares the README lane).
- **Lane:** shares `evals/README.md` with T8 — serialized (T7 renames paths, T8 appends rows to the scenario table). The scenario folders do not overlap.

## Why (user story)

> **As a** plugin maintainer
> **I want** every skill, agent, eval, the README and the validator to name only the new document root, and the validator to fail on a leftover old-root pipeline path
> **So that** the rename cannot quietly regress in a later change
>
> — `spec.md §4, US-05, verbatim` · full text: [spec.md](../spec.md)

This task moves the existing scenarios (13 with a `fixture/docs/` tree, plus rubric-only mentions) to the layout the renamed skills now expect, so the eval suite keeps proving the old behaviour on the new root.

## Inlined context

> The scan (2026-12-15) finds 339 old-root references in 83 files: skills 275, evals 41, README 11, agents 10, scripts 2. 22 of the 23 skills (all but `config`) reference the old root, and 13 eval scenarios ship a `fixture/docs/` tree.
>
> — `sad.md §2, Technical, verbatim` · full text: [sad.md](../sad.md)

> evals/scenarios/
> ├── (13 existing)/fixture/     fixture docs/ trees → agent-docs/
>
> — `sad.md §5, Internal decomposition, verbatim` · full text: [sad.md](../sad.md)

> **Hard rule:** | Stays where it is | Repo-root `CONTEXT.md` (not under the root); developer-authored documents such as `docs/architecture.md`; the `.pen` library named in `pen_file` (a design-tool file, not a pipeline document; the moved `design-system.md` keeps its repo-relative path) |
>
> — `sad.md §8, Stays where it is, abridged` · full text: [sad.md](../sad.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-01 — happy path

> **Given** a developer's project with no pipeline documents anywhere
> **When** the developer runs a stage that writes a pipeline document
> **Then** the document is created under the new document root and nothing is created under the old document root
>
> — `spec.md §5, AC-01, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] For each scenario with pipeline documents in `fixture/docs/` (`features/`, `idea-brief.md`, `architecture-map.md`, `design-system.md`): `git mv fixture/docs/<item> fixture/agent-docs/<item>`; fix plain-text mentions and links inside the moved fixture files.
- [ ] `researcher-fact-check-conflict`: `fixture/docs/api-v1.md` and `fixture/docs/operations.md` are developer-authored — leave them and the prompt's mention as they are.
- [ ] `specify-happy-path`: drop `fixture/docs/.gitkeep`; add no `agent-docs/.gitkeep` (a non-pipeline file there would trigger the AC-01b warning). Add a rubric line: nothing created under `docs/`.
- [ ] Every `prompt.txt` and `rubric.md`: pipeline paths → `agent-docs/…`.
- [ ] `evals/README.md`: scenario-table mentions of pipeline paths → `agent-docs/…`.
- [ ] Run `./evals/run.sh <name>` for every scenario in `files_hint`; every one PASS. Record the run in the PR description.

## Edge cases

| Case | Behaviour |
|---|---|
| A fixture holds both pipeline and developer documents under `docs/` | Only the pipeline items move; the developer files stay under `fixture/docs/` |
| A rubric asserts the *absence* of a file under `agent-docs/features/…` | Rewritten to the `agent-docs/` path, otherwise it passes vacuously |
| `interview-headless-no-writes` (no fixture `docs/`) | Only the rubric's paths change |

## Definition of Done

- [ ] No pipeline path under any existing scenario's `fixture/docs/`; `grep -rnE 'docs/(features|roadmap|idea-brief|architecture-map|design-system|adr)' evals/scenarios evals/README.md` returns only lines in `document-root-*` folders (none exist yet → empty).
- [ ] `./evals/run.sh` passes for every scenario in `files_hint`.
- [ ] every Hard Rule inlined above still holds
