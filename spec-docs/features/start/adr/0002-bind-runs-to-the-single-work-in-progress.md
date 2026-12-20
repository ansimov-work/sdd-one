---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead", "Security Lead"]
updated_at: "2026-12-16"
feature_size: "XL"
ticket: "roadmap step 1 — start entry point + work folders"
---

# 0002 — Bind runs to the single work named in work_in_progress

- **Status:** Accepted
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

A skill run must learn which work it belongs to so it can read the work plan and record into the
right work log (spec §1 "work identity"). The spec left the mechanism to design, constrained so that
direct-use invocations stay unchanged (AC-17) and two works never write into each other's logs
(AC-18). The owner wants to see at any time what is in progress and to be able to resume it.

## Decision drivers

- Direct use unchanged when the run is unrelated to the active work (spec AC-17, Goal 3).
- Records go only into the work the stage ran for (spec AC-18).
- Owner direction: one file names the work in progress; it is empty when the work is done; one work at a time.
- Zero added developer questions per stage (spec §6 "Record-step overhead").

## Considered options

1. **Explicit `--work=<id>` flag** on every command a flow-aware handoff prints; no flag = direct use.
2. **Pointer file listing works, run matched by slug/flow** — several works in progress, a run binds to the one it matches.
3. **Single-id pointer, one work at a time, run matched by slug/flow** — the pointer names exactly one work.
4. **Pointer as an index only, flag binds** — the pointer lists works for humans/`resume`, binding is by flag.

## Decision outcome

**Chosen:** Option 3. `agent-docs/work/work_in_progress` holds exactly one work id (e.g. `007`) or
nothing. At entry a flow-aware-capable skill:

1. reads the pointer — missing or empty → direct use;
2. matches the run, reading only the plan's `flow` and `feature` fields — the skill is a stage of the
   plan's flow (per `skills/_shared/flows.md`) **and**, for a skill that takes a slug, the slug equals
   the plan's `feature` (for `fix`, the bug work matches whatever slug triage starts from, since triage
   may change it) — no match → direct use, unchanged, with no output about the other work; a plan too
   broken to read those two fields → direct use + a one-line note;
3. for a matching run only, runs the full validity checks of ADR-0007 — invalid → direct use + one-line reason.

Matching before validating keeps a run unrelated to the active work completely silent (spec AC-17).

`start`, finding a non-empty pointer, asks once whether to pause the active work or cancel; pausing
rewrites only the paused work's `work-status.md` (state `paused`, reason, the new work's id) — never its
log or plan — and switches the pointer to the new work (SAD §1 overrides 5 and 6). The flow's terminal stage empties the
pointer when it records the work as finished. Handoff commands are printed exactly as today.

Option 3 won on the owner's "what am I on right now" model and on keeping commands unchanged; the
matching rule keeps unrelated direct runs untouched. Options 1 and 4 keep several works active but
lengthen every command and lose records when a command is retyped without the flag; option 2 allows
parallel works but the owner preferred one active work.

**Amendment, 2026-12-16 (owner).** Only feature-flow plans carry `feature`, so the slug rule above
left two stages unable to match, and their works unable to finish. Besides `fix`: `review` in a bug
work matches the settled feature (the new slug of the latest **Feature change.** in the work log, else
`linked_feature`), and `interview` matches the work folder's `<short-name>`. A bug work with
`linked_feature: none` and no Feature change still gives `review` no slug to match.

## Consequences

**Positive**
- Commands, handoff blocks and direct use look exactly as today; a run unrelated to the active work is untouched.
- One file answers "what is in progress", which `resume` (roadmap step 6) will read.

**Negative**
- Spec AC-18 is narrowed: only one work is in progress; a paused work records nothing until it is re-activated (SAD §1 decision override).
- Until `resume` ships, re-activating a paused work means writing its id back into `work_in_progress` by hand (SAD §11).
- Spec §1 and the glossary say the identity is "passed on by every flow-aware handoff"; here it is held by the pointer (SAD §1 decision override, `glossary` follow-up).

**Neutral**
- The pointer is committed with `start`'s commit and with the terminal stage's trailing commit (ADR-0004); switching branches switches the active work with it.

## Links

- Spec: [[../spec.md]] §1, AC-17, AC-18
- SAD: [[../sad.md]] §1 (overrides), §4, §8
- Related ADR: [[0001-keep-work-folders-under-agent-docs-work]], [[0007-detect-hand-edited-work-files-by-structure-and-git-checks]]
