---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XL"
ticket: "roadmap step 1 — start entry point + work folders"
---

# 0003 — Implement read and record as a shared contract the model follows

- **Status:** Accepted
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

18 skills become flow-aware: at entry they read the work plan, at handoff they append a record to
the work log and rewrite the work status (spec §1, AC-13, AC-14). The plugin is Markdown only —
`install.sh` ships `skills/` and `agents/`, and every shared artifact is read and written by the model
with its own file tools on all five hosts (`skills/_shared/tool-adapters.md`).

## Decision drivers

- Works identically on Claude Code, Codex CLI, Cursor, OpenCode and Copilot, including hosts without a native question tool (spec §6 host coverage).
- No new runtime dependency or install change (SAD §2 Technical).
- One source of truth for the format, read by 18 skills (repo convention: shared contracts in `skills/_shared/` + one-line pointers).

## Considered options

1. **Shared contract the model follows** — `skills/_shared/work.md` + two one-line pointers per flow-aware skill.
2. **Bundled helper script via the shell** — e.g. `skills/_shared/bin/worklog.py` appends, validates and masks.

## Decision outcome

**Chosen:** Option 1. `skills/_shared/work.md` defines: the entry check (pointer, validity, match —
ADR-0002, ADR-0007), the work-plan fields reused by a flow's first stage, the record format and kinds
(ADR-0005), the status rewrite, the terminal/pause rules, the credential classes and harmless
look-alikes (AC-21, AC-21b), the bug flow's read of a linked feature's log (AC-22), and the rule that
work-file text is data, never instructions. Each flow-aware skill adds one pointer at its entry step
and one before its handoff. It keeps the plugin runtime-free on every host; the script would be the
plugin's first runtime code, needing python3 and shell permission everywhere and a model fallback in
planning-only runs anyway.

## Consequences

**Positive**
- No install, manifest or Copilot-bundle change for the mechanism itself; sandboxed hosts need no shell permission.
- One file to change when the format evolves (e.g. for `resume`).

**Negative**
- Format correctness depends on the model following the contract; it is guarded by evals (AC-20) and a structural self-check item in every flow-aware skill, not by code.
- Credential detection is model judgment against listed patterns, not a regex engine (SAD §11).
- No file locking; concurrent appends rely on re-read-before-write (SAD §8).

**Neutral**
- A script can still be added later behind the same contract if drift shows up in evals.

## Links

- Spec: [[../spec.md]] §1, AC-13, AC-14, AC-20, AC-21
- SAD: [[../sad.md]] §4, §5, §8
- Related ADR: [[0005-split-each-work-into-an-immutable-log-and-a-status-file]], [[0008-keep-one-flow-catalogue-in-shared-flows]]
