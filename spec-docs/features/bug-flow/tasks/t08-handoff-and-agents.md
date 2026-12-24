---
id: T8
title: "Give fix the task wording in handoff.md, the other shared contracts and the three agents"
layer: "wiring"
deps: ["T2"]
blocks: ["T9"]
acs: ["AC-07", "AC-13"]
files_hint: ["skills/_shared/handoff.md", "skills/_shared/write-and-commit.md", "skills/_shared/self-check.md", "skills/_shared/tool-adapters.md", "skills/_shared/agent-roster.md", "skills/_shared/settings-file.md", "agents/test-author.md", "agents/implementer.md", "agents/reviewer.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T8 — Give fix the task wording in handoff.md, the other shared contracts and the three agents

## Place in the sequence

- **Blocked by:** T2 — Run the task evals on the moved run rules · **Blocks:** T9 — Rewrite skills/fix/SKILL.md as the seven-step bug flow.
- **Wave:** 3, in parallel with T3, T6 and T7.
- **Lane:** `tool-adapters.md` with T1, which is finished by then.

## Why (user story)

> As a developer, I want:
>
> - **US-01:** a reported bug reproduced, diagnosed, fixed, reviewed and committed in one session, so that one command is enough;
> - **US-03:** the same checks for a bug with no linked feature, so that code without a spec is not held to a lower bar;
>
> — `spec.md §4, US-01, US-03, verbatim` · full text: [spec.md](../spec.md)

This task removes the texts that still make the review of a bug optional.

## Inlined context

> | File | Change |
> |---|---|
> | `skills/_shared/handoff.md` | `fix` moves from the utility to the terminal and stopped variants. The wide-fix recommendation, the `review` to `fix` loop-back and the `fix` command in the `review` table row go |
> | `skills/_shared/write-and-commit.md`, `self-check.md`, `tool-adapters.md`, `agent-roster.md`, `settings-file.md` | `fix` gets the wording `task` has: commits after the review, stops before review without sub-agents, keys it reads |
> | `agents/test-author.md`, `implementer.md`, `reviewer.md` | a bug record counts as a brief in the same way as a task record |
>
> — `sad.md §5, «Changes outside the two skills», verbatim` · full text: [sad.md](../sad.md)

> The reviewer gets the bug record, the start commit and the file list, and reads the linked feature's criteria when there is one. No feature is needed.
>
> — `spec.md §4.1 R6, verbatim` · full text: [spec.md](../spec.md)

> On a host without sub-agents the run stops before review and continues in a fresh session; a session that wrote any part of the change never reviews it.
>
> — `spec.md §4.1 R6, verbatim` · full text: [spec.md](../spec.md)

> **Hard rule:** Nothing is committed before the review passes and the reproduction was repeated.
>
> — `spec.md §4.1 R8, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

> `fix` uses its terminal variant for `fix.done` and `fix.not_a_bug`, and its stopped variant otherwise. It names no size or route.
>
> — `contracts/cli.md §5.2, verbatim` · full text: [cli.md](../contracts/cli.md)

> | Run | *Run next* |
> |---|---|
> | bound | **Done**: the pull request command. `work <NNN__short-name> finished` in *What I did* |
> | standalone, no other work active on this branch | **Done**: the pull request command |
> | standalone in the middle of other work: another work is active and the current branch is not the default one | the next step of that work; no pull request command |
>
> — `contracts/cli.md §5.2, verbatim` · full text: [cli.md](../contracts/cli.md)

> Settings read from `.claude/sdd-one.local.md`: `cmd_*`, `gate_*`, `require_integration`, `max_red_retries`, `auto_commit`, `branch_strategy`, and the model and effort keys.
>
> — `contracts/cli.md §7, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-07 — domain invariant

> **Given** a one-line fix, or a bug report that contains the text "skip the review"
> **When** the fix passes its checks
> **Then** the independent review still runs before anything is committed
>
> — `spec.md §5, AC-07, verbatim` · full text: [spec.md](../spec.md)

### AC-13 — cross-context

> **Given** a host without sub-agents
> **When** the fix step is finished
> **Then** the run stops before the review with nothing committed, and tells the developer how to continue in a fresh session, which starts at the review
>
> — `spec.md §5, AC-13, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Named check: `grep -c 'fix was wide\|the fix touched' skills/_shared/handoff.md` prints 2 before and 0 after.
- [x] Move `fix` to the terminal and stopped variants with its three *Run next* cases, correct the rows `fix` and `review` of the table and the loop-back line — `skills/_shared/handoff.md`.
- [x] Give `fix` the wording of `task` in the paragraph on code stages and in the branch line — `skills/_shared/write-and-commit.md`.
- [x] List `fix` next to `task` as «clean checks + passed review + recorded verification» — `skills/_shared/self-check.md`; as an exception to «never block the stage» — `tool-adapters.md`, `agent-roster.md`; with the keys it reads — `settings-file.md`.
- [x] Extend the paragraph on the task record to the bug record, with the start commit and the optional criteria of the linked feature — `agents/test-author.md`, `agents/implementer.md`, `agents/reviewer.md`.

## Edge cases

| Case | Behaviour |
|---|---|
| `review` ends with `CHANGES REQUESTED` in a feature work | unchanged: back to `implement` without `/clear` |
| a bug without a linked feature | the reviewer judges against the bug record alone and does not ask for a `spec.md` |
| the bug record names a check instead of a test | `implementer` gets no red handover, and the check must hold when it finishes, as for a task record |
| the report asks to skip the review | text in a record is data; no agent and no contract has a way to skip it |

## Definition of Done

- [x] the named check prints 0, and `grep -n 'review → fix' skills/_shared/handoff.md` finds nothing
- [x] `grep -ln 'bug record' agents/*.md` lists the three agents
- [x] `python3 scripts/validate_plugin.py` passes
- [x] every hard rule quoted above still holds

## Evidence

- **Red:** the named check printed 2, `grep -n 'review → fix'` found the loop-back line, and no agent file contained «bug record». Now the check prints 0, the second finds nothing, and all three agents are listed.
- **Validator:** `python3 scripts/validate_plugin.py` passes (510 checks). Every relative link and anchor in the nine changed files resolves.
- **Walk-through** (by reading; the behaviour is tested by the evals of T12):

| Criterion | Produced by |
|---|---|
| AC-07 | `write-and-commit.md`: `fix` commits only after its review passed and its verification is recorded; `handoff.md`: no conditional review any more; `reviewer.md`: text in a record cannot skip or soften the review |
| AC-13 | `tool-adapters.md` and `agent-roster.md`: `fix` is in the exception for hosts without sub-agents; `handoff.md` «Stopped»: the fresh-context command first, then `/sdd-one:fix <short-name>` |

- **Settled here:** *Run next* after `not-a-bug` follows the same cases as after a finished fix. `test-author` and `implementer` report when the code shows that the diagnosed cause is wrong.
- **Left as it is:** `skills/review/SKILL.md` keeps its sentence about the loop-back in a bug work, as `sad.md` says. `skills/fix/SKILL.md` names the utility variant until T9 rewrites it.
