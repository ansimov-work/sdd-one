---
id: T11
title: "Add the «document root» check to scripts/validate_plugin.py: fail on old-root catalogue paths outside the allowlist, naming file and line"
layer: "wiring"
deps: ["T3", "T4", "T5", "T6", "T7", "T8", "T9", "T10"]
blocks: ["T13"]
acs: ["AC-08"]
files_hint: ["scripts/validate_plugin.py"]
owner: "ansimov-work"
estimate: "S"
context_budget: "S"
status: "done"
step: "COMMIT"
---

# T11 — Add the validator's «document root» check

## Place in the sequence

- **Blocked by:** T3–T10 — every rename and every allowlisted file must exist first, or CI goes red on landing · **Blocks:** T13 — dogfood move · **Wave:** 5.
- **Lane:** own lane.

## Why (user story)

> **As a** plugin maintainer
> **I want** every skill, agent, eval, the README and the validator to name only the new document root, and the validator to fail on a leftover old-root pipeline path
> **So that** the rename cannot quietly regress in a later change
>
> — `spec.md §4, US-05, verbatim` · full text: [spec.md](../spec.md)

This task adds the CI guard that keeps the rename from regressing.

## Inlined context

> **The validator checks the catalogue's paths, not every `docs/`.** A new check in `scripts/validate_plugin.py` fails on an old-root path that names a catalogue location (`agent-docs/roadmap.md`, `agent-docs/idea-brief.md`, `agent-docs/architecture-map.md`, `agent-docs/design-system.md`, `agent-docs/adr/`, `agent-docs/features/`) or the bare root, in skills, agents, evals, scripts and the README. Other `docs/<name>` paths are references to developer-authored documents and pass. An explicit path allowlist names the files that must name the old root: `skills/_shared/document-root.md`, the `evals/scenarios/document-root-*` fixtures, the README's upgrade section and `scripts/validate_plugin.py` itself (§1 override).
>
> — `sad.md §4, inline tactical decisions, verbatim` · full text: [sad.md](../sad.md)

> **Decision override:** spec AC-08's closed list of places that may name the old root — rationale: the validator's own check must name the catalogue paths it forbids, so `scripts/validate_plugin.py` is on the path allowlist by name, next to the detection contract, its eval fixtures and the README's migration section (§4).
>
> — `sad.md §1, Decision overrides, verbatim` · full text: [sad.md](../sad.md)

> **How verify:** "plugin validator run in CI" (spec §6), including a seeded-leftover test that must fail
>
> — `sad.md §10, QG-3, abridged` · full text: [sad.md](../sad.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface. CLI output follows the validator's existing `check(ok, ok_msg, fail_msg)` lines.

## Acceptance criteria

### AC-08 — error

> **Given** a plugin maintainer's change leaves an old-root pipeline path in a skill, agent, eval, the README or a script
> **When** the maintainer runs the plugin validator
> **Then** the validator fails and names each file and line holding the old path; it accepts the old root only in files on an explicit list of places that must name it (the migration's own detection logic, its eval fixtures and the README's migration section) and in references to developer-authored documents (for example, a project's own architecture doc), and it does not scan this repository's own pipeline documents
>
> — `spec.md §5, AC-08, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `scripts/validate_plugin.py`: new group `== document root ==`, placed with the other convention checks.
- [ ] Scan set: `skills/**`, `agents/*.md`, `evals/**` (text files), `scripts/*`, `README.md`. Never `docs/` or `agent-docs/` (this repo's own pipeline documents).
- [ ] Forbidden pattern: `docs/(roadmap\.md|idea-brief\.md|architecture-map\.md|design-system\.md|adr/|features/)` and the bare root (`docs/` not followed by a name), not preceded by `agent-` (so `agent-docs/features/` passes).
- [ ] Allowlist by path: `skills/_shared/document-root.md`, `evals/scenarios/document-root-*/**`, `evals/interactive/document-root.md` (its fixture instructions — an eval fixture under AC-08), `scripts/validate_plugin.py`; for `README.md` only the lines inside the «Upgrading to 4.0: the document root» section (heading to next `## `).
- [ ] Failure message: one `path:line: <match>` per hit.
- [ ] Rename the 2 comment mentions in this file (`agent-docs/features/<slug>/`) to `agent-docs/…`, or leave them — the file is allowlisted; prefer renaming.
- [ ] Seeded-leftover test: add `agent-docs/features/x` to a scratch copy of one skill, run, confirm failure names it; revert. Note the result in the PR.

## Edge cases

| Case | Behaviour |
|---|---|
| `docs/architecture.md`, `docs/api-v1.md`, `docs/design/library.pen` | Pass — not catalogue locations |
| `agent-docs/features/<slug>/` | Pass — the `agent-` prefix |
| Catalogue path in README outside the upgrade section | Fail with the line number |
| Prose naming the developer's own `docs/` folder outside the allowlist | Fails as the bare root. Rephrase («your own documentation folder») instead of widening the pattern |
| Binary file under `evals/` | Skipped (read errors ignored, not failed) |

## Definition of Done

- [ ] `python3 scripts/validate_plugin.py` passes on the tree after T3–T10.
- [ ] The seeded leftover makes it exit non-zero and name `path:line`.
- [ ] every Hard Rule inlined above still holds
