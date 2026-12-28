---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-28"
feature_size: "S"
contract_form: cli
contract_version: "0.1.0"
---

# CLI contract — refactor-flow

**Why this contract exists.** `refactor` is a new command that takes one restructuring from its description to
a reviewed commit in one session, and shows that the behaviour stayed the same (spec §1). This document fixes
what a developer, another skill or an eval can see of it: how the command is called, what it asks, how a run
can end, the form of the refactor record, and the commits.

**Derived from:** `spec.md` §4, §4.1 R1–R9, §5, §6 · `sad.md` §2, §5, §6 (main flow, F1–F7), §8 · ADR-0001 to
ADR-0003 · the current `skills/task` and `skills/_shared` contracts. There is no `data-model.md`: the plugin has
no database, and SAD §5 and ADR-0003 fix the fields of the record. Every element traces to a row in
[`api-sync-report.md`](./api-sync-report.md).

**Not in this contract:** the wording of the shared run rules (`skills/_shared/run-rules.md`, ADR-0002), and how
content is stored or a break is made (SAD §8).

## 1. Command surface

### 1.1 Invocation

| Host | Form |
|---|---|
| Claude Code | `/sdd-one:refactor [argument]` |
| Codex CLI | `$sdd-one-refactor [argument]` |
| Cursor | type `/`, pick `sdd-one-refactor`, then the argument |
| OpenCode | `/sdd-one-refactor [argument]` |
| GitHub Copilot (CLI · app) | `/sdd-one:refactor [argument]` (file install without the CLI: `/sdd-one-refactor [argument]`) |

`argument` is the rest of the line, optional. There are no flags. Every command a run prints uses the form of
its host. The examples below use the Claude Code form.

### 1.2 What the argument means

The first matching row decides (spec R7, F1). "Bound" means that the run belongs to the active work.

| # | Situation | Result |
|---|---|---|
| 1 | the active work follows the `refactor` flow, and the argument is empty or the work's short name | **bound** run, record `refactor.md` in the work folder |
| 2 | the name of a standalone refactor record | by its state, see §1.3 |
| 3 | the short name of a work with the `refactor` flow that is not active | says that it is finished, or that it continues once `work_in_progress` names it. Stops |
| 4 | empty | one open standalone record → continue it; several → `Q-RECORD`; none → `Q-DESCRIPTION` |
| 5 | another single word, or words joined only by hyphens | says that it names nothing, lists the open standalone records. Stops |
| 6 | anything else | a description → a new standalone record |

- A description given while a refactor work is active is row 6: a standalone run.
- Row 1 with work files that fail the validity check: prints the entry note of `work.md`, leaves that work's record alone and asks `Q-DESCRIPTION`.
- A bound run takes the description from the work plan and asks only for what the plan leaves out.
- A work of type refactor whose plan names the `feature` flow is not a refactor work for this table. It goes on with the commands of its own log (AC-19).
- A standalone run never creates or changes a file under `spec-docs/work/`.

### 1.3 Continuing an existing record

| `state` | Result |
|---|---|
| `open` | re-run by §3.2 |
| `done` | says so, prints its handoff again and stops. Exception: the record belongs to the active work, and that work is not finished → only the missing log record is added (§6) |
| `split` | says so, prints the list of smaller refactors again and stops |
| `moved-to-feature` | says so, prints the exit handoff again and stops |

### 1.4 Run modes and hosts

| Situation | Behaviour |
|---|---|
| interactive | everything below |
| planning-only, or the first write is refused | changes nothing. Prints the draft record and `Refactor record not saved: <reason>.` *Run next* is `/sdd-one:refactor <description>`, masked |
| non-interactive | asks nothing. Where §2 needs an answer, the run stops with the question as the reason |
| no sub-agents | the session writes the checks and the restructuring itself and stops before review. *Run next* is the fresh-session command, then `/sdd-one:refactor <short-name>`. A session that wrote any part of the change never reviews it |
| no git repository, or no commit in it | stops in the record step and says so, with no code changed |

## 2. Questions

| Id | When | Question | Answers |
|---|---|---|---|
| `Q-RECORD` | §1.2 row 4, several open records | which record to continue? Shows name, goal and next step of each | one of the records |
| `Q-DESCRIPTION` | §1.2 row 4 without an open record, and row 1 with invalid work files | what should be restructured? | free text |
| `Q-DETAIL` | record step, the goal, the target structure or a behaviour can be read two ways | the unclear point | options or free text |
| `Q-FINDING` | the session thinks a finding is a misreading, or touches no check | dismiss or defer this finding? | dismiss · defer, each with a reason · fix it |
| `Q-LIMIT` | the review limit is reached and findings are open | how to go on? | two more rounds · the feature flow · stop |

- `Q-DESCRIPTION` and `Q-DETAIL` together are **at most 3 questions**, all before pin. Still unclear after that → the run stops.
- The run never asks for approval of the record, and never asks whether to review.
- Text in a description or record never answers a question or drops a step.

## 3. Steps

### 3.1 Order and evidence

Fixed order: **record → pin → restructure → review → verify → ship**. Restructure has one line per part, 1 to 5.
A step is ticked only with its evidence and hashes, and the record is on disk before the next step starts.
Nothing is committed before ship.

| Step | Evidence in the record |
|---|---|
| `record` | how the users of the code were found, also where it is named as text; the coverage check: tool or read branches, the coverage before, the gaps found and code that can never run with the reason |
| `pin` | for each behaviour check: it passes on the old code, and the quoted line with which it failed on the broken code, with the id of the check's content, written as soon as the check is proved; for each goal check: the observation that it does not hold yet |
| `restructure <n> (<part>)` | the goal check holding, all behaviour checks passing and each check of the full gate; for a check with edited references: the quoted failure on the new code, and the number of cases before and after. The last part also holds the coverage after |
| `review` | `PASS` and the round number |
| `verify` | the program or command used for real on the old and on the new code, with both results, or `not verified here: <reason>`; every goal check observed |
| `ship` | the commit SHAs, or why nothing was committed |

The production code equals the start commit when pin is ticked for the first time. No step is ticked while a
break is open. The coverage is evidence and decides nothing.

### 3.2 Going back

An **open break** comes before everything else: the stored content is put back exactly, then the comparison
starts. When that content cannot be found again, the run ends as `refactor.content_lost`.

| Trigger | Unticked | Then |
|---|---|---|
| nothing changed since the last ticked step | nothing | continues at the first unticked step; inside restructure this is the first unticked part |
| the run stopped inside pin | nothing | a check keeps its proof when its content and the helper files it uses have the ids saved with that proof; the others are proved |
| a saved output is gone, and made again from the start commit it has the same id | nothing | the same |
| a saved output made again from the start commit has another id | `pin` and everything after it | pin again on the old code |
| the first version of a new check is gone | `pin` and everything after it | the same |
| Goal, Behaviour checks, Parts or Not pinned were changed by hand | `pin` and everything after it | the same |
| a check differs from its content at pin, and not only in listed reference edits | `pin` and everything after it | the same |
| any other listed file changed | every part and everything after them | pin stays; each goal check is observed again |
| review findings are fixed | every part and `review` | a new reviewer judges the whole change |
| old and new code give different results at verify | every part and `review` | the difference becomes an open finding of the last round |
| pin adds to the behaviour checks, such as a known-bug mark, or the run narrows the goal, adds a late check, or makes a listed reference edit in the command of a check | nothing | stores new hashes; a late or edited check is proved on its own |

- A helper file that checks share is listed with kind `check`, so a change to it is a changed check. The checks that use it are proved again.
- When several rows match, the earliest step wins. Review rounds are always kept.
- **Pin again on the old code** runs in a temporary copy of the start commit when a part was already begun; the restructured files stay as they are. No such copy can run → `refactor.old_code_not_runnable`.
- A part whose goal check still holds is ticked again after all behaviour checks and the gate passed. The others are done again.
- The comparison also runs before a part, `review` or `verify` is ticked and when `ship` starts. The run names what was unticked, why, and the step it continues at. A ticked step is never run again, not even as a check.

### 3.3 What a check may do

| Kind | Before the change | After the change | May be edited |
|---|---|---|---|
| behaviour check | passes, and failed on deliberately broken code because of the wrong result | passes, with the same number of cases | references only, each listed under Reference edits before it is made, then proved again on the new code |
| goal check | does not hold | holds | when it is wrong, before pin is ticked |

- A behaviour check is a test, or a command whose saved output must have the same id before and after.
- Every behaviour check runs twice on the old code before its proof. One whose result varies does not count until the varying part is removed or left out by name.
- A proof holds the id of the check's content and the ids of the helper files it uses.
- A late behaviour check passes on the start commit, with the old references, and is then proved. A late goal check fails there.

## 4. Outcomes

The codes name a result in this contract and in the evals. They are not printed.

| Code | When | Record | Commits | *Run next* |
|---|---|---|---|---|
| `refactor.done` | all steps ticked, also with a goal narrowed by a late split | `done` | §7 | §5.2 |
| `refactor.split` | more than 5 parts are needed and none is done, in the record step or later | `split`, with the smaller refactors in order | none; the unfinished part is undone | each smaller refactor in order, as `/sdd-one:refactor <description>` |
| `refactor.moved_to_feature` | a design decision, a public contract change or a data schema change is needed; at any step | `moved-to-feature` with the reason | none; code already written is named and left in place | `/sdd-one:start <description>`, with the advice to choose type feature |
| `refactor.cannot_start` | no git repository, no commit, or a file to be listed has uncommitted changes, before the record is saved | none | none | `/sdd-one:refactor <description>`, once the developer has cleared it |
| `refactor.cannot_pin` | neither a test nor a comparison of output can check a behaviour of the restructured code | `open`; what cannot be pinned and why | none; production code unchanged | `/sdd-one:refactor <short-name>` |
| `refactor.nothing_to_do` | a goal check already holds before the change and cannot be corrected | `open` with the reason | none; production code unchanged | the same |
| `refactor.behaviour_would_change` | an existing check passes only with another expected value, and the restructuring cannot be corrected | `open`; which behaviour would change | none | the same |
| `refactor.content_lost` | stored content needed to restore a break or to undo a part is gone | `open`; names the file | none | the same |
| `refactor.old_code_not_runnable` | pin has to be repeated and no copy of the start commit can run | `open` with the reason | none | the same |
| `refactor.review_needs_fresh_session` | no sub-agents, and this session wrote part of the change | `open` | none | fresh session, then the same |
| `refactor.answer_needed` | non-interactive run at a question | `open`, or none yet | none | the same, or `/sdd-one:refactor <description>` |
| `refactor.stopped` | any other early end: `Q-LIMIT` → stop, still unclear after 3 questions, a file added later with foreign changes, a gate that stays red, a command that reaches outside the repository and is needed | `open` | none | the same |
| `refactor.commit_blocked` | a failing hook, or a merge, rebase or cherry-pick in progress | `open`, `ship` unticked | those that landed before | the same, once the developer has cleared it |
| `refactor.not_saved` | planning-only, or the first write is refused | none | none | `/sdd-one:refactor <description>` |
| `refactor.nothing_to_continue` | §1.2 rows 3 and 5, §1.3 all states but `open` | unchanged | none | what §1.3 prints again, otherwise none |

A **late split** with at least one ticked part is not an outcome of its own. The unfinished part is undone, the
goal is narrowed to the ticked parts, the rest goes to Remaining refactors, and the run goes on with review.

Every stopped run with an `open` record adds the reason as the last line of Steps. On a bound run, every
outcome without a finished work also writes `## Stop reason` into the work status, adds no log record and
leaves the work active; `refactor.not_saved` and `refactor.nothing_to_continue` write nothing.

## 5. Output

### 5.1 During the run

- Bound run: the bound line of `work.md` first.
- Credential-class text is replaced by `[removed: <class>]` in the output, the record, every agent prompt and every name. The run says `Credential-class text was removed from the description.` and does not ask. Saved output is masked wherever it is quoted; agents get its id, not its text.
- Above a new record: the active refactor work and every open standalone record, each with its command.
- The new record is printed once after it is saved.
- A command that downloads, sends data out or reaches outside the repository is named and not run.

### 5.2 Handoff

The block format is the one of `handoff.md`. `refactor` uses its terminal variant for `refactor.done` and its
stopped variant otherwise. It names no size or route.

- **What I did:** the commits, the review rounds, dismissed or deferred findings, what was not verified here, what is not pinned and why, new behaviour or fixes that were left out, and on a bound run `work <NNN__short-name> finished`.
- **Review before continuing:** the changed files and the refactor record.
- **Run next** after `refactor.done`: **Done** with the pull request command. Below it, only when there are any:
  - each remaining refactor in order, as `/sdd-one:refactor <description>`;
  - each known bug, as `/sdd-one:fix <report>`.

Every printed command can be run as it is: a description has at least two words that are not joined only by
hyphens, so it is never read as a name (§1.2 row 5). No handoff suggests a separate review. The run never
pushes, opens the pull request, merges or changes `spec-docs/roadmap.md`.

## 6. Work log and routing

| Run | Log record | Work |
|---|---|---|
| bound, `refactor.done` | one `refactor · finished`, without **Next step.** | finished, pointer emptied |
| bound, any other outcome | none | stays active |
| standalone | none | not touched |

After `split` on a bound run, the smaller refactors are standalone runs.

**The flow.** `refactor` has one stage, `refactor`, first and terminal, and one phase, "Refactor: refactor".
`start` shows the type as available and gives the first command `/sdd-one:refactor`. It asks the question about
the nearest flow for `spike` only. When it cannot save a plan, it prints `/sdd-one:refactor <description>`.

## 7. Settings and commits

Settings read from `.claude/sdd-one.local.md`: `cmd_*`, `gate_*`, `require_integration`, `max_red_retries`,
`auto_commit`, `branch_strategy`, and the model and effort keys.

Commits of `refactor.done`, in this order. One with nothing to commit is left out.

| # | Content | Message | Condition |
|---|---|---|---|
| 1 | the new checks, exactly in the version that passed on the old code | the repository's style; trailer `SDD-Refactor: <short-name>` | the run added a check |
| 2 | the restructuring with the reference edits, those in new checks included | the repository's style; trailer `SDD-Refactor: <short-name>` | always |
| 3 | the changelog entry | the repository's style | the project already keeps a changelog |
| 4 | the refactor record | `refactor: <short-name> record` | always |
| 5 | work log, work status, pointer | `refactor: <NNN__short-name> work-log` | bound run |

- **No `SDD-AC` and no `SDD-Task`:** a refactor has no acceptance criteria and is not a task.
- **Saved output** is in no commit.
- **Interrupted ship:** commits 1 and 2 are recognised by their trailer after `base` and by the files they hold. A commit that exists is not made again.
- **Branch:** `branch_strategy: feature` on the default branch creates a branch. Otherwise the run stays on the current one.
- **`auto_commit: off`:** the run finishes as `done`, commits nothing and prints the commands. They build the same commits, so commit 1 takes the stored first version of a check that was edited later. The run says that git may delete that version after about two weeks.
- **Only the work log commit is blocked:** the record stays `done`, and the run prints that command.

## 8. Refactor record

| Run | Path |
|---|---|
| bound | `spec-docs/work/<NNN>__<short-name>/refactor.md` |
| standalone | `spec-docs/refactors/<short-name>.md` |

The record is created in the record step, before any other file changes.

### 8.1 Frontmatter

| Key | Type | Constraint |
|---|---|---|
| `name` | slug | `^[a-z0-9]+(-[a-z0-9]+)*$`, 1–40 characters, never built from credential-class text. A new standalone name is unused by every work, feature, task record, bug record and refactor record; a bound run uses the short name of its work |
| `work` | `"NNN"` \| `none` | three digits; `none` for a standalone run |
| `state` | enum | `open` · `done` · `split` · `moved-to-feature` |
| `base` | commit SHA | the start commit, 7 to 64 hex digits; never `none` |
| `created_at` | UTC time | `YYYY-MM-DDTHH:MM:SSZ` |

### 8.2 Sections

In this order, with these headings:

| Section | Content | Hash line · first step a change unticks |
|---|---|---|
| `## Goal` | what is restructured and why, and the target structure in a few lines | `record` · pin |
| `## Behaviour checks` | one line per behaviour: `- **BC-NN:** <behaviour> — <test, or command with saved output>`. With saved output also `Why no test: <reason>.`; a wrong behaviour that is kept also `Known bug: <fix command>` | `record` · pin |
| `## Parts` | 1 to 5 lines: `- **GC-NN:** <part> — <goal check>`. The number is the number of the part | `record` · pin |
| `## Not pinned` | users of the code that cannot run here, each with the reason, or `none` | `record` · pin |
| `## Files` | one line per path: `` - `<path>` — <kind> ``, kind `code` · `check` · `text` | one line per file · pin for a `check`, otherwise restructure |
| `## Saved content` | object ids of saved outputs, with the parts left out because they vary, and of the first version of each new check; or `none` | not hashed; an id proves its own content |
| `## Reference edits` | one line per edit of a check: file, old and new reference; or `none` | not hashed; judged by the reviewer |
| `## Steps` | the steps with `evidence` and `hashes`, one `restructure <n> (<part>)` line per part. Only while it applies: `` - open break: `<path>` <object id> ``, and as the last line `- stopped: <reason>` or `- moved-to-feature: <reason>` | not hashed |
| `## Review rounds` | `done`, `limit` (3), one block per round | not hashed |
| `## Remaining refactors` | after a split: the smaller refactors in order, each with its command; otherwise `none` | not hashed |

- **Files**, **Steps** and **Review rounds** have the same form as in the task record.
- **A moved file has two lines**, one for the old path and one for the new one: `` - `<old>` — code, moved to `<new>` `` and `` - `<new>` — code, moved from `<old>` ``. The shared hash command reads only the first path of a line.
- Ids under Saved content and on an open break are complete. The hashes of a tick have 12 characters; git must resolve one to exactly one object before its content is used.

### 8.3 Checks on the release

The plugin validator fails when a heading of the shared run rules also exists in the rules of `refactor`, when a
skill does not fill in every point of the shared table, when the refactor template lacks one of the three shared
sections or a section that the hash line covers, or when the rules file of `refactor` is missing (AC-20). It also
fails when the README row, the group in `assets/flows.svg` or the skill count is missing or wrong.

## 9. Example

A standalone record after the second of four parts; the next run continues at the third (AC-09).

```markdown
---
name: split-report-module
work: none
state: open
base: 4f2a9c1
created_at: 2026-12-28T09:30:00Z
---

# Refactor: split the report module by task

## Goal

`src/report.ts` reads, sums, formats and writes in one file. Target: one file per task under `src/report/`,
with `src/report/index.ts` keeping the public names.

## Behaviour checks

- **BC-01:** the CSV export of an order — test `tests/report/export.test.ts`
- **BC-02:** an order without items gives a report with only the header — test `tests/report/empty.test.ts`
- **BC-03:** reports saved by version 1 can still be read — test `tests/report/saved-v1.test.ts`
- **BC-04:** the text of `npm run report -- --help` — command with saved output. Why no test: the text is only moved.
- **BC-05:** the total is rounded down — test `tests/report/total.test.ts`. Known bug: `/sdd-one:fix the report total 10.005 is shown as 10.00, expected 10.01`

## Parts

- **GC-01:** reading — `src/report.ts` has no file access, `src/report/read.ts` has it
- **GC-02:** sums — `src/report/total.ts` exports `total`, `src/report.ts` does not define it
- **GC-03:** formatting — `src/report/format.ts` holds every format function
- **GC-04:** writing and the old file — `src/report.ts` is gone and nothing names it

## Not pinned

- the nightly import of the accounting system: it cannot run here

## Files

- `src/report.ts` — code, moved to `src/report/index.ts`
- `src/report/index.ts` — code, moved from `src/report.ts`
- `src/report/read.ts` — code
- `src/report/total.ts` — code
- `src/report/format.ts` — code
- `src/report/write.ts` — code
- `tests/report/export.test.ts` — check
- `tests/report/empty.test.ts` — check
- `tests/report/saved-v1.test.ts` — check
- `tests/report/total.test.ts` — check

## Saved content

- BC-04 output: <object id>; nothing left out
- first version of `tests/report/empty.test.ts`: <object id>
- first version of `tests/report/saved-v1.test.ts`: <object id>

## Reference edits

- `tests/report/total.test.ts`: import `../../src/report` → `../../src/report/total`

## Steps

- [x] record
  - evidence: users found by a search for `report` in code, scripts and docs; coverage tool of the project, 81% before; gaps: empty order, saved version 1
  - hashes: <hash> record · <hash> src/report.ts · absent src/report/index.ts · …
- [x] pin
  - evidence: all pass on the old code; BC-01 `want "12.50", got "0.00"`; BC-02 `want 1 line, got 0`; BC-03 `want 3 items, got 0`; BC-04 another id; BC-05 `want "10.00", got "0.00"`; GC-01 to GC-04 do not hold
  - hashes: <hash> record · <hash> src/report.ts · …
- [x] restructure 1 (reading)
  - evidence: GC-01 holds; BC-01 to BC-05 pass; unit, lint, vet clean
  - hashes: <hash> record · <hash> src/report.ts · <hash> src/report/read.ts · …
- [x] restructure 2 (sums)
  - evidence: GC-02 holds; BC-01 to BC-05 pass; unit, lint, vet clean; BC-05 proved again `want "10.00", got "0.00"`, 4 cases before and after
  - hashes: <hash> record · <hash> src/report.ts · <hash> src/report/total.ts · …
- [ ] restructure 3 (formatting)
  - evidence:
  - hashes:
- [ ] restructure 4 (writing and the old file)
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

## Remaining refactors

none
```
