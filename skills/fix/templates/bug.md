---
name: <short-name>
work: <"NNN" | none>
state: open               # open | done | not-a-bug | moved-to-feature
base: <commit sha | none>
feature: <slug | none | unknown>   # while triage is unknown: only the first candidate
triage: unknown           # unknown until diagnose settles it, then regression | spec-bug | gap | no-spec
recurrence_of: <path of the earlier bug record or old fix record | none>
created_at: <YYYY-MM-DDTHH:MM:SSZ>
---

# Bug: <the symptom in one line>

<!-- Comments are instructions, never copied. Keep the section headings and the `- ` + backtick form
     of file lines as they are: the hash command reads them. Never start a line with `## ` inside a
     section. Mask credential-class text everywhere. -->

## Reproduction

<!-- The bug in one sentence, then the exact steps that show it: commands, input, and where to read
     the result. Verify repeats these steps on the fixed code, so they must work without this chat. -->

Doing <X>, expected <Y>, got <Z>.

1. <step>

## Diagnosis

<!-- Empty until diagnose.
     Cause: the place in the code and what goes wrong there. Proof: what was changed or observed that
     shows it is the cause, not only near it. Same mistake elsewhere: each place, and whether it is
     fixed here or left as a follow-up; or «none found». Expected behaviour: the criterion or other
     source that promises it. Spec patch: the text before → after, or «none» and why. -->

- Cause: `<file:line>` <mechanism>
- Proof: <what shows it>
- Same mistake elsewhere: <places | none found>
- Expected behaviour: <AC id of the feature, or the other source>
- Spec patch: <before → after | none, because …>

## Named check

<!-- Only when it replaces the test, otherwise delete the section. Fill it before red is ticked: After is
     the expected value, the observed one goes into the evidence of fix. -->

- Check: <run / call / read this>
- Before: <value>
- After: <value>
- Why no test: <reason>

## Files

<!-- Every file the change touches, tests and new files included. Path relative to the repository
     root, inside it. Kind: code | test | text | spec. A `spec` file goes into its own commit. A new
     path is added BEFORE the file is changed. -->

- `<path>` — <code | test | text | spec>

## Steps

<!-- Tick a step only together with its evidence and hashes.
     evidence — reproduce: the wrong result as seen · diagnose: the proof in short + the triage result ·
     red: test path + the quoted failing line, or the named check not holding · fix: each check with its
     result, or the named check holding · review: PASS + round number · verify: the reproduction repeated
     and what was observed · ship: commit sha(s), or why nothing was committed.
     hashes — the output of the hash command, entries joined with « · ».
     red also gets «- started: yes» before this run changes the first listed file; it is never removed.
     ship also gets «- branch: <name>, created by this run» when ship creates a branch.
     Last line, only when it applies: «- stopped: <reason>», «- not-a-bug: <reason>» or
     «- moved-to-feature: <reason>». -->

- [ ] reproduce
  - evidence:
  - hashes:
- [ ] diagnose
  - evidence:
  - hashes:
- [ ] red
  - evidence:
  - hashes:
- [ ] fix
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

## Follow-ups

<!-- Places with the same mistake in other modules, and anything else left undone; one line each. -->

none
