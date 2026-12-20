---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead", "Security Lead"]
updated_at: "2026-12-16"
feature_size: "XL"
ticket: "roadmap step 1 — start entry point + work folders"
---

# 0007 — Detect hand-edited work files by structure and git checks

- **Status:** Accepted
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

Spec §6.1 abuse case (design-only): "A hand-edited or unreadable work plan or work log: the skill
ignores it, behaves as in direct use and tells the developer why." Every flow-aware skill reads these
files at entry. The plugin has no runtime code (ADR-0003), so a model cannot compute content hashes
without a shell; every host already runs git for the stage commits.

## Decision drivers

- Detect edits to the write-once plan and to past log records (spec §6.1; ADR-0005 immutability).
- No runtime scripts (ADR-0003).
- Security review required for the new trust boundary (spec §6.1).

## Considered options

1. **Structure + git checks** — parse check, plus "plan unchanged since its commit" and "committed records are an unchanged prefix of the current log".

No other option survives the constraints: a structure-only check misses the plausible hand edits spec
§6.1 requires catching, and content hashes need a shell, which ADR-0003 excludes. The ADR stands on
its multi-module reach (the entry of 18 skills) and its security relevance.

## Decision outcome

**Chosen:** Option 1. At entry, after the run has matched the active work (ADR-0002), a skill checks:

1. **Structure** — the plan has every required field; the status has a valid state; log records parse, `seq` has no gap, and a `seq` repeats only across a git merge (the two records differ in `at`).
2. **Plan unchanged** — the plan matches its committed version (no working-tree or staged change to `work-plan.md`).
3. **Records append-only** — the committed `work-log.md` is an unchanged prefix of the current file; only records after it may be uncommitted.

Any failure → the run is direct use, nothing is recorded, and the developer sees one line naming the
file and the failed check. Outside a git repository only check 1 runs. `work-status.md` is
rewritten by design, so only its structure is checked. This detection is a consistency guard, not
the injection defence: work-file text is always data, never instructions (SAD §8), whatever these
checks say.

**Amendment, 2026-12-16 (owner).** Check 2 compares with a committed version. A plan with no
committed version (`auto_commit: off`, or not committed yet) passes it, so such a work still binds;
edits to it go undetected until it is committed.

## Consequences

**Positive**
- Plausible-looking edits to the plan or old records are caught, not only broken structure.
- Uses only git, which every flow already depends on.

**Negative**
- A deliberate hand correction of a record is treated as tampering; the fix is a new record, not an edit.
- In a repo without git, edit detection degrades to the structure check.

**Neutral**
- A committer who plants text in a new commit passes these checks; the data-not-instructions rule is what neutralises it.

## Links

- Spec: [[../spec.md]] §6.1
- SAD: [[../sad.md]] §3 (trust boundary), §8
- Related ADR: [[0003-implement-read-and-record-as-a-shared-contract]], [[0005-split-each-work-into-an-immutable-log-and-a-status-file]]
