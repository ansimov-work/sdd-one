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
