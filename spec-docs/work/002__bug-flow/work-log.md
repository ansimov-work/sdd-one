# Work log — 002__bug-flow

### 001 · start · approved

- seq: 001
- at: 2026-12-24T10:32:04Z
- stage: start
- kind: approved
- commits: []

**Summary.** Work plan approved.

**Files.**
- `spec-docs/work/002__bug-flow/work-plan.md`

**Next step.**
```
/clear, then /sdd-one:specify bug-flow
```

### 002 · clarify · skipped

- seq: 002
- at: 2026-12-24T10:43:41Z
- stage: clarify
- kind: skipped
- commits: []
- skip_reason: route-auto-skip — zero §8 open questions and no AC flagged ambiguous

**Summary.** Skipped by the quick route.

**Files.**
- none

**Next step.**
```
/clear, then /sdd-one:design bug-flow
↳ or /sdd-one:clarify bug-flow to run the full path
```

### 003 · ux-flows · skipped

- seq: 003
- at: 2026-12-24T10:43:41Z
- stage: ux-flows
- kind: skipped
- commits: []
- skip_reason: route-auto-skip — no human-facing UI

**Summary.** Skipped by the quick route.

**Files.**
- none

**Next step.**
```
/clear, then /sdd-one:design bug-flow
↳ or /sdd-one:clarify bug-flow to run the full path
```

### 004 · specify · finished

- seq: 004
- at: 2026-12-24T10:43:41Z
- stage: specify
- kind: finished
- commits:
  - `691e54a` specify: bug-flow spec.md
  - `6af0992` specify: bug-flow .size+.route
  - `ebf19db` specify: bug-flow CONTEXT.md
  - `b283b19` specify: roadmap.md

**Summary.** Spec written: `fix` becomes a seven-step, one-session bug flow with one resumable bug record. Size S, route quick, depth easy. The clean-context critic returned 6 findings; all were fixed in the spec and accepted by the owner.

**Files.**
- `spec-docs/features/bug-flow/spec.md`
- `spec-docs/features/bug-flow/.size`
- `spec-docs/features/bug-flow/.route`
- `CONTEXT.md`
- `spec-docs/roadmap.md`

**Decisions / open items.** The spec patch is confirmed at the end of diagnose, before the red test. A report the developer calls correct behaviour ends as `not-a-bug` and finishes the work. Design decides where the rules shared by `fix` and `task` live. No open questions.

**Next step.**
```
/clear, then /sdd-one:design bug-flow
↳ or /sdd-one:clarify bug-flow to run the full path
```

### 005 · design · finished

- seq: 005
- at: 2026-12-24T10:52:42Z
- stage: design
- kind: finished
- commits:
  - `8843a78` design: bug-flow ADR-0001 move the run rules to a shared contract
  - `4375f0f` design: bug-flow ADR-0002 give the bug record its own template
  - `76775ff` design: bug-flow sad.md

**Summary.** Architecture document and two ADRs written at easy depth, target surface `cli`. The rules `fix` and `task` share move to `skills/_shared/run-rules.md`, with a small delta file per skill. The bug record gets its own template with separate hashes for reproduction, diagnosis and named check. The clean-context critic returned 5 findings; all were fixed.

**Files.**
- `spec-docs/features/bug-flow/sad.md`
- `spec-docs/features/bug-flow/adr/0001-move-the-run-rules-to-a-shared-contract.md`
- `spec-docs/features/bug-flow/adr/0002-give-the-bug-record-its-own-template.md`

**Decisions / open items.** Move the shared rules first and run the `task-*` evals before changing `fix`. No eval covers `fix` today. `skills/review/SKILL.md` keeps one sentence without effect, because the spec leaves that skill unchanged. No open questions.

**Next step.**
```
/clear, then /sdd-one:sequences bug-flow
```

### 006 · data-model · skipped

- seq: 006
- at: 2026-12-24T10:58:24Z
- stage: data-model
- kind: skipped
- commits: []
- skip_reason: route-auto-skip — no schema change

**Summary.** Skipped by the quick route.

**Files.**
- none

**Next step.**
```
/clear, then /sdd-one:api bug-flow
↳ or /sdd-one:data-model bug-flow to run the full path
```

### 007 · sequences · finished

- seq: 007
- at: 2026-12-24T10:58:24Z
- stage: sequences
- kind: finished
- commits:
  - `167ad96` sequences: bug-flow sad.md runtime flows

**Summary.** Eight flows added to the runtime view after the existing main flow, at easy depth: choose the record, reproduce and diagnose, red and fix, review and verify, continue a stopped run, ship, bug works from the old rules, and change a shared rule. Every user story and all 19 acceptance criteria have a flow or a branch. All diagrams parse with the Mermaid parser.

**Files.**
- `spec-docs/features/bug-flow/sad.md`

**Decisions / open items.** The owner decided to skip data-model: there is no database, and the fields of the bug record are fixed in ADR-0002 and SAD §5. `api` can rely on this. Two points for the later stages are listed at the end of SAD §6: how a run sees that only the log record is missing in a bug work from the old rules, and where such a run starts when the old fix record is incomplete.

**Next step.**
```
/clear, then /sdd-one:api bug-flow
↳ or /sdd-one:data-model bug-flow to run the full path
```

### 008 · screens · skipped

- seq: 008
- at: 2026-12-24T11:02:56Z
- stage: screens
- kind: skipped
- commits: []
- skip_reason: route-auto-skip — no UI surface declared

**Summary.** Skipped by the quick route.

**Files.**
- none

**Next step.**
```
/clear, then /sdd-one:tasks bug-flow
↳ or /sdd-one:screens bug-flow to run the full path
```

### 009 · api · finished

- seq: 009
- at: 2026-12-24T11:02:56Z
- stage: api
- kind: finished
- commits:
  - `a8afe59` api: bug-flow cli.md
  - `197ba5c` api: bug-flow api-sync-report.md

**Summary.** Contract of the changed `/sdd-one:fix` command written: arguments, questions, going back, outcomes, handoff, work log, commits and the form of the bug record. The fields come from ADR-0002 and SAD §5, because data-model was skipped. The drift check passed, and all 19 acceptance criteria are covered.

**Files.**
- `spec-docs/features/bug-flow/contracts/cli.md`
- `spec-docs/features/bug-flow/contracts/api-sync-report.md`

**Decisions / open items.** The owner accepted five gap fillers: `triage` is `unknown` until diagnose, a `moved-to-feature` record prints the exit handoff again, the run asks when several features could own the bug, every `no-spec` run recommends `survey`, and the messages of the spec patch and record commits. Five open questions are in the report: OQ-1 for `design`, OQ-2 to OQ-4 for `sequences`, OQ-5 for `tasks`.

**Next step.**
```
/clear, then /sdd-one:tasks bug-flow
↳ or /sdd-one:screens bug-flow to run the full path
```

### 010 · tasks · finished

- seq: 010
- at: 2026-12-24T13:01:15Z
- stage: tasks
- kind: finished
- commits:
  - `88682ef` tasks: bug-flow breakdown + tasks.json

**Summary.** The feature is split into 12 tasks in 8 waves. The shared run rules move first, and the `task-*` evals must pass before `fix` changes. All 19 acceptance criteria are covered by at least one task, and every quote in the task files was compared with its source.

**Files.**
- `spec-docs/features/bug-flow/tasks.json`
- `spec-docs/features/bug-flow/tasks/_epic.md`
- `spec-docs/features/bug-flow/tasks/tracker.md`
- `spec-docs/features/bug-flow/tasks/t01-shared-run-rules.md`
- `spec-docs/features/bug-flow/tasks/t02-run-task-evals.md`
- `spec-docs/features/bug-flow/tasks/t03-bug-record-template.md`
- `spec-docs/features/bug-flow/tasks/t04-bug-rules.md`
- `spec-docs/features/bug-flow/tasks/t05-old-bug-works.md`
- `spec-docs/features/bug-flow/tasks/t06-triage.md`
- `spec-docs/features/bug-flow/tasks/t07-work-contracts.md`
- `spec-docs/features/bug-flow/tasks/t08-handoff-and-agents.md`
- `spec-docs/features/bug-flow/tasks/t09-fix-skill.md`
- `spec-docs/features/bug-flow/tasks/t10-bug-eval-scenarios.md`
- `spec-docs/features/bug-flow/tasks/t11-readme.md`
- `spec-docs/features/bug-flow/tasks/t12-run-bug-evals.md`

**Decisions / open items.** The owner settled OQ-5: a bug work from the old rules starts at the first step whose content is missing in the old fix record. Evals run only in T2 and T12, and the owner approves a token limit before each. AC-03, AC-04, AC-05, AC-11 and AC-13 have no eval scenario yet; `plan-tests` decides how they are tested. OQ-1 to OQ-4 of the api report are still open for `design` and `sequences`.

**Next step.**
```
/clear, then /sdd-one:plan-tests bug-flow
```

### 011 · plan-tests · finished

- seq: 011
- at: 2026-12-24T13:26:55Z
- stage: plan-tests
- kind: finished
- commits:
  - `29433e0` plan-tests: bug-flow spec.md
  - `eeca1ba` tasks: bug-flow test plan scenarios

**Summary.** The test plan is a section of the spec and maps all 19 acceptance criteria to at least one test. Ten headless scenarios, an operator script and the plugin validator cover them. With the owner's approval, T10 and T12 were updated to match.

**Files.**
- `spec-docs/features/bug-flow/spec.md`
- `spec-docs/features/bug-flow/tasks.json`
- `spec-docs/features/bug-flow/tasks/_epic.md`
- `spec-docs/features/bug-flow/tasks/t10-bug-eval-scenarios.md`
- `spec-docs/features/bug-flow/tasks/t12-run-bug-evals.md`

**Decisions / open items.** The owner chose headless scenarios for AC-03, AC-04, AC-05, AC-11 and AC-13. This raises the rough cost of T12 from 17–20M to 23–26M tokens; the limit is still approved before the run. AC-03 moves to the operator script if its fixture lets a model prove the cause. OQ-1 to OQ-4 of the api report are still open for `design` and `sequences`.

**Next step.**
```
/clear, then /sdd-one:implement bug-flow
```

### 012 · implement · finished

- seq: 012
- at: 2026-12-24T21:59:45Z
- stage: implement
- kind: finished
- commits:
  - `2badc89` implement: bug-flow roadmap.md building
  - `46864bb` refactor(bug-flow): move the run rules shared by fix and task to skills/_shared/run-rules.md
  - `22b553e` test(bug-flow): record the task evals on the moved run rules
  - `d8105e0` implement: bug-flow spec.md run rules link
  - `683ec36` feat(bug-flow): add the bug record template
  - `0086cc0` feat(bug-flow): add the rules that only fix has
  - `f7f7d82` feat(bug-flow): tell a bug from a request for new behaviour in triage
  - `57e1172` feat(bug-flow): make fix the only stage of the bug flow
  - `5157781` feat(bug-flow): make the review of a fix mandatory in the shared contracts and agents
  - `4cee70d` feat(bug-flow): let fix finish bug works that started under the old rules
  - `21055cd` feat(bug-flow): rewrite fix as one session from reproduction to reviewed commit
  - `c747dc9` docs(bug-flow): describe the one-session bug flow in the README
  - `86dc58a` test(bug-flow): add the bug eval scenarios and the operator script
  - `aa46c4a` fix(bug-flow): keep commit trailers in one paragraph and bound the eval fixtures
  - `1d0b76d` test(bug-flow): record the bug eval and regression results

**Summary.** All 12 tasks are done. `fix` now takes a bug from the report to a reviewed commit in one session, and shares its run rules with `task`. All ten bug scenarios pass, one of them after its fixture was corrected; a full bug run costs 3.7–4.0M tokens. Of the regressions, `flow-aware-implement-direct` and `flow-e2e-feature` fail; both also fail on `main`.

**Files.**
- `README.md`
- `agents/implementer.md`
- `agents/reviewer.md`
- `agents/test-author.md`
- `assets/flows.svg`
- `evals/README.md`
- `evals/interactive/fix.md`
- `evals/lib/bug-record.sh`
- `evals/results/2026-12-24-bug-flow.md`
- `evals/results/2026-12-24-run-rules-move.md`
- `evals/run.sh`
- `evals/scenarios/bug-bound-happy-path/`
- `evals/scenarios/bug-cause-not-proven/`
- `evals/scenarios/bug-exit-to-feature/`
- `evals/scenarios/bug-no-sub-agents/`
- `evals/scenarios/bug-not-reproduced/`
- `evals/scenarios/bug-old-work-open-review/`
- `evals/scenarios/bug-resume-changed-file/`
- `evals/scenarios/bug-resume-other-work/`
- `evals/scenarios/bug-standalone-no-spec/`
- `evals/scenarios/bug-verify-fails/`
- `scripts/validate_plugin.py`
- `skills/_shared/agent-roster.md`
- `skills/_shared/flows.md`
- `skills/_shared/handoff.md`
- `skills/_shared/run-rules.md`
- `skills/_shared/self-check.md`
- `skills/_shared/settings-file.md`
- `skills/_shared/tool-adapters.md`
- `skills/_shared/work.md`
- `skills/_shared/write-and-commit.md`
- `skills/fix/SKILL.md`
- `skills/fix/references/bug-rules.md`
- `skills/fix/references/triage.md`
- `skills/fix/templates/bug.md`
- `skills/fix/templates/fix-record.md`
- `skills/start/SKILL.md`
- `skills/task/SKILL.md`
- `skills/task/references/run-rules.md`
- `skills/task/references/task-rules.md`
- `spec-docs/features/bug-flow/spec.md`
- `spec-docs/features/bug-flow/tasks.json`
- `spec-docs/features/bug-flow/tasks/t01-shared-run-rules.md`
- `spec-docs/features/bug-flow/tasks/t02-run-task-evals.md`
- `spec-docs/features/bug-flow/tasks/t03-bug-record-template.md`
- `spec-docs/features/bug-flow/tasks/t04-bug-rules.md`
- `spec-docs/features/bug-flow/tasks/t05-old-bug-works.md`
- `spec-docs/features/bug-flow/tasks/t06-triage.md`
- `spec-docs/features/bug-flow/tasks/t07-work-contracts.md`
- `spec-docs/features/bug-flow/tasks/t08-handoff-and-agents.md`
- `spec-docs/features/bug-flow/tasks/t09-fix-skill.md`
- `spec-docs/features/bug-flow/tasks/t10-bug-eval-scenarios.md`
- `spec-docs/features/bug-flow/tasks/t11-readme.md`
- `spec-docs/features/bug-flow/tasks/t12-run-bug-evals.md`
- `spec-docs/features/bug-flow/tasks/tracker.md`
- `spec-docs/roadmap.md`

**Decisions / open items.** The two failing flow scenarios are follow-ups outside this feature, listed in the results file. Runs A to I of `evals/interactive/fix.md` (AC-08, AC-14, AC-15c and half of AC-11) are not done yet and need a person. OQ-1 to OQ-4 of the api report have no recorded answer here; review should check them.

**Next step.**
```
/clear, then /sdd-one:review bug-flow
```

### 013 · review · finished

- seq: 013
- at: 2026-12-24T22:14:55Z
- stage: review
- kind: finished
- commits:
  - `6b905fd` review: bug-flow review-2026-12-24.md

**Summary.** CHANGES REQUESTED. Two independent reviewers checked the whole change and left 17 findings after merging duplicates, two of them blocking: a continued run repeats the reproduction (AC-09), and after a refused spec patch the agents still follow the old criterion (AC-08). None was dismissed or deferred.

**Files.**
- `spec-docs/features/bug-flow/_review/review-2026-12-24.md`

**Decisions / open items.** The owner decided to fix all 17 findings now. For AC-09 the criterion stays and repeating a ticked step is forbidden. The operator runs of `evals/interactive/fix.md` are still open.

**Next step.**
```
/sdd-one:implement bug-flow
```

### 014 · implement · repeat

- seq: 014
- at: 2026-12-24T22:22:56Z
- stage: implement
- kind: repeat
- commits:
  - `91a94d5` fix(bug-flow): settle the 17 findings of the 2026-12-24 review

**Summary.** All 17 findings of the review are fixed in one commit. A continued run no longer repeats a ticked step, a refused spec patch is followed by all agents, a failed verification counts against the review limit, the validator compares the hash lines with the templates and the eval helper, and the eval judge gets a trace of the run. The validator passes (518 checks). No eval has run on the new wording yet.

**Files.**
- `agents/implementer.md`
- `agents/reviewer.md`
- `agents/test-author.md`
- `evals/README.md`
- `evals/interactive/fix.md`
- `evals/judge-prompt.md`
- `evals/lib/run-trace.sh`
- `evals/run.sh`
- `evals/scenarios/bug-bound-happy-path/rubric.md`
- `evals/scenarios/bug-no-sub-agents/rubric.md`
- `evals/scenarios/bug-resume-changed-file/rubric.md`
- `evals/scenarios/bug-resume-other-work/rubric.md`
- `evals/scenarios/bug-standalone-no-spec/rubric.md`
- `scripts/validate_plugin.py`
- `skills/_shared/run-rules.md`
- `skills/fix/SKILL.md`
- `skills/fix/references/bug-rules.md`
- `skills/fix/references/triage.md`
- `skills/fix/templates/bug.md`
- `spec-docs/features/bug-flow/contracts/api-sync-report.md`
- `spec-docs/features/bug-flow/contracts/cli.md`
- `spec-docs/features/bug-flow/sad.md`

**Decisions / open items.** The review report was the brief, so `tasks.json` and the tracker are unchanged. A refused `spec-bug` patch now leaves out the `SDD-AC` trailer, as a refused `gap` already did. Open: a repeat of `bug-resume-other-work`, `bug-bound-happy-path` and `task-happy-path` on the new wording (about 9M tokens, needs its own approval), and the operator runs A to I and K of `evals/interactive/fix.md`.

**Next step.**
```
/clear, then /sdd-one:review bug-flow
```

### 015 · review · repeat

- seq: 015
- at: 2026-12-24T22:31:24Z
- stage: review
- kind: repeat
- commits:
  - `21a8993` review: bug-flow review-2026-12-24-2.md

**Summary.** CHANGES REQUESTED. One independent reviewer checked the fixes in `91a94d5`: 16 of the 17 findings are settled, and finding 1 (AC-09) partly, because the Definition of Done still demands a failure observed in the current run. It left 11 new findings, that one blocking; one is older than the change. None was dismissed or deferred.

**Files.**
- `spec-docs/features/bug-flow/_review/review-2026-12-24-2.md`

**Decisions / open items.** The owner decided to fix all 11 findings now. The eval repeats and the operator runs of `evals/interactive/fix.md` are still open and come after the fixes.

**Next step.**
```
/sdd-one:implement bug-flow
```

### 016 · implement · repeat

- seq: 016
- at: 2026-12-24T22:47:30Z
- stage: implement
- kind: repeat
- commits:
  - `a78f24c` fix(bug-flow): settle the 11 findings of the second 2026-12-24 review

**Summary.** All 11 findings of the second review are fixed in one commit. The Definition of Done accepts a failure observed in an earlier session (AC-09), the contract holds the question about old commits and the exceptions for other work, a new `started` line marks when listed files may hold the run's own changes, and the eval trace survives its size limit and shows a background agent as returned only when its report arrives. The validator passes (518 checks). No eval has run on the new wording yet.

**Files.**
- `agents/test-author.md`
- `evals/judge-prompt.md`
- `evals/lib/run-trace.sh`
- `evals/run.sh`
- `evals/scenarios/bug-resume-changed-file/record.md`
- `evals/scenarios/bug-verify-fails/record.md`
- `skills/_shared/run-rules.md`
- `skills/fix/SKILL.md`
- `skills/fix/references/bug-rules.md`
- `skills/fix/templates/bug.md`
- `spec-docs/features/bug-flow/contracts/api-sync-report.md`
- `spec-docs/features/bug-flow/contracts/cli.md`

**Decisions / open items.** The review report was the brief, so `tasks.json` and the tracker are unchanged. The owner decided that a run stops when the dependency of a bug's test is absent. Open: a repeat of `bug-resume-other-work`, `bug-bound-happy-path` and `task-happy-path` on the new wording (about 9M tokens, needs its own approval), and the operator runs A to I and K of `evals/interactive/fix.md`.

**Next step.**
```
/clear, then /sdd-one:review bug-flow
```

### 017 · review · repeat

- seq: 017
- at: 2026-12-24T22:56:05Z
- stage: review
- kind: repeat
- commits:
  - `82a1780` review: bug-flow review-2026-12-24-3.md

**Summary.** CHANGES REQUESTED. One independent reviewer checked the fixes in `a78f24c`: all 11 findings of the second review are settled. It left 2 new findings, both about quality and neither blocking: `fix` takes over an instruction from `tdd-loop.md` that contradicts its own stop rule, and a work from the old rules without a possible start commit is asked the same question on every run.

**Files.**
- `spec-docs/features/bug-flow/_review/review-2026-12-24-3.md`

**Decisions / open items.** The owner decided to fix both findings now. The eval repeats and the operator runs of `evals/interactive/fix.md` are still open.

**Next step.**
```
/sdd-one:implement bug-flow
```

### 018 · implement · repeat

- seq: 018
- at: 2026-12-24T22:56:05Z
- stage: implement
- kind: repeat
- commits:
  - `e54e470` fix(bug-flow): settle the 2 findings of the third 2026-12-24 review

**Summary.** Both findings of the third review are fixed in one commit. `fix` no longer takes over the unit-test advice of `tdd-loop.md` when the dependency of a bug's test is absent, and a work from the old rules without an earlier commit can go on with the files the developer names. The validator passes (518 checks). No eval has run on the new wording yet.

**Files.**
- `skills/fix/SKILL.md`
- `skills/fix/references/bug-rules.md`
- `spec-docs/features/bug-flow/contracts/cli.md`

**Decisions / open items.** The review report was the brief, so `tasks.json` and the tracker are unchanged. The owner decided that the next review runs after the eval repeats of `bug-resume-other-work`, `bug-bound-happy-path` and `task-happy-path` (about 9M tokens, needs its own approval) and covers this commit and any fixes they lead to. Open: a work without an earlier commit whose old record lacks the reproduction or the cause still stops; the operator runs A to I and K of `evals/interactive/fix.md`.

**Next step.**
```
/clear, then /sdd-one:review bug-flow
```

### 019 · review · repeat

- seq: 019
- at: 2026-12-24T23:16:08Z
- stage: review
- kind: repeat
- commits:
  - `0fa6173` review: bug-flow review-2026-12-25.md

**Summary.** CHANGES REQUESTED. One independent reviewer checked the fixes in `e54e470`. The first finding of the third review is settled, the second partly: a work from the old rules without an earlier commit is no longer asked the same question on every run, but when its old record has no proof of the cause it now stops at diagnose every time. This is the one new finding; it is about quality and does not block. The eval repeats ran before this review (`c18cf3d`), and all three passed.

**Files.**
- `spec-docs/features/bug-flow/_review/review-2026-12-25.md`

**Decisions / open items.** The owner decided to fix the finding now; the changed part is checked again after that. The operator runs of `evals/interactive/fix.md` are still open.

**Next step.**
```
/sdd-one:implement bug-flow
```

### 020 · implement · repeat

- seq: 020
- at: 2026-12-24T23:16:18Z
- stage: implement
- kind: repeat
- commits:
  - `9e691eb` fix(bug-flow): settle the finding of the 2026-12-25 review

**Summary.** The finding of the fourth review is fixed. Without an earlier commit, a missing failure or proof is shown in a copy of the project with the old fix undone; when that is not possible, the evidence says so for the reviewer. The run stops only when the steps to reproduce are missing. A diagnosis reopened by a wrong cause is proven against the present code. The validator passes (518 checks). No eval covers this path.

**Files.**
- `skills/fix/references/bug-rules.md`

**Decisions / open items.** The review report was the brief, so `tasks.json` and the tracker are unchanged. Open: the operator runs of `evals/interactive/fix.md`.

**Next step.**
```
/clear, then /sdd-one:review bug-flow
```

### 021 · review · repeat

- seq: 021
- at: 2026-12-24T23:25:03Z
- stage: review
- kind: repeat
- commits:
  - `5e9ded1` review: bug-flow review-2026-12-25.md

**Summary.** PASS. The reviewer of the fourth review checked the fix `9e691eb`: the finding is settled and the change brings no new problem. No review finding is open.

**Files.**
- `spec-docs/features/bug-flow/_review/review-2026-12-25.md`

**Decisions / open items.** The operator runs A to I and K of `evals/interactive/fix.md` are done before `ship`. No eval covers a work from the old rules without an earlier commit.

**Next step.**
```
/clear, then /sdd-one:ship bug-flow
```

### 022 · ship · finished

- seq: 022
- at: 2026-12-25T12:19:33Z
- stage: ship
- kind: finished
- commits:
  - `60d33c7` chore: release bug flow as 0.3.0
  - `b28ce5f` review: bug-flow review-2026-12-25.md
  - `3712d2e` ship: bug-flow changelog
  - `7010f93` ship: bug-flow roadmap.md shipped

**Summary.** The bug flow is ready to merge as 0.3.0. The validator passes (518 checks), the plugin installs for Codex, Cursor, OpenCode and Copilot, and the results of two runs on `8a90b78` were checked again by hand. The operator runs are done: every case passes, run C on its repeat.

**Files.**
- `.claude-plugin/marketplace.json`
- `.claude-plugin/plugin.json`
- `.codex-plugin/plugin.json`
- `.cursor-plugin/plugin.json`
- `package.json`
- `spec-docs/features/bug-flow/_review/review-2026-12-25.md`
- `spec-docs/features/bug-flow/changelog.md`
- `spec-docs/roadmap.md`

**Decisions / open items.** Version 0.3.0. Follow-ups outside this work: the three points on `handoff.md` and `work.md` in `evals/results/2026-12-24-bug-flow.md`; the trailer rule is missing in `implement`; `install.sh opencode` fails when the source holds a `.DS_Store`, on `main` too.
