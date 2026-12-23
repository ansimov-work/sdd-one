---
name: <short-name>
work: <"NNN" | none>
state: open               # open | done | moved-to-feature
base: <commit sha | none>
created_at: <YYYY-MM-DDTHH:MM:SSZ>
---

# Task: <the change in one line>

<!-- Comments are instructions, never copied. Keep the section headings and the `- ` + backtick form
     of file lines as they are: the hash command reads them. Never start a line with `## ` inside a
     section. Mask credential-class text everywhere. -->

## Goal

<!-- 1-3 sentences: what changes, for whom, why. -->

## Criteria

<!-- 1 to 5. Each names one observable result that can be read in only one way. -->

- **AC-01:** <observable result>

## Files

<!-- Every file the change touches, tests and new files included. Path relative to the repository
     root, inside it. Kind: code | test | text. A new path is added BEFORE the file is changed. -->

- `<path>` — <code | test | text>

## How to verify

<!-- One line per criterion: how to exercise it for real, and the expected result.
     No useful failing test: add the line «Named check: <check>. Before: <value>. After: <value>.
     Why no test: <reason>.» for each criterion it covers. -->

- AC-01: <run / call / read this> → <expected result>

## Design note

<!-- Only when triggered, otherwise delete the section. The chosen approach, the rejected one, why;
     3-6 lines. -->

## Steps

<!-- Tick a step only together with its evidence and hashes.
     evidence — record: how the files were found · red: test path + the quoted failing line, or the
     named check not holding · build: each check with its result, or the named check holding ·
     review: PASS + round number · verify: per criterion, what was observed, or «not verified here:
     <reason>» · ship: commit sha(s), or why nothing was committed.
     hashes — the output of the hash command, entries joined with « · ».
     Split: one red + build pair per part, in order: «red 1 (<part>)», «build 1 (<part>)», «red 2 …».
     Last line, only when it applies: «- stopped: <reason>» or «- moved-to-feature: <reason>». -->

- [ ] record
  - evidence:
  - hashes:
- [ ] red
  - evidence:
  - hashes:
- [ ] build
  - evidence:
  - hashes:
- [ ] review
  - evidence:
  - hashes:
- [ ] verify
  - evidence:
  - hashes:
- [ ] ship
  - evidence:
  - hashes:

## Review rounds

- done: 0
- limit: 3

<!-- One block per finished round:
### Round <n> — <PASS | CHANGES REQUESTED>
- [ ] <finding> — `<file:line>`; AC: <id | n/a>
A finding is ticked when it is settled, with « → fixed», « → dismissed by the developer: <reason>» or
« → deferred by the developer: <reason>». -->
