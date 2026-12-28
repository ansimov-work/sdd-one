---
name: <short-name>
work: <"NNN" | none>
state: open               # open | done | split | moved-to-feature
base: <commit sha>        # the start commit, never none
created_at: <YYYY-MM-DDTHH:MM:SSZ>
---

# Refactor: <the restructuring in one line>

<!-- Comments are instructions, never copied. Keep the section headings and the `- ` + backtick form
     of file lines as they are: the hash command reads them. Never start a line with `## ` inside a
     section. Mask credential-class text everywhere, quoted output included. An object id is always
     written in full, never shortened; only the hashes of a tick have 12 characters. -->

## Goal

<!-- What is restructured and why, then the target structure in a few lines. No new behaviour. -->

## Behaviour checks

<!-- One line per behaviour that must stay the same. The check is a test, or a command with saved output.
     It passes before and after the change. Add at the end of the line, only when it applies:
     - saved output: «Why no test: <reason>.» Its object id goes under Saved content.
     - a wrong behaviour that is kept: «Known bug: <fix command>», a command that runs as it is. -->

- **BC-01:** <behaviour> — <test, or command with saved output>

## Parts

<!-- 1 to 5 lines. The number of a goal check is the number of its part. A goal check shows that the
     new structure is there: it does not hold before the part and holds after it. -->

- **GC-01:** <part> — <goal check>

## Not pinned

<!-- Only users of the code that cannot run here, one line each with the reason: «- <user>: <reason>».
     Behaviour of the restructured code itself never goes here: it needs a check. -->

none

## Files

<!-- Every file the change touches, checks and new files included. Path relative to the repository
     root, inside it. Kind: code | check | text. Kind `check` is a test and everything else that checks
     the code, also a helper file which checks share. A new path is added BEFORE the file is changed.
     A moved file has two lines, because only the first path of a line is read:
     «- `<old>` — code, moved to `<new>`» and «- `<new>` — code, moved from `<old>`». -->

- `<path>` — <code | check | text>

## Saved content

<!-- One line per saved output, with the parts left out because they differ on every run:
     «- BC-<NN> output: <object id>; left out: <parts | nothing>».
     One line per new check, as it was when it passed on the old code:
     «- first version of `<path>`: <object id>». -->

none

## Reference edits

<!-- One line per edit of a check, written BEFORE the edit is made: «- `<path>`: <old> → <new>».
     Only names, paths, imports and the way an object is built may change. Expected values, inputs and
     the number of cases stay. -->

none

## Steps

<!-- One restructure line per part, up to 5, in the order of Parts: «restructure 1 (<part>)»,
     «restructure 2 (<part>)» …
     Tick a step only together with its evidence and hashes, and never while a break is open.
     evidence — record: how the users of the code were found, also where it is named as text; the coverage
     tool or the branches read, the coverage before, the gaps found, code that can never run and why ·
     pin: per behaviour check, that it passes on the old code, the quoted line with which it failed on the
     broken code and the object ids of the check's content and of the helper files it uses, written as
     soon as it is proved; per goal check, what shows that it does not hold yet · restructure: the goal
     check holding, all behaviour checks passing, each check of the full gate; per check with edited
     references, the quoted failure on the new code and the number of cases before and after; in the last
     part also the coverage after · review: PASS + round number · verify: the program or command used for
     real on the old and on the new code, with both results, or «not verified here: <reason>»; every goal
     check as observed · ship: commit sha(s), or why nothing was committed.
     hashes — the output of the hash command, entries joined with « · ».
     Before a break is made in place, add «- open break: `<path>` <object id>» with the id of the
     content to put back; remove the line once that content is back.
     Last line, only when it applies: «- stopped: <reason>» or «- moved-to-feature: <reason>». -->

- [ ] record
  - evidence:
  - hashes:
- [ ] pin
  - evidence:
  - hashes:
- [ ] restructure 1 (<part>)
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
- [ ] <finding> — `<file:line>`; AC: <BC or GC id | n/a>
A finding is ticked when it is settled, with « → fixed», « → dismissed by the developer: <reason>» or
« → deferred by the developer: <reason>». -->

## Remaining refactors

<!-- Only after a split: the smaller refactors in order, one line each with its command:
     «- `/sdd-one:refactor <description>`». -->

none
