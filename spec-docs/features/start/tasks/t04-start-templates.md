---
id: T4
title: "Add the start skill's work-file templates (work-plan, work-log, work-status)"
layer: "app"
deps: []
blocks: ["T7"]
acs: ["AC-12"]
files_hint: ["skills/start/templates/work-plan.md", "skills/start/templates/work-log.md", "skills/start/templates/work-status.md"]
owner: "ansimov-work"
estimate: "S"
context_budget: "M"
status: "done"
step: "—"
---

# T4 — Add the start skill's work-file templates

## Place in the sequence

- **Blocked by:** — · **Blocks:** T7 — start approve + save · **Wave:** 1 (formats are fixed by cli.md; no code depends on it yet).
- **Lane:** own lane (`skills/start/templates/` only; T6/T7 own `skills/start/SKILL.md`).

## Why (user story)

> **As a** developer
> **I want** the approved plan saved as a work plan in a work folder of its own, next to a work log that starts with the approval
> **So that** the work and its history survive a session reset
>
> — `spec.md §4, US-07, verbatim` · full text: [spec.md](../spec.md)

This task provides the three templates `start` copies when it writes a new work folder.

## Inlined context

> - `work-plan.md` — written once by `start` (fields per spec AC-12 plus `id`, `feature`, `parent`).
> - `work-log.md` — records only, oldest first.
> - `work-status.md` — rewritten by every recording stage: state (`active` · `paused` · `finished`),
>   current point of work, running summary, and the stop reason of a stage that did not finish.
>
> — `adr/0005-split-each-work-into-an-immutable-log-and-a-status-file.md, Decision outcome, abridged` · full text: [ADR-0005](../adr/0005-split-each-work-into-an-immutable-log-and-a-status-file.md)

> **Hard rule:** - English-only pipeline documents; template comments are never copied into output (`write-and-commit.md` §5).
>
> — `sad.md §2, Conventions, verbatim` · full text: [sad.md](../sad.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. Template shapes (cli.md §6.2–§6.4):

| Key | Type | Required | Constraint |
|---|---|---|---|
| `id` | id3 | yes | = the folder's `NNN` |
| `type` | enum | yes | `epic` · `feature` · `bug` · `new-project` · `task` · `refactor` · `spike` |
| `flow` | string | yes | a flow name in `flows.md` |
| `feature` | slug | iff `flow` = `feature` | = `short-name`; never together with `linked_feature` |
| `linked_feature` | slug \| `none` | iff `type` = `bug` | a feature with a `spec.md`, or `none` |
| `parent` | id3 | no | an existing work whose `type` = `epic` |
| `phases` | list of string | yes | ≥ 1 item, each one line |
| `first_command` | string | yes | host form, as printed |
| `approved_at` | utc | yes | |
| `description` | string (YAML block scalar `\|`) | yes | the confirmed text (§5.3) |

`id` and `parent` are quoted so YAML keeps the leading zeros.

— `contracts/cli.md §6.2, key table + quoting note, abridged` · full text: [cli.md](../contracts/cli.md)

- `work-log.md`: file header `# Work log — <NNN>__<short-name>`, then records oldest first; the first record is `### 001 · start · approved`.
- `work-status.md`: frontmatter `state`, `current_point` (+ `paused_by` iff paused); `# Work status — <NNN>__<short-name>`; `## Running summary`; optional `## Stop reason`; `## Pause reason` iff paused.

— `contracts/cli.md §6.3 + §6.4, abridged` · full text: [cli.md](../contracts/cli.md)

## API contract

Internal — no API surface. (The templates *are* the on-disk format of cli.md §6; no command changes.)

## Acceptance criteria

### AC-12 — happy path

> **Given** the developer has approved a plan
> **When** the developer resets the session
> **Then** the work folder for that piece of work is still in the project, holding the work plan — work type, flow, description, linked feature (bug work only; a feature or none), expected phases, first command and approval date — and a work log whose first entry records the approval
>
> — `spec.md §5, AC-12, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `skills/start/templates/work-plan.md` — frontmatter with every key above (conditional keys commented as such), `# Work plan — <NNN>__<short-name>` body repeating the cli.md §4.2 plan lines.
- [ ] `skills/start/templates/work-log.md` — header + the `approved` record skeleton in the cli.md §6.3 record layout (`commits`, **Summary.**, **Files.**, **Next step.**).
- [ ] `skills/start/templates/work-status.md` — `state: active`, `current_point: <first stage>`, `## Running summary`; the paused variant's keys documented in a template comment.
- [ ] Template comments only as `<!-- … -->` so they are never copied (write-and-commit §5).
- [ ] Parse each frontmatter example with a YAML loader; run `python3 scripts/validate_plugin.py` — green.

## Edge cases

| Case | Behaviour |
|---|---|
| Bug work | `linked_feature` present (`none` allowed), `feature` absent |
| Feature-flow work (incl. task/refactor on the feature flow) | `feature` = short name, `linked_feature` absent |
| Spike / epic / new-project | Neither `feature` nor `linked_feature` |
| `id` `"008"` unquoted | Forbidden — YAML would read it as a number |
| `skills/start/` exists without `SKILL.md` until T6 | Validator only counts `skills/*/SKILL.md`; must stay green |

## Definition of Done

- [ ] The three templates exist and their filled examples parse as YAML and match cli.md §6.2–§6.4 keys exactly.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
