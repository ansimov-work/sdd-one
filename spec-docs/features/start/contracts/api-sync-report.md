---
status: Draft
owner: "ansimov-work"
updated_at: "2026-12-15"
feature_size: "XL"
contract_form: cli
---

# API sync report — start

**Contract:** [`cli.md`](./cli.md) (surface `cli`, from `sad.md` frontmatter `target_surfaces: [cli]`).
**Inputs read:** `data-model.md` ✓ · `sad.md` §4/§6 F1–F10/§8 ✓ · `spec.md` §4/§5/§6/§6.1 ✓ ·
ADR-0001…0008 ✓ · `_audit/data-model-2026-12-15.md` ✓ · `CONTEXT.md` (repo-root; no feature-scoped) ✓.
**Not produced:** `openapi.yaml` (no HTTP surface), `events.md` (every flow is synchronous — SAD §6).
**Size / route:** XL / full (from `.size` / `.route`).

## Owner decisions (this session, 2026-12-15)

| # | Decision | Effect |
|---|---|---|
| D1 | Assumptions A1–A8 confirmed: `cli.md` form; three-part contract; outcome codes are rubric ids, not printed; ADR-0005 record layout; `[removed: <class>]` mask; pointer wins over status (TBD-2); stale upstream text → OQs | cli.md §1–§9 |
| D2 | `work-plan.md` = YAML frontmatter holding every field + a human body repeating the approved plan | cli.md §6.2 |
| D3 | The paused work's `work-status.md` rides in `start`'s single indivisible commit (ADR-0004), not a separate set (SAD F4) | cli.md §7; OQ-3 |
| D4 | A typed short name obeys the same uniqueness rule as a proposed one → at most one plan per `feature` (closes data-model TBD-1) | cli.md §5.4 |

## A. Field origins

| schema_path | origin | confidence |
|---|---|---|
| start.description (arg) | spec US-01/US-02, AC-01, AC-02; data-model `WORK_PLAN.description` | high |
| start.run_mode | SAD §4 "Planning-only and non-interactive runs"; AC-08, AC-08b | high |
| start.invocation forms | `skills/_shared/tool-adapters.md` mapping table | high |
| Q-PAUSE | SAD F1, §1 overrides 5–6, ADR-0002 | high |
| Q-DESCRIBE / Q-VAGUE | AC-02, AC-03, F1 | high |
| Q-DISAMBIG | AC-04, F1, SAD §4 "Classification" | high |
| Q-TYPE (≤ 4 options, Other) | AC-05, F2, SAD §4 "Seven-type menu" | high |
| Q-NEAREST | AC-09, F2 | high |
| Q-FEATURE | AC-10, AC-11, F3, SAD §8 "Bug link" | high |
| Q-APPROVE | AC-06, AC-07, F4 | high |
| Q-APPROVE → Change the name | SAD §4 "Naming", data-model TBD-1, D4 | medium — no §6 flow draws it (OQ-4) |
| Q-CREDENTIAL | AC-21, F4 | high |
| menu row format + availability mark | AC-02, AC-19, ADR-0008 | medium — mark wording is the contract's proposal; `flows.md` + README must adopt it |
| plan display (≤ 10 lines) | AC-06, spec §6, F4 | high |
| first command per flow | spec §1, AC-10, AC-13, `handoff.md` canonical sequence | high |
| credential classes + look-alikes | AC-21, spec §6, SAD §8 | high |
| mask `[removed: <class>]` | AC-21b, D1 | medium — format proposed here |
| short name pattern / ≤ 40 / unique | data-model `WORK.short_name`, SAD §4, §8 | high |
| work_in_progress.work_id | data-model `WORK_IN_PROGRESS.work_id`, ADR-0002 | high |
| work-plan.id | data-model `WORK_PLAN.id` (id3) | high |
| work-plan.type | data-model `WORK_PLAN.type` (enum 7) | high |
| work-plan.flow | data-model `WORK_PLAN.flow` | high |
| work-plan.feature | data-model `WORK_PLAN.feature` | high |
| work-plan.linked_feature | data-model `WORK_PLAN.linked_feature` | high |
| work-plan.parent | data-model `WORK_PLAN.parent` | high |
| work-plan.phases | data-model `WORK_PLAN.phases` | high |
| work-plan.first_command | data-model `WORK_PLAN.first_command` | high |
| work-plan.approved_at | data-model `WORK_PLAN.approved_at` (utc) | high |
| work-plan.description | data-model `WORK_PLAN.description` | high |
| work-plan body | D2 (human repeat of the plan) | medium — presentation only, not parsed |
| record.heading `seq · stage · kind` | ADR-0005 | high |
| record.seq | data-model `WORK_LOG_RECORD.seq` | high |
| record.at | data-model `WORK_LOG_RECORD.at` | high |
| record.stage | data-model `WORK_LOG_RECORD.stage` | high |
| record.kind | data-model `WORK_LOG_RECORD.kind` (enum 5) | high |
| record.commits | data-model `WORK_LOG_RECORD.commits` | high |
| record.skip_reason | data-model `WORK_LOG_RECORD.skip_reason` (enum 2) | high |
| record.summary | data-model `WORK_LOG_RECORD.summary` | high |
| record.files | data-model `WORK_LOG_RECORD.files` | high |
| record.decisions_open_items | data-model `WORK_LOG_RECORD.decisions_open_items` | high |
| record.feature_change | data-model `WORK_LOG_RECORD.feature_change` | high |
| record.next_step | data-model `WORK_LOG_RECORD.next_step` | high |
| status.state | data-model `WORK_STATUS.state` (enum 3) | high |
| status.current_point | data-model `WORK_STATUS.current_point` | high |
| status.running_summary | data-model `WORK_STATUS.running_summary` | high |
| status.stop_reason | data-model `WORK_STATUS.stop_reason` | high |
| status.paused_by | data-model `WORK_STATUS.paused_by` | high |
| status.pause_reason | data-model `WORK_STATUS.pause_reason` | high |
| entry note format | F6, ADR-0007 ("one line naming the file and the failed check") | high |
| commit messages | ADR-0004, `write-and-commit.md` §2 | high |
| outcome codes (§8) | derived — one per §6 `alt` branch / AC outcome; naming D1 | medium — no repo registry |

No field without an origin. No `data-model.md` field missing from the contract (`# unused-in-spec`: none).

## B. Drift checklist

| # | Point | Result |
|---|---|---|
| 1 | Command ↔ data-model *(core)* | ✓ — every write in §3/§7 targets a data-model entity (`WORK_PLAN`, `WORK_LOG_RECORD`, `WORK_STATUS`, `WORK_IN_PROGRESS`); every read-only path names one (`FEATURE`, a linked work's log). |
| 2 | Outcome code ↔ repo error definition *(core)* | ✓ — no error registry found (Markdown-only plugin, ADR-0003); the §8 codes are the contract's proposal; reconcile if the repo ever defines a registry. |
| 3 | Validation ↔ constraint *(core)* | ✓ — id3/seq3/utc/slug patterns, `short_name` ≤ 40 + uniqueness, the three enums, every conditional requirement (`feature` iff feature flow, `linked_feature` iff bug, `skip_reason` iff skipped, `paused_by`/pause reason iff paused, `next_step` except terminal) match `data-model.md` exactly. |
| 4 | Contract ↔ sequence *(supporting)* | ✓ with notes — every `alt`/`opt` branch of F1–F9 maps to an outcome code or a §3.2 row; F10 maps to §4.1 (README format) + §8 (rubric ids). Notes: F4 paused-set wording differs (D3 → OQ-3); the name-override branch is not drawn (OQ-4). |

### Back-feed coverage

| AC | Contract |
|---|---|
| AC-01, AC-04 | §2.1 Q-DISAMBIG, Q-TYPE; §4.2 proposal |
| AC-02, AC-03 | §2.1 Q-DESCRIBE, Q-VAGUE; §4.1; §5.1; `start.description_vague` |
| AC-05 | §2.1 Q-TYPE rules |
| AC-06 | §4.2 plan; §6.2 `phases`, `first_command` |
| AC-07 | `start.cancelled` |
| AC-08, AC-08b | §1.3; §4.3; `start.not_saved_*` |
| AC-09 | §2.1 Q-NEAREST; `start.nearest_flow_declined`; §3.2 terminal row; `work.finished` |
| AC-10, AC-11 | §2.1 Q-FEATURE; §6.2 `linked_feature` |
| AC-12 | §6.1–§6.4; §7 start set |
| AC-13 | §3.1 step 6; §4.2 "never on the command line" |
| AC-14 | §3.2; §6.3 |
| AC-15 | §3.2 stop row; §6.4 `## Stop reason`; `work.stopped` |
| AC-16 | §3.2 Trackers |
| AC-17 | §1.4; §3.1 steps 1–3; `work.none`, `work.no_match` |
| AC-18 | §3.2 (pointer-bound append); §7 (only the bound work's files) |
| AC-19 | §4.1 shared row + README format |
| AC-20 | §8 codes as rubric ids |
| AC-21, AC-21b | §5.2, §5.3; Q-CREDENTIAL; E2 |
| AC-22 | §3.3; `work.feature_change` |
| AC-23 | §3.2 skip-alternative row; §6.3 `skip_reason: developer-choice` |
| AC-24 | §3.2 repeat row; §6.3 append-only |

All 26 ACs map to ≥ 1 contract element; every contract element maps to a US/AC, a SAD flow or an ADR.
Design-only abuse cases (spec §6.1, no AC by owner decision) are covered by §3.1 step 5 and §6.5.

## C. Open questions (upstream gaps — Save-as-OQ, owner = producing stage)

| # | Gap | Owner | Due |
|---|---|---|---|
| OQ-1 | AC-08b is silent on a too-vague description in a non-interactive run; the contract follows F5 (prints the menu). Add an explicit AC. | `clarify` | before the contract is finalized |
| OQ-2 | AC-14 says auto-skips are recorded "in this stage's own entry"; data-model decision 3 and the contract use separate `skipped` records. Reword AC-14 (F7 step 9 likewise). | `clarify` (spec), `sequences` (F7) | before the contract is finalized |
| OQ-3 | SAD §6 F4 step 16 and the "Flagged for later stages" note say the paused status is committed in its own set; ADR-0004 and the contract (D3) use one set. Align F4 + the note. | `sequences` | before the contract is finalized |
| OQ-4 | The `Q-APPROVE` → Change the name branch and the `start.name_taken` refusal appear in no §6 flow. Add an `alt` to F4. | `sequences` | before the contract is finalized |
| OQ-5 | ADR-0004 *Negative* says merge conflicts are resolved by "renumber the later ones"; SAD §8, ADR-0005 and the contract say "never renumbered". Amend ADR-0004's consequence line. | `design` | before the contract is finalized |
| OQ-6 | The pause-then-cancel path (`Q-PAUSE` → Cancel) has no AC (SAD §1 override 6). Add one, or accept as design-only. | `clarify` | before the contract is finalized |

## D. Closed data-model TBDs

- **TBD-1** (two plans with the same `feature`) — closed by D4: impossible; a typed name obeys the uniqueness rule.
- **TBD-2** (`state = active ⇔ pointer`) — closed by D1/A7: pointer wins; mismatch tolerated, never repaired by another work; `resume` reconciles.

## Lint

No OpenAPI document, so `spectral` does not apply. The YAML frontmatter examples in `cli.md` §6.2/§6.4 were parsed with a YAML loader (see the self-check).

## Self-check

The bidirectional drift check above is this skill's structural self-check. Structural add-ons:
frontmatter stamped on both files; every `§n` cross-reference in `cli.md` resolves to an existing
heading; YAML examples parse; no template comments copied.
