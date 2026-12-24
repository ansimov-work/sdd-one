---
status: Draft
owner: "ansimov-work"
updated_at: "2026-12-24"
feature_size: "S"
contract_form: cli
---

# API sync report — bug-flow

**Contract:** [`cli.md`](./cli.md), surface `cli` from `sad.md` `target_surfaces: [cli]`.
**Inputs read:** `spec.md` §4–§6 · `sad.md` §5, §6 flow 1 and F1–F8, §8 · ADR-0001, ADR-0002 · current
`skills/fix`, `skills/task`, `skills/_shared`.
**Not produced:** `openapi.yaml` (no HTTP surface), `events.md` (all flows are synchronous, SAD §6).
**Size / route:** S / quick.

**`data-model.md` is absent.** The owner skipped it: there is no database and no migration. The fields of the
bug record come from ADR-0002, SAD §5 and spec R2, which take the place of the existing schema here.

## Owner decisions (2026-12-24)

| # | Decision | Contract |
|---|---|---|
| A1 | `triage` is `unknown` until diagnose settles it; `feature` is only a candidate until then | §8.1 |
| A2 | running `fix` on a `moved-to-feature` record prints the exit handoff again and stops, as in `task` | §1.3 |
| A3 | several plausible features → the run asks; this does not count against the 2 intake questions | §2 `Q-FEATURE` |
| A4 | every `no-spec` run recommends `survey` | §5.2 |
| A5 | commit messages for the spec patch and the record | §7 |

## A. Field origins

| schema_path | origin | confidence |
|---|---|---|
| fix.argument and its seven meanings | spec R2, F1 | high |
| fix.invocation forms | `tool-adapters.md` mapping table | high |
| slug followed by a report is a report | spec R2 line 7; `skills/start` prints this form | medium: follows from the rules, not stated |
| invalid work files → `Q-REPORT` | `task` run rules §Which record; `work.md` §Entry check | medium: from the rules to be shared |
| continue `open` · `done` · `not-a-bug` | spec R2, F1, F5 | high |
| `done` record, only the log record missing | spec R9, F7; `task` run rules §Which record | high |
| continue `moved-to-feature` | A2 | medium: no flow draws it (OQ-2) |
| planning-only and non-interactive runs | `task` run rules §Run modes; spec R2 takes over the stops | medium: `Bug record not saved` is proposed here |
| no sub-agents | spec R6, AC-13, F4 | high |
| `Q-RECORD`, `Q-REPORT` | spec R2, F1 | high |
| `Q-DETAIL`, at most 2 | spec R3, §6, F2 | high |
| `Q-FEATURE` | `skills/fix/references/triage.md`; A3 | medium: no flow draws it (OQ-3) |
| `Q-PATCH`, three answers | spec R4, AC-08, AC-15c, F2 | high |
| `Q-NAMED-CHECK` | spec R5, AC-14, F3 | high |
| `Q-OLD-COMMITS` | review of 2026-12-24; `bug-rules.md` §Works from the old rules | medium: no flow draws it |
| `Q-FINDING`, `Q-LIMIT` | spec R6, F4; `task` run rules §Findings | high |
| steps and evidence | spec R1, F2–F6 | high |
| going back | spec R1, F3–F5, SAD §5 table, ADR-0002 | high |
| `triage` results and trailers | spec R4, R8; `skills/fix` | high |
| outcome codes | one per ending in spec §4.1 and F1–F7 | medium: names proposed here |
| `Credential-class text was removed from the report.` | AC-17, F1; wording from `task` | medium: wording |
| handoff per run | spec R8, AC-12, F6 | high |
| `survey` recommendation | spec R4; A4 | medium: F6 draws it for one run type only (OQ-4) |
| log record `finished` · `repeat` · none | spec R9, F2, F6, F7 | high |
| works from the old rules | spec R9, AC-15, AC-15b, F7 | high |
| settings keys | `skills/task` Inputs; SAD §5 (`settings-file.md` row) | high |
| commit order and conditions | spec R8, F6 | high |
| commit trailers | spec R8 | high |
| commit messages | A5; `skills/fix`, `skills/task`, `work.md` §Commits | medium: the spec fixes only trailers |
| `auto_commit: off`, blocked commits | spec R8 "as in `task`", F6; `skills/task` Ship | high |
| record.path | spec R2, SAD §5 | high |
| record.name | spec R2, SAD §8 | high |
| record.work | SAD §5; form from the task template | high |
| record.state | spec R2 (four values) | high |
| record.base | spec R2; `none` from the task template | high |
| record.feature | spec R2 (slug or `none`); `unknown` from A1 | medium: OQ-1 |
| record.triage | spec R4 (four values); `unknown` from A1 | medium: OQ-1 |
| record.recurrence_of | spec R2, SAD §5; form from the current fix record | high |
| record.created_at | SAD §5; form from the task template | high |
| record sections and hash lines | SAD §5, ADR-0002 | high |
| file kinds with `spec` | SAD §5 | high |
| validator checks | SAD §5, F8, AC-16 | high |

No element is without an origin.

## B. Drift checklist

| # | Point | Result |
|---|---|---|
| 1 | Command ↔ data *(core)* | ✓ every outcome reads or writes a named entity: bug record, work files, spec, code. The fields match SAD §5 one to one |
| 2 | Outcome code ↔ repo error definition *(core)* | ✓ no error registry found: a Markdown plugin. The codes are the contract's proposal |
| 3 | Validation ↔ constraint *(core)* | ✓ name pattern and length, states, triage results, file kinds and hash lines match spec R2, R4, SAD §5 and ADR-0002. `unknown` is an addition by A1 |
| 4 | Contract ↔ sequence *(supporting)* | ✓ with notes: every branch of flow 1 and F1–F7 maps to a rule or an outcome; F8 maps to §8.3. Three contract branches are not drawn (OQ-2, OQ-3, OQ-4) |

### Coverage of the acceptance criteria

| Criterion | Contract |
|---|---|
| AC-01 | §3.1, §5.2, §6, §7, `fix.done` |
| AC-02 | `fix.not_reproduced` |
| AC-03 | `fix.cause_not_proven` |
| AC-04 | §3.1 red, §5.2 follow-ups, §8.2 Follow-ups |
| AC-05 | §3.2 failure still there at verify |
| AC-06 | §3.3 `no-spec`, §8 standalone path |
| AC-07 | §2 rules, §3.1 |
| AC-08 | `Q-PATCH`, §3.3 |
| AC-09 | §3.2 first row, §9 |
| AC-10 | §3.2 other listed file |
| AC-11 | `fix.moved_to_feature` |
| AC-12 | §1.2 rows 5 and 7, §5.2 third row, §7 row 3 |
| AC-13 | §1.4, `fix.review_needs_fresh_session` |
| AC-14 | `Q-NAMED-CHECK`, `fix.no_check_possible`, §8.2 Named check |
| AC-15, AC-15b | §6 works from the old rules |
| AC-15c | `Q-PATCH`, `fix.not_a_bug` |
| AC-16 | §8.3 |
| AC-17 | §5.1 |

All 19 criteria are covered. Every user story US-01 to US-07 has at least one of them.

## C. Open questions

The contract already follows the owner decisions. The rows name the document that should catch up.

**All five are settled (2026-12-24).** OQ-1: `sad.md` §5, «Bug record». OQ-2: F1. OQ-3: F2. OQ-4: F6. OQ-5:
`bug-rules.md`, «Works from the old rules».

| # | Gap | Owner | Due |
|---|---|---|---|
| OQ-1 | SAD §5 gives no value for `triage` and `feature` before diagnose; add `unknown` (A1) | `design` | before the contract is finalized |
| OQ-2 | F1 has no branch for a `moved-to-feature` record (A2) | `sequences` | before the contract is finalized |
| OQ-3 | F2 has no branch for several plausible features (A3) | `sequences` | before the contract is finalized |
| OQ-4 | F6 recommends `survey` only on a standalone run without other work (A4) | `sequences` | before the contract is finalized |
| OQ-5 | which step a run from the old rules starts at when the old fix record lacks something, such as the exact steps (flagged in SAD §6) | `tasks` | before `bug-rules.md` is written |

The other point flagged in SAD §6 is settled as proposed there: a `done` bug record in a work that is not
finished means that only the log record is missing (§1.3, §6).

## Self-check

The drift check above is this skill's structural self-check. `spectral` does not apply without an OpenAPI file.
