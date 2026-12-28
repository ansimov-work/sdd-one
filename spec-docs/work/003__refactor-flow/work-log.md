# Work log — 003__refactor-flow

### 001 · start · approved

- seq: 001
- at: 2026-12-28T14:10:49Z
- stage: start
- kind: approved
- commits: []

**Summary.** Work plan approved.

**Files.**
- `spec-docs/work/003__refactor-flow/work-plan.md`

**Next step.**
```
/clear, then /sdd-one:specify refactor-flow
```

### 002 · clarify · skipped

- seq: 002
- at: 2026-12-28T14:42:21Z
- stage: clarify
- kind: skipped
- commits: []
- skip_reason: route-auto-skip — zero §8 open questions and no AC flagged ambiguous

**Summary.** Skipped by the quick route.

**Files.**
- none

**Next step.**
```
/clear, then /sdd-one:design refactor-flow
↳ or /sdd-one:clarify refactor-flow to run the full path
```

### 003 · ux-flows · skipped

- seq: 003
- at: 2026-12-28T14:42:21Z
- stage: ux-flows
- kind: skipped
- commits: []
- skip_reason: route-auto-skip — no human-facing UI

**Summary.** Skipped by the quick route.

**Files.**
- none

**Next step.**
```
/clear, then /sdd-one:design refactor-flow
↳ or /sdd-one:clarify refactor-flow to run the full path
```

### 004 · specify · finished

- seq: 004
- at: 2026-12-28T14:42:21Z
- stage: specify
- kind: finished
- commits:
  - `42f098a` specify: refactor-flow spec

**Summary.** Spec written: a new `refactor` skill takes one restructuring from a refactor record to a reviewed commit in six steps (record, pin, restructure, review, verify, ship). Size S, route quick, depth medium. The clean-context critic returned 6 findings; all were fixed in the spec and accepted by the owner.

**Files.**
- `spec-docs/features/refactor-flow/spec.md`
- `spec-docs/features/refactor-flow/.size`
- `spec-docs/features/refactor-flow/.route`
- `CONTEXT.md`
- `spec-docs/roadmap.md`

**Decisions / open items.** The limit of a small refactor is the need for design and at most 5 parts; too many parts are split into smaller refactors instead of going to `start`, which narrows the work plan. A behaviour check counts only after it failed on deliberately broken code. Existing checks change only in references. Design decides where the first version of an edited check and the saved output are kept, and how the shared run rules take the new points. No open questions.

**Next step.**
```
/clear, then /sdd-one:design refactor-flow
↳ or /sdd-one:clarify refactor-flow to run the full path
```

### 005 · design · finished

- seq: 005
- at: 2026-12-28T15:05:11Z
- stage: design
- kind: finished
- commits:
  - `77d5673` design: refactor-flow sad.md and ADRs 0001-0003

**Summary.** Architecture document written for the new `refactor` skill, target surface `cli`, with three ADRs. Depth easy: the owner decided the three hard-to-reverse points and accepted seven listed assumptions. The clean-context critic returned 3 findings; all were fixed and accepted by the owner.

**Files.**
- `spec-docs/features/refactor-flow/sad.md`
- `spec-docs/features/refactor-flow/adr/0001-keep-saved-content-as-git-objects.md`
- `spec-docs/features/refactor-flow/adr/0002-let-each-skill-supply-re-run-rows-and-the-late-check-rule.md`
- `spec-docs/features/refactor-flow/adr/0003-tick-each-part-as-its-own-step.md`

**Decisions / open items.** Saved content is kept as git objects named in the record. The shared run rules get two more points that each skill fills in. Each part is a step of its own under one record hash. The flow needs a git repository with a commit. The first commit, when a new check was edited later, and renames of letter case only are committed through a temporary index. No open questions.

**Next step.**
```
/clear, then /sdd-one:sequences refactor-flow
```

### 006 · data-model · skipped

- seq: 006
- at: 2026-12-28T16:32:14Z
- stage: data-model
- kind: skipped
- commits: []
- skip_reason: route-auto-skip — no schema change

**Summary.** Skipped by the quick route.

**Files.**
- none

**Next step.**
```
/clear, then /sdd-one:api refactor-flow
↳ or /sdd-one:data-model refactor-flow to run the full path
```

### 007 · sequences · finished

- seq: 007
- at: 2026-12-28T16:32:14Z
- stage: sequences
- kind: finished
- commits:
  - `12b2275` sequences: refactor-flow runtime flows and coverage check

**Summary.** Seven flows added to the runtime view: record, pin, restructure, review and verify, continue a stopped run, ship, and start. The main flow is unchanged. Each flow was confirmed by the owner. All 8 stories and 24 acceptance criteria have a place; AC-20 is not a runtime flow.

**Files.**
- `spec-docs/features/refactor-flow/sad.md`
- `spec-docs/features/refactor-flow/spec.md`

**Decisions / open items.** The owner added a coverage check to the record step: every untested branch and edge case of the code to be restructured gets its own check, functional or module end-to-end tests come first, and the percentage is evidence, not a gate (spec R3, AC-02b). Saved output that is lost and comes out different when it is made again unticks pin (R3, AC-11). No new participant and no decision that needs an ADR. No open questions.

**Next step.**
```
/clear, then /sdd-one:api refactor-flow
↳ or /sdd-one:data-model refactor-flow to run the full path
```

### 008 · screens · skipped

- seq: 008
- at: 2026-12-28T16:41:48Z
- stage: screens
- kind: skipped
- commits: []
- skip_reason: route-auto-skip — no UI surface declared

**Summary.** Skipped by the quick route.

**Files.**
- none

**Next step.**
```
/clear, then /sdd-one:tasks refactor-flow
↳ or /sdd-one:screens refactor-flow to run the full path
```

### 009 · api · finished

- seq: 009
- at: 2026-12-28T16:41:48Z
- stage: api
- kind: finished
- commits:
  - `ec98357` api: refactor-flow command contract and drift fixes

**Summary.** The contract of the new command is written: arguments, questions, steps, 15 outcomes, handoff, commits and the refactor record with an example. The drift check found three mismatches with the spec and the architecture document; all are fixed in the sources. All 24 acceptance criteria are covered.

**Files.**
- `spec-docs/features/refactor-flow/contracts/cli.md`
- `spec-docs/features/refactor-flow/contracts/api-sync-report.md`
- `spec-docs/features/refactor-flow/spec.md`
- `spec-docs/features/refactor-flow/sad.md`
- `spec-docs/features/refactor-flow/adr/0003-tick-each-part-as-its-own-step.md`

**Decisions / open items.** The commits of a refactor carry `SDD-Refactor` and no `SDD-AC`. A run stopped inside pin keeps the proofs of unchanged checks. Hashes of a tick keep 12 characters, other object ids are complete. For `tasks`: a helper file that several checks use can change while pin is stopped, and the id of the check does not show it.

**Next step.**
```
/clear, then /sdd-one:tasks refactor-flow
↳ or /sdd-one:screens refactor-flow to run the full path
```

### 010 · tasks · finished

- seq: 010
- at: 2026-12-28T16:48:54Z
- stage: tasks
- kind: finished
- commits:
  - `bed671c` tasks: refactor-flow breakdown + tasks.json

**Summary.** The feature is broken into 13 tasks in 8 waves, about 9 person-days, with `tasks.json` for the build. The shared run rules change first, and the `task-*` and `bug-*` evals gate everything that follows. All 24 acceptance criteria are covered.

**Files.**
- `spec-docs/features/refactor-flow/tasks.json`
- `spec-docs/features/refactor-flow/tasks/_epic.md`
- `spec-docs/features/refactor-flow/tasks/t01-shared-run-rules.md`
- `spec-docs/features/refactor-flow/tasks/t02-run-task-and-bug-evals.md`
- `spec-docs/features/refactor-flow/tasks/t03-refactor-record-template.md`
- `spec-docs/features/refactor-flow/tasks/t04-pin-rules.md`
- `spec-docs/features/refactor-flow/tasks/t05-restructure-and-resume-rules.md`
- `spec-docs/features/refactor-flow/tasks/t06-shared-contracts.md`
- `spec-docs/features/refactor-flow/tasks/t07-agent-briefs.md`
- `spec-docs/features/refactor-flow/tasks/t08-refactor-skill.md`
- `spec-docs/features/refactor-flow/tasks/t09-start-offers-refactor.md`
- `spec-docs/features/refactor-flow/tasks/t10-readme-glossary-diagram.md`
- `spec-docs/features/refactor-flow/tasks/t11-eval-scenarios-full-runs.md`
- `spec-docs/features/refactor-flow/tasks/t12-eval-scenarios-continued-runs.md`
- `spec-docs/features/refactor-flow/tasks/t13-run-refactor-evals.md`
- `spec-docs/features/refactor-flow/tasks/tracker.md`

**Decisions / open items.** The owner closed three gaps in the pin rules: helper files that checks share are listed as checks, every check runs twice on the old code, and an undo restores the executable bit. T4 and T5 also write these into the spec and the contract. T2 runs all 13 `task-*` and `bug-*` scenarios. Submodules, Git LFS, very large output and mistyped names of two or more words stay known limits. T2 (about 29M tokens) and T13 (about 72M) each need a token limit from the owner.

**Next step.**
```
/clear, then /sdd-one:plan-tests refactor-flow
```

### 011 · plan-tests · finished

- seq: 011
- at: 2026-12-28T17:00:13Z
- stage: plan-tests
- kind: finished
- commits:
  - `14eea2c` plan-tests: refactor-flow test plan and task fixes

**Summary.** The test plan is inline in the spec: 32 tests for all 24 acceptance criteria, as validator checks, 15 new headless scenarios and operator runs. A clean-context critic found 13 problems, and all are fixed in the plan and the tasks.

**Files.**
- `spec-docs/features/refactor-flow/spec.md`
- `spec-docs/features/refactor-flow/tasks.json`
- `spec-docs/features/refactor-flow/tasks/_epic.md`
- `spec-docs/features/refactor-flow/tasks/t05-restructure-and-resume-rules.md`
- `spec-docs/features/refactor-flow/tasks/t11-eval-scenarios-full-runs.md`
- `spec-docs/features/refactor-flow/tasks/t12-eval-scenarios-continued-runs.md`
- `spec-docs/features/refactor-flow/tasks/t13-run-refactor-evals.md`

**Decisions / open items.** The owner added a second scenario for lost output, a password in the saved output, an operator run with a fresh session, and a look at the agent prompts. Three rules are new and are steps of T5: a part ticked again keeps its first saved files, a changed check that fails on the old code stops the run, and a late split measures the coverage again. T13 now needs about 75M tokens. The plan names what no run covers.

**Next step.**
```
/clear, then /sdd-one:implement refactor-flow
```
