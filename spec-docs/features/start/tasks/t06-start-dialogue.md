---
id: T6
title: "Create skills/start/SKILL.md with the dialogue (pause, describe, classify, menu, override, nearest flow, bug link) and bump the skill count to 24"
layer: "ports"
deps: ["T1", "T2", "T5"]
blocks: ["T7", "T12", "T15"]
acs: ["AC-01", "AC-02", "AC-05", "AC-09", "AC-10", "AC-11"]
files_hint: ["skills/start/SKILL.md", "README.md", ".claude-plugin/plugin.json", ".claude-plugin/marketplace.json", ".codex-plugin/plugin.json", ".cursor-plugin/plugin.json", "package.json"]
owner: "ansimov-work"
estimate: "L"
context_budget: "M"
status: "done"
step: "—"
---

# T6 — Create skills/start/SKILL.md with the dialogue and bump the skill count to 24

## Place in the sequence

- **Blocked by:** T1 — flow catalogue, T2 — work.md entry (pointer read), T5 — classify rules · **Blocks:** T7 — approve + save, T12 — README + CI check, T15 — classification evals · **Wave:** 3.
- **Lane:** shares `skills/start/SKILL.md` with T7 (T6 first) and `README.md` with T12 (T6 first).
- **CI coupling:** creating `skills/start/SKILL.md` changes the real skill count, which `scripts/validate_plugin.py` checks against the «N atomic» phrase — the 23 → 24 bump lands in **this** task, or CI is red.

## Why (user story)

> **As a** developer
> **I want** to pick any other of the seven work types from the menu before approving
> **So that** a wrong guess costs one choice, not a wrong flow
>
> — `spec.md §4, US-03, verbatim` · full text: [spec.md](../spec.md)

> **As a** developer
> **I want** to pick the affected feature for a bug from the specified features, or say "not sure"
> **So that** `fix` starts from the right place
>
> — `spec.md §4, US-06, verbatim` · full text: [spec.md](../spec.md)

This task builds everything `start` does before the plan is shown: the pause question, describe / classify, the seven-type menu, override, the nearest-flow offer and the bug's feature pick.

## Inlined context

> - **Seven-type menu on every host.** `start` prints the full menu from `flows.md` as text (seven
>   rows, one-liner + availability mark), then asks with at most four options — the proposal
>   (Recommended), up to two runner-up types, and the host's free-text "Other" that accepts any type
>   by name or number. Plain-text hosts get the numbered 1–7 list. Satisfies the four-option limit and
>   AC-02/AC-05 without a two-level menu.
>
> — `sad.md §4, Inline tactical decisions, verbatim` · full text: [sad.md](../sad.md)

> `start`, finding a non-empty pointer, asks once whether to pause the active work or cancel; pausing
> rewrites only the paused work's `work-status.md` (state `paused`, reason, the new work's id) — never its
> log or plan — and switches the pointer to the new work (SAD §1 overrides 5 and 6).
>
> — `adr/0002-bind-runs-to-the-single-work-in-progress.md, Decision outcome, abridged` · full text: [ADR-0002](../adr/0002-bind-runs-to-the-single-work-in-progress.md)

> | Developer answers to reach an approved plan (description names what and where) | ≤ 3 (describe, ≤ 1 disambiguation, approve); +1 for the bug feature pick and +1 for accepting a nearest-flow offer | question count in eval transcripts |
>
> — `spec.md §6, NFR row, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. Reads only: `agent-docs/work/work_in_progress` (Q-PAUSE), `agent-docs/features/*/spec.md` + roadmap status (Q-FEATURE). Writes nothing — every write is T7's, after approval.

## API contract

| Id | When (flow) | Question | Options | Counts toward §6 budget |
|---|---|---|---|---|
| `Q-PAUSE` | the pointer names an active work (F1) | pause `<NNN__short-name>` to begin new work, or cancel? | **Pause it and continue** · **Cancel** | +1 (SAD §1 override 6) |
| `Q-DESCRIBE` | no description given (F1, AC-02) | what are you working on? — shown with the §4.1 menu | free text, **or** a work type by name or number 1–7 (goes straight to `Q-TYPE`'s pick) | the "describe" answer |
| `Q-TYPE` | after a proposal (F2, AC-01, AC-05) | keep the proposal or pick another type? — shown with the §4.1 menu | **`<proposed>` (Recommended)** · up to two runner-up types · Other: any of the seven by name or number | — (folded into approve when kept) |
| `Q-NEAREST` | chosen type is `task`, `refactor` or `spike` (F2, AC-09) | that flow is not available yet; follow the nearest flow? | task/refactor: **Follow the feature flow (quick route recommended)** · **Cancel**; spike: **Run interview as a one-step flow** · **Cancel** | +1 |
| `Q-FEATURE` | type is `bug` and ≥ 1 feature has a `spec.md` (F3, AC-10) | which feature does the bug belong to? | best matches first, as many as fit, each `<slug> (shipped \| not shipped)` · **Not sure** · Other: a typed feature slug | +1 |

- A pick in `Q-TYPE` or Other is accepted **without argument** and the plan is rebuilt (AC-05).
- `Q-FEATURE` is **skipped** when no feature has a `spec.md`; `linked_feature` is then `none` (AC-11). A typed slug must name a feature with a `spec.md`; otherwise the question is asked again once, then `linked_feature: none`.
- `Q-PAUSE` → **Pause** is only *recorded* in memory; nothing is written until `Q-APPROVE` → **Approve and save** (F1, F4).
- A non-interactive run asks **none** of these (§1.3).

Endings owned here: `start.cancelled` → `Nothing was started — no work plan saved.` · `start.nearest_flow_declined` → `Nothing was started — a work plan only points to a flow that exists.`

— `contracts/cli.md §2.1, §2 Rules, §4.3, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-01 — happy path

> **Given** a developer runs `start` with the description "the export button crashes when the report is empty"
> **When** `start` reads the description
> **Then** it proposes the bug work type with a one-line reason and offers the menu to choose a different work type
>
> — `spec.md §5, AC-01, verbatim` · full text: [spec.md](../spec.md)

### AC-02 — happy path

> **Given** a developer runs `start` with no description
> **When** `start` begins
> **Then** it asks what the developer is working on and shows all seven work types, each with its one-liner, marking the ones not available yet
>
> — `spec.md §5, AC-02, verbatim` · full text: [spec.md](../spec.md)

### AC-05 — happy path

> **Given** `start` has proposed a work type
> **When** the developer picks a different work type from the menu
> **Then** `start` accepts the choice without argument and rebuilds the plan for the chosen work type
>
> — `spec.md §5, AC-05, verbatim` · full text: [spec.md](../spec.md)

### AC-09 — domain invariant

> **Given** the task, refactor and spike flows are not available yet
> **When** the developer chooses task or refactor
> **Then** `start` says that flow is not available yet and offers the feature flow with the quick route recommended (not promised — the feature flow confirms its own route); for spike it offers the interview instead; if the developer accepts, the work plan keeps the chosen work type (task, refactor or spike) and records the flow actually followed (the feature flow, or the interview fallback — a one-step flow); if the developer declines, nothing is saved — a work plan only ever points to a flow that exists. A one-step flow ends once its step's entry is written: the work log marks the work as finished, the step's handoff passes no work identity on, and whatever it suggests next runs outside this work (direct use, or a new `start`)
>
> — `spec.md §5, AC-09, verbatim` · full text: [spec.md](../spec.md)

### AC-10 — cross-context

> **Given** the work type is bug and the project has features with a spec
> **When** `start` asks which feature the bug belongs to
> **Then** it lists only features that have a spec, marking each as shipped or not shipped where the roadmap says so, plus a "not sure" choice; picking a feature hands off to `fix` with that feature named, and "not sure" hands off with the description only
>
> — `spec.md §5, AC-10, verbatim` · full text: [spec.md](../spec.md)

### AC-11 — cross-context

> **Given** the work type is bug and the project has no feature with a spec
> **When** `start` prepares the hand-off
> **Then** it skips the feature question and `fix` receives the description only
>
> — `spec.md §5, AC-11, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `skills/start/SKILL.md` frontmatter: `name: start`, a ≥ 30-char description with triggers, `model: inherit`, `effort`, `agents: []` (validator rules).
- [ ] Protocol steps in order: read `flows.md` + `work.md` → read pointer → `Q-PAUSE` → `Q-DESCRIBE` (with menu) or classify per `references/classify.md` (incl. `Q-VAGUE`, `Q-DISAMBIG`) → proposal line → `Q-TYPE` (≤ 4 options, menu printed as text first) → `Q-NEAREST` → `Q-FEATURE`. Plain-text hosts: numbered lists per `tool-adapters.md`.
- [ ] Stub the later steps by name (plan, approve, save, handoff) with a pointer to T7's sections; include the words «structural self-check» and «stage-handoff block» (validator requires both in every SKILL.md).
- [ ] Bump «23 atomic» → «24 atomic» in `README.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `.codex-plugin/plugin.json`, `.cursor-plugin/plugin.json`; bump the count in `package.json` (unchecked but listed in SAD §7).
- [ ] Rebuild the Copilot bundle (`scripts/build_copilot_bundle.sh`) and run `scripts/check_opencode_plugin.mjs` if it registers skills.
- [ ] Run `python3 scripts/validate_plugin.py` — green.

## Edge cases

| Case | Behaviour |
|---|---|
| `Q-PAUSE` → Cancel | `start.cancelled`; nothing written (no AC — api-sync-report OQ-6, design-only) |
| Developer types "5" or "task" at `Q-DESCRIBE` | Direct pick → straight to `Q-NEAREST` |
| More features with a spec than options fit | Best matches first, «Not sure», Other: typed slug (spec OQ5 default) |
| Typed slug names no feature with a spec | Ask again once, then `linked_feature: none` |
| Host without a question tool (Codex CLI, Cursor) | Numbered plain text, same seven rows |
| Nearest flow declined | `start.nearest_flow_declined`, nothing saved |

## Definition of Done

- [ ] `skills/start/SKILL.md` runs the dialogue through `Q-FEATURE` exactly per cli.md §2.1 and the rules above, on both question channels.
- [ ] The skill-count phrase says 24 in README + all four manifests; `package.json` updated; Copilot bundle rebuilt.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
