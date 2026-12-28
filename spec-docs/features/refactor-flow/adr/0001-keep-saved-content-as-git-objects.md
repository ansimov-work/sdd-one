---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-28"
feature_size: "S"
ticket: "roadmap step 3 — refactor flow"
---

# 0001 — Keep saved content as git objects named in the record

- **Status:** Accepted
- **Date:** 2026-12-28
- **Deciders:** ansimov-work (owner), design session

## Context

A refactor run needs four contents again later: the saved output of the old code (spec R3), the first
version of a check whose references are edited afterwards (R8), a file's content just before it is broken
on purpose (R3), and the listed files as each finished part left them, so that a late split can undo the
unfinished part (R5). A stopped run has to find them, a wrong copy must be noticed, and saved output is never
committed. Refactor records stay in developers' repositories and point to the place.

## Decision drivers

- AC-08: a break is taken back to exactly the content before it, also on restructured code.
- AC-11, AC-16: the old output comes from the old code only, and the first commit holds the first version of a check.
- AC-13b: the unfinished part is undone and the finished ones stay, also when both changed the same file.
- Spec §6.1: saved output can hold user data and is never committed.
- The run must not change files the refactor does not need, such as `.gitignore`.

## Considered options

1. **Git objects** — `git hash-object -w --no-filters` stores the content without a commit; the record holds the object id.
2. **A git-ignored folder in the project** — plain files next to the record, each with a hash in the record.
3. **The system temporary folder** — files outside the repository, each with a hash in the record.

## Decision outcome

**Chosen:** Option 1. The object id is also the hash, so one value names the content and proves that it is
unchanged. Nothing appears in the working tree, and the project's `.gitignore` stays as it is. Option 2 leaves
user data in the project, where one `git add -f` commits it. Option 3 loses the content before a break after a
restart, and on restructured code nothing can rebuild it.

Tested with git 2.48.1 on 2026-12-28: the content comes back unchanged, it survives `git gc`, and a push does
not carry it.

## Consequences

**Positive**
- A saved output is compared by its id: the same run on the new code must give the same id.
- The first commit can be built from the stored version, without touching the working files.

**Negative**
- Git may delete an object that no commit uses, by default when it is older than two weeks. Lost output is made again from the start commit, and a lost first version unticks pin. Lost content before an open break on restructured code, or of a finished part that is needed for an undo, stops the run.
- Without git nothing can be stored, so the flow needs a repository with a commit.
- The developer cannot open a saved output as a file; the record gives the command that prints it.

**Neutral**
- Saved output stays in the local `.git` folder until git deletes it.

## Links

- Spec: [[../spec.md]] R3, R5, R7, R8, AC-08, AC-11, AC-13b, AC-16
- SAD: [[../sad.md]] §4, §8
- Related ADR: [[0003-tick-each-part-as-its-own-step]]
