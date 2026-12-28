---
status: Draft
owner: "ansimov-work"
updated_at: "2026-12-28"
feature_size: "S"
contract_form: cli
---

# API sync report — refactor-flow

**Contract:** [`cli.md`](./cli.md), surface `cli` from `sad.md` `target_surfaces: [cli]`.
**Inputs read:** `spec.md` §4–§6 · `sad.md` §1–§12 · ADR-0001 to ADR-0003 · current `skills/task` and
`skills/_shared` · the `bug-flow` contract as the model for the layout.
**Not produced:** `openapi.yaml` (no HTTP surface), `events.md` (all flows are synchronous, SAD §6).
**Size / route:** S / quick.

**`data-model.md` is absent.** The route skipped it: there is no database and no migration. The fields of the
refactor record come from SAD §5, ADR-0001 and ADR-0003, which take the place of the existing schema here.

## Owner decisions (2026-12-28)

| # | Decision | Contract |
|---|---|---|
| A1 | a missing description counts towards the 3 questions before pin | §2 |
| A2 | a moved file has two lines under Files, because the shared hash command reads only the first path of a line | §8.2 |
| A3 | check ids `BC-NN` and `GC-NN`; a goal check has the number of its part | §8.2 |
| A4 | with `auto_commit: off` the printed commands build the same commits, first versions included | §7 |
| A5 | trailer `SDD-Refactor` on the first two commits, no `SDD-AC` and no `SDD-Task` | §7 |
| A6 | a run stopped inside pin keeps the proof of every check whose content is unchanged | §3.1, §3.2 |
| A7 | hashes of a tick keep 12 characters; all other object ids are complete | §8.2 |

## A. Field origins

| schema_path | origin | confidence |
|---|---|---|
| refactor.invocation forms | `tool-adapters.md` mapping table | high |
| refactor.argument and its six meanings | spec R7 "follows the table of `task`"; `task-rules.md` §Which record; F1 | high |
| invalid work files → `Q-DESCRIPTION` | `task-rules.md` §Which record, row 1 | high |
| older works in the feature flow | spec R9, AC-19, F7 | high |
| continue `open` · `done` · `split` · `moved-to-feature` | F1, F5 | high |
| `done` record, only the log record missing | `task-rules.md` §Which record | medium: F1 does not draw it |
| planning-only and non-interactive runs | `run-rules.md` §Run modes | high |
| no sub-agents | AC-17, F4; `run-rules.md` §Hosts without sub-agents | high |
| no git repository or no commit | SAD §2, F1 | high |
| `Q-RECORD` | `task-rules.md` §Which record, row 4 | medium: F1 does not draw it |
| `Q-DESCRIPTION`, `Q-DETAIL`, at most 3 | spec R1, §6, F1; A1 | high |
| `Q-FINDING`, `Q-LIMIT` | spec R6, F4; `run-rules.md` §Findings | high |
| steps and evidence | spec R1, R3, R4, F1–F6, SAD §5 | high |
| going back | spec R3, R7, F3–F5, SAD §5, ADR-0002, ADR-0003; A6 | high |
| what a check may do | spec R1, R3, R4, ADR-0002 | high |
| outcome codes | one per ending in spec §4.1 and F1–F6 | medium: names proposed here |
| `Credential-class text was removed from the description.` | AC-21, F1; `run-rules.md` §Masking | high |
| `Refactor record not saved: <reason>.` | `run-rules.md` §Run modes | high |
| list above a new record | `task-rules.md` §Which record | high |
| handoff | SAD §5 (`handoff.md` row), F6 | high |
| order of follow-ups below the pull request command | F6 | medium: F6 names them, the place is proposed here |
| a printed description has at least two words | AC-13; §1.2 row 5 | medium: follows from both, not stated |
| log record `finished` · none | spec R8, SAD §8, F6 | high |
| flow, stage, phase and routing | spec R9, AC-18, F7 | high |
| settings keys | `skills/task` Inputs; SAD §5 (`settings-file.md` row) | high |
| commit order and conditions | spec R8, F6 | high |
| commit trailer | A5, spec R8 | high |
| commit messages of record and work log | `skills/task` Ship; `work.md` §Commits | high |
| `auto_commit: off`, blocked commits | spec R8, F6; `skills/task` Ship; A4 | high |
| record.path | spec R7, SAD §5 | high |
| record.name | spec R7, SAD §8; `run-rules.md` §Names of new records | high |
| record.work, record.created_at | SAD §5; form from the task template | high |
| record.state | spec R7, SAD §5 (four values) | high |
| record.base | SAD §2, §5; `run-rules.md` §Files | high: never `none`, because git is required |
| record sections and hash line | SAD §5, ADR-0003 | high |
| line form of checks and parts | SAD §5 (content); A3 | medium: form proposed here |
| moved file | spec R7, SAD §5; A2 | high |
| `open break` line | F2, F5, SAD §5 Steps | medium: form proposed here |
| object ids | SAD §8, ADR-0001; A7 | high |
| validator checks | SAD §2, §5, AC-20 | high |

No element is without an origin.

## B. Drift checklist

| # | Point | Result |
|---|---|---|
| 1 | Command ↔ data *(core)* | ✓ every outcome reads or writes a named entity: refactor record, saved content, work files, code. The sections match SAD §5 one to one |
| 2 | Outcome code ↔ repo error definition *(core)* | ✓ no error registry found: a Markdown plugin. The codes are the contract's proposal |
| 3 | Validation ↔ constraint *(core)* | ✓ after D2 and D3: name, states, `base`, file kinds, part and question limits and the hash line match spec R1, R5, R7, SAD §5 and ADR-0003 |
| 4 | Contract ↔ sequence *(supporting)* | ✓ after D1, with a note: every branch of the main flow and F1–F7 maps to a rule or an outcome. Two contract branches taken from `task` are not drawn in F1: several open records, and a `done` record without its log record |

### Findings and how they were settled

| # | Finding | Owner stage | Result (2026-12-28) |
|---|---|---|---|
| D1 | pin changes the Behaviour checks section itself, and nothing said that this is no difference, so a stop inside pin would have lost the proofs (against US-04) | `design`, `sequences` | fixed in spec R7, SAD §5, F2, F5 and ADR-0003 (A6) |
| D2 | SAD §8 asked for complete ids, but the files of a part are named by the 12-character hashes of its tick | `design` | fixed in SAD §8 (A7). Tried with git: such an id reads the right content |
| D3 | spec R8 took the trailers from `task`; `SDD-Task` names a task, and `review` reads `SDD-AC` as criteria of a spec | `specify` | fixed in spec R8 (A5) |

### Coverage of the acceptance criteria

| Criterion | Contract |
|---|---|
| AC-01 | §3.1, §5.2, §6, §7, `refactor.done` |
| AC-02 | §3.1 pin, §3.3 |
| AC-02b | §3.1 record and pin, `refactor.cannot_pin` |
| AC-03 | §3.1 restructure, §3.3, §8.2 Reference edits |
| AC-04 | §3.3, `refactor.behaviour_would_change` |
| AC-05 | §3.3, §8.2 Behaviour checks and Saved content |
| AC-06 | `refactor.cannot_pin` |
| AC-07 | §3.1 record, `refactor.cannot_pin`, §9 BC-03 |
| AC-07b | §5.2, §8.2 Not pinned |
| AC-08 | §3.2 open break, `refactor.content_lost` |
| AC-09 | §3.2 first row, §9 |
| AC-10 | §3.2 a check differs from pin |
| AC-11 | §3.2 saved output is gone |
| AC-12 | `refactor.moved_to_feature` |
| AC-13 | `refactor.split`, §5.2 |
| AC-13b | §4 late split, §5.2, §8.2 Remaining refactors |
| AC-14 | §5.2 known bugs, §8.2 Behaviour checks |
| AC-15 | §2 rules, `Q-FINDING` |
| AC-16 | §7 row 1 |
| AC-17 | §1.4, `refactor.review_needs_fresh_session` |
| AC-18 | §6 The flow |
| AC-19 | §1.2 |
| AC-20 | §8.3; the behaviour of `task` and `fix` is checked by their evals |
| AC-21 | §5.1 |

All 24 criteria are covered. Every user story US-01 to US-08 has at least one of them.

## C. Open questions

None.

## Self-check

The drift check above is this skill's structural self-check. `spectral` does not apply without an OpenAPI file.
