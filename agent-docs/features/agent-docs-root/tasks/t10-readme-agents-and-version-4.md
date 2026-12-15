---
id: T10
title: "Move README and agent paths to agent-docs/, add the README «Upgrading to 4.0: the document root» section, and bump every manifest to 4.0.0"
layer: "docs"
deps: ["T2"]
blocks: ["T11"]
acs: ["AC-10"]
files_hint: ["README.md", "agents/", "package.json", ".claude-plugin/plugin.json", ".claude-plugin/marketplace.json", ".cursor-plugin/plugin.json", ".codex-plugin/plugin.json"]
owner: "ansimov-work"
estimate: "S"
context_budget: "S"
status: "done"
step: "COMMIT"
---

# T10 — README, agents and version 4.0.0

## Place in the sequence

- **Blocked by:** T2 — the upgrade section describes the finished offer + move protocol · **Blocks:** T11 — validator check (README is scanned; its upgrade section joins the allowlist) · **Wave:** 3, parallel with T7 and T8.
- **Lane:** own lane.

## Why (user story)

> **As a** developer
> **I want** the release's version and the README to tell me the document root changed and how migration works
> **So that** upgrading is not a surprise
>
> — `spec.md §4, US-07, verbatim` · full text: [spec.md](../spec.md)

This task writes the release's layout-change notice and the version bump, and moves the README and agent text to the new root.

## Inlined context

> README.md                     paths → agent-docs/; + "Upgrading to 4.0: the document root" section
> manifests                     version 4.0.0 (package.json, .claude-plugin/plugin.json + marketplace.json,
>                               .cursor-plugin/plugin.json, .codex-plugin/plugin.json)
>
> — `sad.md §5, Internal decomposition, verbatim` · full text: [sad.md](../sad.md)

> The release is 4.0.0 in every manifest that carries a version. The README's upgrade section is the release's layout-change notice. The migration runs inside the developer's project, at the first stage run after the upgrade.
>
> — `sad.md §7, Deployment view, abridged` · full text: [sad.md](../sad.md)

> Committed approach (ADR-0006, Option 1): one switch to the new document root in its own step, with no permanent dual-root read path. When a stage finds pipeline documents only under the old document root, it offers to move them. Nothing moves without the developer's confirmation, and documents the pipeline did not write never move.
>
> — `spec.md §1, Committed approach, abridged` · full text: [spec.md](../spec.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-10 — happy path

> **Given** a developer upgrades from a version that used the old document root
> **When** they read the release's version and the README
> **Then** the major version number is higher than that of the last release using the old document root, the README names the new document root, and it explains that stages offer the migration and what stays in place
>
> — `spec.md §5, AC-10, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `README.md`: the 11 pipeline paths (`agent-docs/features/…`, `agent-docs/idea-brief.md`, `agent-docs/architecture-map.md`, `agent-docs/design-system.md`, `agent-docs/roadmap.md`) → `agent-docs/…`.
- [ ] `README.md`: new section «Upgrading to 4.0: the document root» — pipeline documents now live in `agent-docs/`; the first stage you run offers to move them; nothing moves without your yes; what moves (catalogue) and what stays (`CONTEXT.md`, your own docs such as `docs/architecture.md`, the `.pen` library); legacy ADRs asked once; `agent-docs/kept-in-place.md`; the stage commits nothing in that run — review and commit the moves; an unattended run stops. Use one stable heading — T11 allowlists it by name.
- [ ] `agents/implementer.md`, `test-author.md`, `reviewer.md`, `pen-keeper.md`: pipeline paths → `agent-docs/…`.
- [ ] Version `3.1.0` → `4.0.0` in `package.json`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `.cursor-plugin/plugin.json`, `.codex-plugin/plugin.json` (leave the unrelated «OpenAPI 3.1.0» in `skills/api/`).
- [ ] `python3 scripts/validate_plugin.py` — the version-agreement checks pass.

## Edge cases

| Case | Behaviour |
|---|---|
| README example output (`What I did — wrote agent-docs/features/…`) | Renamed — it shows what the new version prints |
| README troubleshooting row «the folder under `agent-docs/features/`» | Renamed to `agent-docs/features/` |
| `pen_file` path mentioned in `pen-keeper.md` | Unchanged — not a pipeline document |

## Definition of Done

- [ ] README has the upgrade section; outside it, no old-root pipeline path in README or `agents/`.
- [ ] All five manifests say `4.0.0`; `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
