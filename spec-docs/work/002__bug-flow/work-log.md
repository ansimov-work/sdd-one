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
