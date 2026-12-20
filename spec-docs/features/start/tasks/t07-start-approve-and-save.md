---
id: T7
title: "Finish skills/start/SKILL.md: plan, approve/cancel, run modes, credential check, write + commit the work folder, pause, handoff"
layer: "ports"
deps: ["T3", "T4", "T6"]
blocks: ["T16", "T17", "T20"]
acs: ["AC-06", "AC-07", "AC-08", "AC-08b", "AC-12", "AC-21", "AC-21b"]
files_hint: ["skills/start/SKILL.md", "skills/_shared/handoff.md"]
owner: "ansimov-work"
estimate: "L"
context_budget: "M"
status: "done"
step: "—"
---

# T7 — Finish skills/start/SKILL.md: plan, approve, run modes, credentials, save, handoff

## Place in the sequence

- **Blocked by:** T3 — record half of work.md (commit sets), T4 — templates, T6 — start dialogue · **Blocks:** T16 — headless start evals, T17 — interactive start script, T20 — end-to-end evals · **Wave:** 4.
- **Lane:** shares `skills/start/SKILL.md` with T6 and `skills/_shared/handoff.md` with T3 — serialized after both.
- **External prerequisite:** the `agent-docs/` move (ADR-0006).

## Why (user story)

> **As a** developer
> **I want** to see a short plain-language plan — the expected phases and the first command in my host's form — and approve or cancel it before anything runs
> **So that** nothing starts without my consent
>
> — `spec.md §4, US-04, verbatim` · full text: [spec.md](../spec.md)

This task builds everything from the plan onwards: show, approve or cancel, the planning-only and non-interactive paths, the credential check, the work-folder write + commit, and the handoff.

## Inlined context

> 6. **`start` ends with the standard handoff** — after approval it writes and commits the work
>    folder, sets the pointer and prints the normal handoff (`/clear` + first command); it never
>    chains into the first stage, so the first stage reads only the confirmed plan (AC-13, AC-21).
>
> — `sad.md §4, strategic choice 6, abridged` · full text: [sad.md](../sad.md)

> - **Naming.** `start` proposes `<short-name>` (kebab-case, ≤ 40 characters, from the description)
>   inside the approval step; `NNN` = highest existing work number + 1. For feature work the short name
>   is also the proposed feature slug and must not collide with an existing `agent-docs/features/<slug>/`
>   or work folder — a taken name gets a different proposal (spec OQ7).
> - **Planning-only and non-interactive runs** save nothing and set no pointer (AC-08, AC-08b); the
>   mode is taken from the host per `tool-adapters.md`, or inferred from a refused write.
>
> — `sad.md §4, Inline tactical decisions, verbatim` · full text: [sad.md](../sad.md)

> | Plan length | ≤ 10 lines for every flow, each expected phase ≤ 1 line | eval check on the presented plan |
>
> — `spec.md §6, NFR row, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. Work files written (only on approval, interactive, writable):

| File | Content | Change |
|---|---|---|
| `agent-docs/work/<NNN>__<short-name>/work-plan.md` | every cli.md §6.2 key, from T4's template | created, never rewritten |
| `…/work-log.md` | header + record `001 · start · approved` | created |
| `…/work-status.md` | `state: active`, `current_point` = first stage | created |
| `agent-docs/work/work_in_progress` | the new `NNN` | set |
| paused work's `work-status.md` | `state: paused`, `paused_by`, `## Pause reason` | rewritten (only write into another work) |

| Who | Message | Paths (one indivisible set, `git commit -- <paths>`) |
|---|---|---|
| `start` on approval | `start: <NNN>__<short-name> work plan` | the new folder's `work-plan.md`, `work-log.md`, `work-status.md`; `work_in_progress`; **and**, when a work was paused, that work's `work-status.md` — one commit, so switching the active work is atomic in history |

— `contracts/cli.md §6, §7, abridged` · full text: [cli.md](../contracts/cli.md)

## API contract

```
Plan — <type>                              ← "<type> via the <flow> flow" when they differ (AC-09)
Name: <NNN>__<short-name>
Linked feature: <slug> | none              ← bug work only
Expected phases (each stage's handoff confirms skips):
- <Phase>: <stage>, <stage>
- …
First command: <first command in host form>
```

- `Q-APPROVE`: **Approve and save** · **Change the name** (Other: a typed short name, §5.4) · **Cancel**.
- `Q-CREDENTIAL` (approval given and the description holds credential-class text): names each found part by class; **Remove them (Recommended)** · **Keep as typed** · Other: an edited description.
- Short name: pattern `^[a-z0-9]+(-[a-z0-9]+)*$`, 1–40 characters; unique across every `agent-docs/work/*__<short-name>/` **and** every `agent-docs/features/<slug>/`; a taken name → `Name <short-name> is taken — proposing <other>.`

| Outcome (§8) | Printed |
|---|---|
| `start.approved` | the standard stage-handoff block (`handoff.md`): *What I did* names the work folder and the commit; *Review* lists the three work files; *Run next* = fresh-context step + first command |
| `start.cancelled` | `Nothing was started — no work plan saved.` (AC-07) |
| `start.not_saved_planning_only` | the §4.2 plan + `Work plan not saved: <the host is in planning-only mode \| writing to <path> was refused>.` (AC-08) |
| `start.not_saved_non_interactive` | proposal + plan, or the §4.1 menu; then `Nothing saved — approving a plan needs an interactive run.` and, when masking happened, `Credential-class text was removed from this output.` (AC-08b, AC-21b) |

— `contracts/cli.md §4.2, §2.1, §5.4, §4.3, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-06 — happy path

> **Given** a work type has been chosen
> **When** `start` presents the plan
> **Then** the developer sees, in plain language, the work type, the expected phases one line each — a phase is a named group of the flow's stages (for example "Spec: specify, clarify"), the same whichever route the flow later confirms — marked as expected, because each stage's own handoff decides skips, and the first command in the invocation form of the developer's host
>
> — `spec.md §5, AC-06, verbatim` · full text: [spec.md](../spec.md)

### AC-07 — authorization

> **Given** `start` has shown a plan
> **When** the developer cancels instead of approving
> **Then** no stage runs, no work plan is saved, and `start` confirms that nothing was started
>
> — `spec.md §5, AC-07, verbatim` · full text: [spec.md](../spec.md)

### AC-08 — authorization

> **Given** an interactive session in which writing to the project is not permitted (a planning-only run — the host reports the mode, or a write is refused)
> **When** the developer approves the plan
> **Then** `start` shows the plan and the first command, saves no work plan, and tells the developer that the work plan was not saved and why
>
> — `spec.md §5, AC-08, verbatim` · full text: [spec.md](../spec.md)

### AC-08b — authorization

> **Given** a non-interactive run, with no developer present to answer questions or approve
> **When** `start` runs
> **Then** it proposes a work type from the description if one was given and prints the plan and the first command, or prints the menu of seven work types if none was given; it saves nothing and states that approval needs an interactive run
>
> — `spec.md §5, AC-08b, verbatim` · full text: [spec.md](../spec.md)

### AC-12 — happy path

> **Given** the developer has approved a plan
> **When** the developer resets the session
> **Then** the work folder for that piece of work is still in the project, holding the work plan — work type, flow, description, linked feature (bug work only; a feature or none), expected phases, first command and approval date — and a work log whose first entry records the approval
>
> — `spec.md §5, AC-12, verbatim` · full text: [spec.md](../spec.md)

### AC-21 — error

> **Given** a developer's description contains something of a credential class — an API key or access token in a known provider format, a private-key block, a password written as a key=value pair, or a connection string with an embedded password
> **When** the developer approves the plan
> **Then** `start` warns before saving and offers to remove it, and the work plan holds only what the developer confirms; later skills copy the description only from the confirmed work plan
>
> — `spec.md §5, AC-21, verbatim` · full text: [spec.md](../spec.md)

### AC-21b — error

> **Given** a non-interactive run (AC-08b) whose description contains something of a credential class, as listed in AC-21
> **When** `start` prints the plan or the menu
> **Then** each credential-class part of the description is replaced in the output by a placeholder naming its class, and the output states that it was removed; a planning-only interactive run (AC-08) prints the description as typed, with the AC-21 warning
>
> — `spec.md §5, AC-21b, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `skills/start/SKILL.md`: replace T6's stubs — build plan from `flows.md` (≤ 10 lines), propose name + `NNN`, `Q-APPROVE` (incl. Change the name + `start.name_taken`), run-mode branch (planning-only / non-interactive per `tool-adapters.md`, refused-write fallback), `Q-CREDENTIAL` per `work.md` classes, write the three files from `templates/`, rewrite the paused work's status, set the pointer, one commit per cli.md §7, print the stage-handoff block.
- [ ] Structural self-check list for `start` (plan ≤ 10 lines, every required plan key, `seq` 001 `approved`, pointer = new id, commit made or guarded).
- [ ] `skills/_shared/handoff.md` §Canonical sequence: add the `start` row (review the three work files; Run next = first command).
- [ ] Run `python3 scripts/validate_plugin.py` — green.

## Edge cases

| Case | Behaviour |
|---|---|
| Too-vague description in a non-interactive run | Print the seven-type menu (F5; api-sync-report OQ-1 — no explicit AC) |
| First write refused after approval | Treat as planning-only: `start.not_saved_planning_only` naming the refused path; no partial folder left behind |
| Typed name taken | `Name <x> is taken — proposing <other>.`, ask again |
| Commit hook fails | Stop per `write-and-commit.md` §3; report; do not print a forward handoff |
| `auto_commit: off` | Write files, print the commit command instead |
| Credential **Keep as typed** | Saved as typed — the developer confirmed it (AC-21) |

## Definition of Done

- [ ] An interactive approval writes the three work files + pointer (+ paused status) in one commit and prints the handoff whose *Run next* is the first command in host form.
- [ ] Cancel, planning-only and non-interactive runs leave the working tree unchanged and print the cli.md §4.3 wording; non-interactive output masks credential-class parts.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
