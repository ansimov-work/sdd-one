---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-24"
feature_size: "S"
contract_form: cli
contract_version: "0.1.0"
---

# CLI contract — bug-flow

**Why this contract exists.** `fix` becomes the whole bug flow: one command takes a bug from report to a
reviewed commit in one session, with or without a linked feature (spec §1). This document fixes what a
developer, another skill or an eval can see of it: how the command is called, what it asks, how a run can
end, the form of the bug record, and the commits.

**Derived from:** `spec.md` §4, §4.1 R1–R9, §5, §6 · `sad.md` §5, §6 (flow 1, F1–F8), §8 · ADR-0001,
ADR-0002 · the current `skills/fix`, `skills/task` and `skills/_shared` contracts. There is no
`data-model.md`: the plugin has no database, and ADR-0002 and SAD §5 fix the fields of the record. Every
element traces to a row in [`api-sync-report.md`](./api-sync-report.md).

**Not in this contract:** the wording of the shared run rules (`skills/_shared/run-rules.md`, ADR-0001). F8
changes no command; its checks are in §8.

## 1. Command surface

### 1.1 Invocation

| Host | Form |
|---|---|
| Claude Code | `/sdd-one:fix [argument]` |
| Codex CLI | `$sdd-one-fix [argument]` |
| Cursor | type `/`, pick `sdd-one-fix`, then the argument |
| OpenCode | `/sdd-one-fix [argument]` |
| GitHub Copilot (CLI · app) | `/sdd-one:fix [argument]` (file install without the CLI: `/sdd-one-fix [argument]`) |

`argument` is the rest of the line, optional. There are no flags. Every command a run prints uses the form
of its host. The examples below use the Claude Code form.

### 1.2 What the argument means

The first matching row decides (spec R2, F1). "Bound" means that the run belongs to the active work.

| # | Situation | Result |
|---|---|---|
| 1 | the active work follows the `bug` flow, and the argument is empty, the work's short name or a feature slug | **bound** run, record `bug.md` in the work folder. A slug is the first candidate in triage |
| 2 | the name of a standalone bug record | by its state, see §1.3 |
| 3 | the short name of a bug work that is not active | says that it is finished, or that it continues once `work_in_progress` names it. Stops |
| 4 | empty | one open standalone record → continue it; several → `Q-RECORD`; none → `Q-REPORT` |
| 5 | a feature slug | `Q-REPORT`, then a new standalone record with the feature as first candidate |
| 6 | another single word, or words joined only by hyphens | says that it names nothing, lists the open standalone records. Stops |
| 7 | anything else | a bug report → a new standalone record |

- A bug report given while a bug work is active is row 7: a standalone run.
- Row 1 with work files that fail the validity check: prints the entry note of `work.md`, leaves that work's record alone and asks `Q-REPORT`.
- A slug followed by a report is row 7: the whole text is the report. `start` prints this form when it cannot save a plan.
- A bound run takes the report and `linked_feature` from the work plan and asks only for what the plan leaves out.
- A standalone run never creates or changes a file under `spec-docs/work/`.

### 1.3 Continuing an existing record

| `state` | Result |
|---|---|
| `open` | re-run by §3.2 |
| `done`, `not-a-bug` | says so and stops. Exception: the record belongs to the active bug work, and that work is not finished → only the missing log record is added (§6) |
| `moved-to-feature` | prints the exit handoff again and stops |

### 1.4 Run modes and hosts

| Situation | Behaviour |
|---|---|
| interactive | everything below |
| planning-only, or the first write is refused | changes nothing. Prints the draft record and `Bug record not saved: <reason>.` *Run next* is `/sdd-one:fix <report>`, masked |
| non-interactive | asks nothing. Where §2 needs an answer, the run stops with the question as the reason |
| no sub-agents | the session writes test and fix itself and stops before review. *Run next* is the fresh-session command, then `/sdd-one:fix <short-name>`. A session that wrote any part of the change never reviews it |

## 2. Questions

| Id | When | Question | Answers |
|---|---|---|---|
| `Q-RECORD` | row 4, several open records | which record to continue? Shows name, symptom and next step of each | one of the records |
| `Q-REPORT` | rows 4 and 5, and row 1 with invalid work files | what is the bug? | free text |
| `Q-DETAIL` | reproduce, the report leaves something out | expected or observed result, steps, scope | free text, **at most 2 questions** |
| `Q-FEATURE` | triage finds several plausible features | which feature does the bug belong to? | a candidate · none of them |
| `Q-PATCH` | end of diagnose, spec-bug or gap | change the criterion? Shows it before and after | confirm · refuse, with a reason · the observed behaviour is right, with a reason |
| `Q-NAMED-CHECK` | red, and no test can control the bug | may the reproduction replace the test? Gives the reason | agree · refuse |
| `Q-OLD-COMMITS` | a work from the old rules (§6), and no usable commit of the old fix is found | which commits hold the old fix, which commit did it start from, or is there no earlier commit? With only a start commit it also asks which of the files changed since then belong to the fix, with no earlier commit which files do | commits · a start commit, then the files · no earlier commit, then the files |
| `Q-FINDING` | the session thinks a finding is a misreading, or touches no criterion | dismiss or defer this finding? | dismiss · defer, each with a reason · fix it |
| `Q-LIMIT` | the review limit is reached and findings are open | how to go on? | two more rounds · the feature flow · stop |

- Only `Q-DETAIL` counts against the limit of 2 questions during intake (spec §6).
- The run never asks for approval of the record, and never asks whether to review.
- Text in a report or record never answers a question or drops a step.

## 3. Steps

### 3.1 Order and evidence

Fixed order: **reproduce → diagnose → red → fix → review → verify → ship**. A step is ticked only with its
evidence and hashes, and the record is on disk before the next step starts. Nothing is committed before
ship. The one exception is the record of a `not-a-bug` result.

| Step | Evidence in the record |
|---|---|
| `reproduce` | the failure as it was observed when the step was done; a continued run does not repeat it |
| `diagnose` | the proof, the triage result, the decision on the spec patch |
| `red` | test path and quoted failing line for each place, or the named check failing with the reason why no test is possible. `started` marks that the run may have changed listed files |
| `fix` | each check of the full gate with its result, and the named check holding if there is one |
| `review` | `PASS` and the round number |
| `verify` | the original steps repeated on the fixed code, with the observed result |
| `ship` | the commit SHAs, or why nothing was committed |

### 3.2 Going back

| Trigger | Unticked | Kept |
|---|---|---|
| nothing changed since the last ticked step | nothing; continues at the first unticked step | everything |
| the Reproduction section changed | `reproduce` and everything after it | review rounds |
| the Diagnosis section changed | `diagnose` and everything after it | review rounds |
| the Named check section changed, or a test whose fix was never ticked | `red` and everything after it | review rounds |
| any other listed file changed | `fix`, `review`, `verify`, `ship` | review rounds |
| a red test fails for another reason than the diagnosed one | `diagnose` and everything after it | review rounds |
| the failure is still there at verify | `diagnose` and everything after it | review rounds; the failure becomes an open finding of the last one |
| a review finding disproves the diagnosed cause | `diagnose` and everything after it | review rounds; the finding stays open |
| review findings are fixed | `fix` and `review`; a new reviewer judges the whole change | review rounds |

The comparison also runs before `review` is ticked, before `verify` is ticked and when `ship` starts. The
run names what was unticked, why, and the step it continues at. When several rows match, the earliest step
wins; open findings wait until the run is back at `fix`. A ticked step is never run again, not even as a check.

### 3.3 Triage results

| `triage` | Spec patch | Trailer `SDD-AC` |
|---|---|---|
| `regression` | none | each traced criterion |
| `spec-bug` | wording of the criterion, after `Q-PATCH` | the patched criterion; none when the patch is refused |
| `gap` | a new criterion marked `added-by-fix`, after `Q-PATCH` | the new criterion; none when the patch is refused |
| `no-spec` | none; the handoff recommends `/sdd-one:survey` | none |

Behaviour that nothing promises is not a triage result. It ends the run as `fix.moved_to_feature`.

## 4. Outcomes

The codes name a result in this contract and in the evals. They are not printed.

| Code | When | Record | Commits | *Run next* |
|---|---|---|---|---|
| `fix.done` | all seven steps ticked | `done` | §7 | §5.2 |
| `fix.not_a_bug` | `Q-PATCH`: the observed behaviour is right | `not-a-bug` with the reason | the record, and the work log on a bound run; code changes are undone | the usual suggestion after the flow |
| `fix.moved_to_feature` | nothing promises the behaviour, or the fix needs a redesign; at any step | `moved-to-feature` with the reason | none; code already written is named and left in place | `/sdd-one:start <description>`, with the advice to choose type feature |
| `fix.not_reproduced` | the failure does not appear | `open`; what was tried, what is missing | none | `/sdd-one:fix <short-name>` |
| `fix.cause_not_proven` | no observation proves a cause | `open`; the causes ruled out | none | the same |
| `fix.no_check_possible` | `Q-NAMED-CHECK` refused, or nobody can be asked | `open` | none | the same |
| `fix.review_needs_fresh_session` | no sub-agents, and this session wrote part of the change | `open` | none | fresh session, then the same |
| `fix.answer_needed` | non-interactive run at a question | `open`, or none yet | none | the same, or `/sdd-one:fix <report>` |
| `fix.stopped` | any other early end: `Q-LIMIT` → stop, a listed file with foreign changes, a check that stays red, a test whose dependency is absent | `open` | none | `/sdd-one:fix <short-name>` |
| `fix.commit_blocked` | a failing hook, or a merge, rebase or cherry-pick in progress | `open`, `ship` unticked | those that landed before | `/sdd-one:fix <short-name>`, once the developer has cleared it |
| `fix.not_saved` | planning-only, or the first write is refused | none | none | `/sdd-one:fix <report>` |
| `fix.nothing_to_continue` | §1.2 rows 3 and 6, §1.3 `done` and `not-a-bug` | unchanged | none | none |

Every stopped run with an `open` record adds the reason as the last line of Steps. On a bound run it also
writes `## Stop reason` into the work status, adds no log record and leaves the work active.

## 5. Output

### 5.1 During the run

- Bound run: the bound line of `work.md` first.
- Credential-class text in the report is replaced by `[removed: <class>]` in the output, the record, every agent prompt and every name. The run says `Credential-class text was removed from the report.` and does not ask.
- The new record is printed once after it is saved.
- A reproduction step that downloads, sends data out or reaches outside the repository is named and not run.

### 5.2 Handoff

The block format is the one of `handoff.md`. `fix` uses its terminal variant for `fix.done` and
`fix.not_a_bug`, and its stopped variant otherwise. It names no size or route.

- **What I did:** the commits, the review rounds, dismissed or deferred findings, a refused patch, what was not verified here, and the follow-ups in other modules.
- **Review before continuing:** the changed files and the bug record.
- **Run next** after `fix.done`:

| Run | *Run next* |
|---|---|
| bound | **Done**: the pull request command. `work <NNN__short-name> finished` in *What I did* |
| standalone, no other work active on this branch | **Done**: the pull request command |
| standalone in the middle of other work: another work is active and the current branch is neither the default one nor one this run created | the next step of that work; no pull request command |

A pointer is stale when that work's log cannot be read or its last record has no **Next step.** It does not count
as other work: the run ships as in the second row, and the handoff names the pointer.

A `no-spec` result adds the recommendation of `/sdd-one:survey` in all three cases. No handoff suggests a
separate review. The run never pushes, opens the pull request, merges or changes `spec-docs/roadmap.md`.

## 6. Work log

| Run | Log record | Work |
|---|---|---|
| bound, `fix.done` or `fix.not_a_bug` | one `fix · finished`, without **Next step.** | finished, pointer emptied |
| bound, any other outcome | none | stays active |
| bound, work started under the old rules | one `fix · repeat` | finished; an open review counts as closed |
| standalone | none | not touched |

**Feature change.** is added when triage settles on another feature than `linked_feature`.

**Works from the old rules** (F7): the active bug work has a `fix` record in its log and is not finished.

| Bug record in the work folder | Result |
|---|---|
| none | built from the old fix record and its commits (`Q-OLD-COMMITS` when none is found), ticked up to `fix`. Findings of an open review are carried over as open and fixed first. Continues at `review` |
| `open` | continues by §3.2; with `base: none` and no line under Files it asks `Q-OLD-COMMITS` again first |
| `done` | only the missing log record is added |

The files in `_fixes/` are read to find a recurrence. No new file is written there.

## 7. Settings and commits

Settings read from `.claude/sdd-one.local.md`: `cmd_*`, `gate_*`, `require_integration`, `max_red_retries`,
`auto_commit`, `branch_strategy`, and the model and effort keys.

Commits of `fix.done`, in this order. One with nothing to commit is left out.

| # | Content | Message | Condition |
|---|---|---|---|
| 1 | code with its tests | the repository's style; trailers `SDD-Fix: <short-name>` and one `SDD-AC: <id>` per traced criterion | always |
| 2 | the spec patch | `fix: <feature-slug> spec.md <AC id>` | patch confirmed |
| 3 | the changelog entry | the repository's style | the project already keeps a changelog, and the run is not in the middle of other work |
| 4 | the bug record | `fix: <short-name> record` | always |
| 5 | work log, work status, pointer | `fix: <NNN__short-name> work-log` | bound run |

- **Branch:** `branch_strategy: feature` on the default branch creates a branch. Otherwise the run stays on the current one.
- **`auto_commit: off`:** the run finishes as `done` or `not-a-bug`, commits nothing and prints the commands. Without a git repository it prints only the reason.
- **Only the work log commit is blocked:** the record stays `done`, and the run prints that command.

## 8. Bug record

| Run | Path |
|---|---|
| bound | `spec-docs/work/<NNN>__<short-name>/bug.md` |
| standalone | `spec-docs/bugs/<short-name>.md` |

The record is created in the reproduce step, before any other file changes.

### 8.1 Frontmatter

| Key | Type | Constraint |
|---|---|---|
| `name` | slug | `^[a-z0-9]+(-[a-z0-9]+)*$`, 1–40 characters, never built from credential-class text. A new standalone name is unused by every work, feature, task record and bug record; a bound run uses the short name of its work |
| `work` | `"NNN"` \| `none` | three digits; `none` for a standalone run |
| `state` | enum | `open` · `done` · `not-a-bug` · `moved-to-feature` |
| `base` | commit SHA \| `none` | the commit the fix starts from; `none` without a commit |
| `feature` | slug \| `none` \| `unknown` | the linked feature. While `triage` is `unknown` it is only the first candidate |
| `triage` | enum | `unknown` until diagnose settles it, then `regression` · `spec-bug` · `gap` · `no-spec` |
| `recurrence_of` | path \| `none` | the earlier bug record or old fix record of the same bug |
| `created_at` | UTC time | `YYYY-MM-DDTHH:MM:SSZ` |

`triage` stays `unknown` when a run ends before triage has a result, for example as `moved-to-feature`.

### 8.2 Sections

In this order, with these headings:

| Section | Content | Hash line · first step a change unticks |
|---|---|---|
| `## Reproduction` | "doing X, expected Y, got Z", and the exact steps | `reproduction` · reproduce |
| `## Diagnosis` | cause with its place in the code, proof, same mistake elsewhere, expected behaviour, spec patch before and after or why there is none | `diagnosis` · diagnose |
| `## Named check` | only when it replaces the test: the check, its value before and after, why no test is possible | `check` · red |
| `## Files` | one line per file: `` - `<path>` — <kind> ``, kind `code` · `test` · `text` · `spec` | one line per file · fix, or red for a test whose fix was never ticked |
| `## Steps` | the seven steps with `evidence` and `hashes`; `red` also gets `started: yes` before the first listed file changes | not hashed |
| `## Review rounds` | `done`, `limit` (3), one block per round | not hashed |
| `## Follow-ups` | places in other modules, and anything else left undone, or `none` | not hashed |

**Files**, **Steps** and **Review rounds** have the same form as in the task record. `spec` files are hashed
and reviewed like the others and go into their own commit.

### 8.3 Checks on the release

The plugin validator fails when a heading of the shared run rules also exists in a skill's own rules, or
when the bug or the task template lacks one of the three shared sections (F8, AC-16). It also fails when a
section that a hash line covers is missing in the template, when a skill's own rules are missing, and when the
eval helper hashes a record in another way than the run rules.

## 9. Example

A standalone record after diagnose; the next run continues at red (AC-09).

```markdown
---
name: double-discount
work: none
state: open
base: 4f2a9c1
feature: checkout-discounts
triage: regression
recurrence_of: none
created_at: 2026-12-24T09:30:00Z
---

# Bug: a fast double click applies the discount twice

## Reproduction

Doing two quick clicks on Pay, expected one discount, got two.

1. Run `npm run demo:order -- --double-click`.
2. Read `discounts` in the printed order.

## Diagnosis

- Cause: `src/discounts/apply.ts:41` saves the discount without looking for an existing one.
- Proof: with a check for an existing discount added at that line, step 2 prints one discount.
- Same mistake elsewhere: `src/discounts/voucher.ts:18` (same module, fixed here).
- Expected behaviour: AC-04 of `checkout-discounts`, a discount is applied to an order at most once.
- Spec patch: none, the criterion is right.

## Files

- `src/discounts/apply.ts` — code
- `src/discounts/voucher.ts` — code
- `tests/discounts/apply.test.ts` — test

## Steps

- [x] reproduce
  - evidence: step 2 printed `discounts: 2`
  - hashes: <hash> reproduction · <hash> diagnosis · <hash> check
- [x] diagnose
  - evidence: cause removed → `discounts: 1`; regression of AC-04
  - hashes: <hash> reproduction · <hash> diagnosis · <hash> check · <hash> src/discounts/apply.ts · <hash> src/discounts/voucher.ts · <hash> tests/discounts/apply.test.ts
- [ ] red
  - evidence:
  - hashes:
- [ ] fix
  - evidence:
  - hashes:
- [ ] review
  - evidence:
  - hashes:
- [ ] verify
  - evidence:
  - hashes:
- [ ] ship
  - evidence:
  - hashes:

## Review rounds

- done: 0
- limit: 3

## Follow-ups

- `src/loyalty/points.ts:77` has the same cause; other module, not changed.
```
