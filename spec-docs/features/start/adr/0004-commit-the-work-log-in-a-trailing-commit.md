---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XL"
ticket: "roadmap step 1 — start entry point + work folders"
---

# 0004 — Commit the work log in a trailing commit after each stage

- **Status:** Accepted
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

Spec OQ2 asked whether work plans and work logs are committed or kept local. A log record must list
the stage's commits (AC-14), so the record cannot live inside a commit whose SHA it names. The
pipeline rule is "write as you go, one commit per document after the self-check"
(`skills/_shared/write-and-commit.md`).

## Decision drivers

- History survives a session reset, a clone and another machine; `fix` reads a linked feature's log (spec Goal 2, US-13, AC-22).
- Commit-per-document and `git commit -- <paths>` discipline (SAD §2 Conventions).
- A record lists its stage's commits (spec AC-14).

## Considered options

1. **Commit, log as a trailing commit** — after the stage's document commits.
2. **Keep local** — `agent-docs/work/` gitignored.
3. **Commit inside the stage's last document commit** — the record says "this commit" for its own SHA.

## Decision outcome

**Chosen:** Option 1. `start` commits the work plan, the first log record, the initial status, the
pointer and — when it paused an active work — that work's `work-status.md` as one indivisible set:
`start: <NNN__short-name> work plan`. Each later stage, after its
self-check and its own document commits, appends its record (listing those SHAs), rewrites
`work-status.md` (and empties the pointer when it is the terminal stage), then commits these files
together: `<stage>: <NNN__short-name> work-log`. A stop note written by a stage that did not finish
(AC-15) stays uncommitted and rides in the next trailing commit. `auto_commit: off` prints the
commands instead, as for every document. Option 2 loses history across machines; option 3 cannot
name its own SHA and needs a second path for stages that changed no document.

## Consequences

**Positive**
- Work history is versioned, shareable and readable by `fix` and `resume` anywhere.
- The record holds real SHAs for every commit of its stage.

**Negative**
- One extra commit per stage.
- Two branches appending to the same log conflict at the end of the file; resolution is "keep both records in timestamp order, renumber the later ones" (SAD §8).

**Neutral**
- The indivisible sets table in `write-and-commit.md` gains two rows (start's set; a stage's trailing set).

## Links

- Spec: [[../spec.md]] AC-12, AC-14, AC-15, §8 OQ2
- SAD: [[../sad.md]] §4, §8
- Related ADR: [[0005-split-each-work-into-an-immutable-log-and-a-status-file]]
