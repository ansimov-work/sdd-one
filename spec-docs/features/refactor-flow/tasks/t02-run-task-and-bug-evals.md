---
id: T2
title: "Run the task and bug evals on the changed run rules"
layer: "tests"
deps: ["T1"]
blocks: ["T3", "T6", "T7"]
acs: ["AC-20"]
files_hint: ["evals/results/"]
owner: "ansimov-work"
estimate: "M"
context_budget: "S"
status: "done"
step: "COMMIT"
---

# T2 — Run the task and bug evals on the changed run rules

## Place in the sequence

- **Blocked by:** T1 — Add own re-run rows and the late check to the shared run rules · **Blocks:** T3 — Create the refactor record template and state what refactor supplies, T6 — Name refactor in the work, handoff and commit contracts, T7 — Teach the three agents to work from a refactor record.
- **Wave:** 2, the gate before anything of `refactor` is built.
- **Lane:** own lane; `evals/results/` is used again by T13.

## Why (user story)

> As a plugin maintainer, I want:
>
> - **US-08:** `refactor` to use the shared run rules, so that three short flows cannot drift apart.
>
> — `spec.md §4, US-08, verbatim` · full text: [spec.md](../spec.md)

This task shows that `task` and `fix` really behave as before, which reading the text cannot show.

## Inlined context

**Hard rule:**

> | Risk / debt | Severity | Mitigation | Owner |
> |---|---|---|---|
> | The change of the shared rules breaks `task` or `fix` | Medium | change the shared file first, fill in today's behaviour, run the `task-*` and `bug-*` evals, and only then build `refactor` | plugin maintainer |
>
> — `sad.md §11, first risk, abridged` · full text: [sad.md](../sad.md)

> **Owner decision, 2026-12-28:** the gate runs all `task-*` and `bug-*` scenarios.
>
> — `tasks/_epic.md §Decisions made here, verbatim` · full text: [_epic.md](./_epic.md)

**Cost:** the 13 scenarios took about 29M tokens on 2026-12-24 (`evals/results/2026-12-24-run-rules-move.md` and `2026-12-24-bug-flow.md`), judge and cached re-reads included. Ask the owner for model, effort and token limit first. If the limit is too low, `task-happy-path`, `task-standalone`, `bug-resume-changed-file` and `bug-old-work-open-review` are critical.

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-20 — happy path

> **Given** the released plugin
> **When** the plugin maintainer looks for the rules on names, masking, content hashes, re-runs, findings and stops
> **Then** each of them is written once and used by `refactor`, `task` and `fix`, and the latter two behave as before
>
> — `spec.md §5, AC-20, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Commit T1 first, so that the results name one tested commit.
- [x] Run `SDD_EVAL_MAX_TURNS=120 ./evals/run.sh <scenario>` for `task-exit-to-feature`, `task-happy-path`, `task-standalone` and the ten `bug-*` scenarios, with the settings of 2026-12-24: Sonnet for run and judge.
- [x] Compare each verdict with the last one in `evals/results/`. For a FAIL, find out whether the changed text, the fixture or chance caused it, and repeat it once.
- [x] Write verdict, tokens, turns and the tested commit per scenario to `evals/results/<date>-run-rules-refactor-points.md`.

## Edge cases

| Case | Behaviour |
|---|---|
| a scenario fails because of the text of T1 | T1 is opened again; T3, T6 and T7 do not start |
| a scenario fails twice for another reason | run it once on `main` as a control and let the owner decide |
| a usage limit cuts off the judge | run the judge again on the saved prompt, as on 2026-12-24 |

## Definition of Done

- [x] 13 verdicts are in the results file, each with tokens and the tested commit
- [x] every scenario that passed before passes again
- [x] every hard rule quoted above still holds
