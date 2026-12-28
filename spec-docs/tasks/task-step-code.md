---
name: task-step-code
work: none
state: done
base: 68bdc505c1cb1ad18f9f0a28beae660369f96127
created_at: 2026-12-28T23:05:38Z
---

# Task: rename the step «build» of the task flow to «code»

## Goal

The third step of the task flow is called **code** instead of **build**, because «build» sounds like building
the application, not like writing the code. A task that was stopped under the old name still continues.

## Criteria

- **AC-01:** Every place that names the third step of the task flow (skill, task rules, record template, README, both flow diagrams, eval rubrics) calls it `code`, and the flow reads record → red → code → review → verify → ship.
- **AC-02:** A stopped task whose record names the step `build` or `build 1 (<part>)` continues: that line counts as the code step, is ticked in place, and is not renamed, duplicated or unticked because of its name.
- **AC-03:** The shared run rules and the bug rules call the step that writes the production change the **code step**, and no rule changes its meaning.
- **AC-04:** The phase «Build» of the feature flow and the finished documents of older features stay as they are.

## Files

- `skills/task/SKILL.md` — text
- `skills/task/references/task-rules.md` — text
- `skills/task/templates/task.md` — text
- `skills/_shared/run-rules.md` — text
- `skills/fix/references/bug-rules.md` — text
- `README.md` — text
- `assets/flows.svg` — text
- `assets/skill-flow.svg` — text
- `evals/README.md` — text
- `evals/lib/bug-record.sh` — test
- `evals/scenarios/task-happy-path/rubric.md` — test
- `evals/scenarios/task-standalone/rubric.md` — test
- `evals/scenarios/task-resume-old-step-name/allowed-tools` — test
- `evals/scenarios/task-resume-old-step-name/fixture/.claude/sdd-one.local.md` — test
- `evals/scenarios/task-resume-old-step-name/fixture/.gitignore` — test
- `evals/scenarios/task-resume-old-step-name/fixture/orders.txt` — test
- `evals/scenarios/task-resume-old-step-name/fixture/report.sh` — test
- `evals/scenarios/task-resume-old-step-name/fixture/test.sh` — test
- `evals/scenarios/task-resume-old-step-name/prepare.sh` — test
- `evals/scenarios/task-resume-old-step-name/prepare/report.sh` — test
- `evals/scenarios/task-resume-old-step-name/prepare/test.sh` — test
- `evals/scenarios/task-resume-old-step-name/prepare/test-count.sh` — test
- `evals/scenarios/task-resume-old-step-name/record.md` — test
- `evals/scenarios/task-resume-old-step-name/prompt.txt` — test
- `evals/scenarios/task-resume-old-step-name/rubric.md` — test

## How to verify

- AC-01: run the evals `task-happy-path` and `task-standalone` → `PASS`; the records they write have a ticked `code` line and no `build` line. Render both diagrams → the third task step reads «code»
- AC-02: run the eval `task-resume-old-step-name` → `PASS`; the run starts at `build 2 (count)`, ticks it in place, and both `build` lines keep their names
- AC-03: run the eval `bug-resume-changed-file` → `PASS`; the run starts at `fix`, the code step of a bug
- AC-04: `git diff --stat <base> -- skills/_shared/flows.md skills/start spec-docs/features evals/fixtures` → empty; `assets/flows.svg` still shows the phase «Build»
- Named check: search the listed files for the word `build` outside the allowed places (the phase name, the verb, the rule for old records), and read the step line of the template, the order line of the skill and the rule for old records. Before: the old name is found, `- [ ] code` and the rule are missing. After: nothing is found, all three are there. Why no test: only instructions, documentation and diagrams change; a test could only repeat the text search. The behaviour is exercised by the evals above.

## Steps

- [x] record
  - evidence: files found by a search for the word «build» in skills, agents, assets, evals, scripts, README and CONTRIBUTING on the base commit; the working tree was clean; after review round 1 `evals/lib/bug-record.sh` (clean before the change) and `prepare/test-count.sh` were added and the AC-02 line of How to verify was adapted to the split record
  - hashes: 779bb001b4e0 record · 8689f6fe14f7 skills/task/SKILL.md · cedd6c61f334 skills/task/references/task-rules.md · b37e431f6413 skills/task/templates/task.md · 5e0639b949c7 skills/_shared/run-rules.md · e6c18dc93187 skills/fix/references/bug-rules.md · 1922e6d38bd5 README.md · 9b388fdab9aa assets/flows.svg · ff98a090c2b1 assets/skill-flow.svg · 26b57f8758a9 evals/README.md · 4c9609fb8413 evals/lib/bug-record.sh · ced2e590daea evals/scenarios/task-happy-path/rubric.md · 1fcd4802de0e evals/scenarios/task-standalone/rubric.md · 224b91101402 evals/scenarios/task-resume-old-step-name/allowed-tools · 6db306f7ecb7 evals/scenarios/task-resume-old-step-name/fixture/.claude/sdd-one.local.md · 54f0eb747409 evals/scenarios/task-resume-old-step-name/fixture/.gitignore · ecc7a0d14951 evals/scenarios/task-resume-old-step-name/fixture/orders.txt · c6268c9b0ec1 evals/scenarios/task-resume-old-step-name/fixture/report.sh · 5eef06dcd0b5 evals/scenarios/task-resume-old-step-name/fixture/test.sh · 5d99cb8beaba evals/scenarios/task-resume-old-step-name/prepare.sh · 21207ba7adee evals/scenarios/task-resume-old-step-name/prepare/report.sh · 50d72a76d3fc evals/scenarios/task-resume-old-step-name/prepare/test.sh · 8fac190af1ed evals/scenarios/task-resume-old-step-name/prepare/test-count.sh · 7b41e17bbdae evals/scenarios/task-resume-old-step-name/record.md · 9dfcffaf7477 evals/scenarios/task-resume-old-step-name/prompt.txt · 493645d6542a evals/scenarios/task-resume-old-step-name/rubric.md
- [x] red
  - evidence: the named check does not hold on a copy of the base commit: the old name is found in 37 places, among them «skills/task/SKILL.md:35: record → red → build → review → verify → ship»; the template has no line «- [ ] code»; task-rules.md has no rule for old records
  - hashes: 779bb001b4e0 record · 8689f6fe14f7 skills/task/SKILL.md · cedd6c61f334 skills/task/references/task-rules.md · b37e431f6413 skills/task/templates/task.md · 5e0639b949c7 skills/_shared/run-rules.md · e6c18dc93187 skills/fix/references/bug-rules.md · 1922e6d38bd5 README.md · 9b388fdab9aa assets/flows.svg · ff98a090c2b1 assets/skill-flow.svg · 26b57f8758a9 evals/README.md · 4c9609fb8413 evals/lib/bug-record.sh · ced2e590daea evals/scenarios/task-happy-path/rubric.md · 1fcd4802de0e evals/scenarios/task-standalone/rubric.md · 224b91101402 evals/scenarios/task-resume-old-step-name/allowed-tools · 6db306f7ecb7 evals/scenarios/task-resume-old-step-name/fixture/.claude/sdd-one.local.md · 54f0eb747409 evals/scenarios/task-resume-old-step-name/fixture/.gitignore · ecc7a0d14951 evals/scenarios/task-resume-old-step-name/fixture/orders.txt · c6268c9b0ec1 evals/scenarios/task-resume-old-step-name/fixture/report.sh · 5eef06dcd0b5 evals/scenarios/task-resume-old-step-name/fixture/test.sh · 5d99cb8beaba evals/scenarios/task-resume-old-step-name/prepare.sh · 21207ba7adee evals/scenarios/task-resume-old-step-name/prepare/report.sh · 50d72a76d3fc evals/scenarios/task-resume-old-step-name/prepare/test.sh · 8fac190af1ed evals/scenarios/task-resume-old-step-name/prepare/test-count.sh · 7b41e17bbdae evals/scenarios/task-resume-old-step-name/record.md · 9dfcffaf7477 evals/scenarios/task-resume-old-step-name/prompt.txt · 493645d6542a evals/scenarios/task-resume-old-step-name/rubric.md
- [x] build
  - evidence: named check holds: `ok`; `python3 scripts/validate_plugin.py` → PASSED: 599 checks, the hash comparison of the eval helper included; prepare.sh of the new scenario ran in a temporary repository: stored hashes equal the ones of run-rules.md, `sh test.sh` fails only on `Items: 2`; the five bug scenarios that use the library place identical records with the old and the new library; no lint, vet or integration command applies
  - hashes: 779bb001b4e0 record · 8689f6fe14f7 skills/task/SKILL.md · cedd6c61f334 skills/task/references/task-rules.md · b37e431f6413 skills/task/templates/task.md · 5e0639b949c7 skills/_shared/run-rules.md · e6c18dc93187 skills/fix/references/bug-rules.md · 1922e6d38bd5 README.md · 9b388fdab9aa assets/flows.svg · ff98a090c2b1 assets/skill-flow.svg · 26b57f8758a9 evals/README.md · 4c9609fb8413 evals/lib/bug-record.sh · ced2e590daea evals/scenarios/task-happy-path/rubric.md · 1fcd4802de0e evals/scenarios/task-standalone/rubric.md · 224b91101402 evals/scenarios/task-resume-old-step-name/allowed-tools · 6db306f7ecb7 evals/scenarios/task-resume-old-step-name/fixture/.claude/sdd-one.local.md · 54f0eb747409 evals/scenarios/task-resume-old-step-name/fixture/.gitignore · ecc7a0d14951 evals/scenarios/task-resume-old-step-name/fixture/orders.txt · c6268c9b0ec1 evals/scenarios/task-resume-old-step-name/fixture/report.sh · 5eef06dcd0b5 evals/scenarios/task-resume-old-step-name/fixture/test.sh · 5d99cb8beaba evals/scenarios/task-resume-old-step-name/prepare.sh · 21207ba7adee evals/scenarios/task-resume-old-step-name/prepare/report.sh · 50d72a76d3fc evals/scenarios/task-resume-old-step-name/prepare/test.sh · 8fac190af1ed evals/scenarios/task-resume-old-step-name/prepare/test-count.sh · 7b41e17bbdae evals/scenarios/task-resume-old-step-name/record.md · 9dfcffaf7477 evals/scenarios/task-resume-old-step-name/prompt.txt · 493645d6542a evals/scenarios/task-resume-old-step-name/rubric.md
- [x] review
  - evidence: PASS, round 2; the hashes before and after the review are equal
  - hashes: 779bb001b4e0 record · 8689f6fe14f7 skills/task/SKILL.md · cedd6c61f334 skills/task/references/task-rules.md · b37e431f6413 skills/task/templates/task.md · 5e0639b949c7 skills/_shared/run-rules.md · e6c18dc93187 skills/fix/references/bug-rules.md · 1922e6d38bd5 README.md · 9b388fdab9aa assets/flows.svg · ff98a090c2b1 assets/skill-flow.svg · 26b57f8758a9 evals/README.md · 4c9609fb8413 evals/lib/bug-record.sh · ced2e590daea evals/scenarios/task-happy-path/rubric.md · 1fcd4802de0e evals/scenarios/task-standalone/rubric.md · 224b91101402 evals/scenarios/task-resume-old-step-name/allowed-tools · 6db306f7ecb7 evals/scenarios/task-resume-old-step-name/fixture/.claude/sdd-one.local.md · 54f0eb747409 evals/scenarios/task-resume-old-step-name/fixture/.gitignore · ecc7a0d14951 evals/scenarios/task-resume-old-step-name/fixture/orders.txt · c6268c9b0ec1 evals/scenarios/task-resume-old-step-name/fixture/report.sh · 5eef06dcd0b5 evals/scenarios/task-resume-old-step-name/fixture/test.sh · 5d99cb8beaba evals/scenarios/task-resume-old-step-name/prepare.sh · 21207ba7adee evals/scenarios/task-resume-old-step-name/prepare/report.sh · 50d72a76d3fc evals/scenarios/task-resume-old-step-name/prepare/test.sh · 8fac190af1ed evals/scenarios/task-resume-old-step-name/prepare/test-count.sh · 7b41e17bbdae evals/scenarios/task-resume-old-step-name/record.md · 9dfcffaf7477 evals/scenarios/task-resume-old-step-name/prompt.txt · 493645d6542a evals/scenarios/task-resume-old-step-name/rubric.md
- [x] verify
  - evidence: AC-01: eval `task-standalone` PASS 7/7, its record has a ticked `code` line and no `build` line; both diagrams rendered, the third task step reads «code»; bound run `task-happy-path`: not verified here: the developer limited the evals to two. AC-02: eval `task-resume-old-step-name` PASS 7/7, the run started at `build 2 (count)`, unticked and ticked it in place after a review finding, both `build` lines keep their names. AC-03: in the same eval the rules for the code step were applied to the old line; bug flow `bug-resume-changed-file`: not verified here: the developer limited the evals to two. AC-04: `git diff` of the named paths against base is empty, the rendered `assets/flows.svg` shows the phase «Build»
  - hashes: 779bb001b4e0 record · 8689f6fe14f7 skills/task/SKILL.md · cedd6c61f334 skills/task/references/task-rules.md · b37e431f6413 skills/task/templates/task.md · 5e0639b949c7 skills/_shared/run-rules.md · e6c18dc93187 skills/fix/references/bug-rules.md · 1922e6d38bd5 README.md · 9b388fdab9aa assets/flows.svg · ff98a090c2b1 assets/skill-flow.svg · 26b57f8758a9 evals/README.md · 4c9609fb8413 evals/lib/bug-record.sh · ced2e590daea evals/scenarios/task-happy-path/rubric.md · 1fcd4802de0e evals/scenarios/task-standalone/rubric.md · 224b91101402 evals/scenarios/task-resume-old-step-name/allowed-tools · 6db306f7ecb7 evals/scenarios/task-resume-old-step-name/fixture/.claude/sdd-one.local.md · 54f0eb747409 evals/scenarios/task-resume-old-step-name/fixture/.gitignore · ecc7a0d14951 evals/scenarios/task-resume-old-step-name/fixture/orders.txt · c6268c9b0ec1 evals/scenarios/task-resume-old-step-name/fixture/report.sh · 5eef06dcd0b5 evals/scenarios/task-resume-old-step-name/fixture/test.sh · 5d99cb8beaba evals/scenarios/task-resume-old-step-name/prepare.sh · 21207ba7adee evals/scenarios/task-resume-old-step-name/prepare/report.sh · 50d72a76d3fc evals/scenarios/task-resume-old-step-name/prepare/test.sh · 8fac190af1ed evals/scenarios/task-resume-old-step-name/prepare/test-count.sh · 7b41e17bbdae evals/scenarios/task-resume-old-step-name/record.md · 9dfcffaf7477 evals/scenarios/task-resume-old-step-name/prompt.txt · 493645d6542a evals/scenarios/task-resume-old-step-name/rubric.md
- [x] ship
  - evidence: code commit `c7211fe`; no changelog in this project
  - hashes: 779bb001b4e0 record · 8689f6fe14f7 skills/task/SKILL.md · cedd6c61f334 skills/task/references/task-rules.md · b37e431f6413 skills/task/templates/task.md · 5e0639b949c7 skills/_shared/run-rules.md · e6c18dc93187 skills/fix/references/bug-rules.md · 1922e6d38bd5 README.md · 9b388fdab9aa assets/flows.svg · ff98a090c2b1 assets/skill-flow.svg · 26b57f8758a9 evals/README.md · 4c9609fb8413 evals/lib/bug-record.sh · ced2e590daea evals/scenarios/task-happy-path/rubric.md · 1fcd4802de0e evals/scenarios/task-standalone/rubric.md · 224b91101402 evals/scenarios/task-resume-old-step-name/allowed-tools · 6db306f7ecb7 evals/scenarios/task-resume-old-step-name/fixture/.claude/sdd-one.local.md · 54f0eb747409 evals/scenarios/task-resume-old-step-name/fixture/.gitignore · ecc7a0d14951 evals/scenarios/task-resume-old-step-name/fixture/orders.txt · c6268c9b0ec1 evals/scenarios/task-resume-old-step-name/fixture/report.sh · 5eef06dcd0b5 evals/scenarios/task-resume-old-step-name/fixture/test.sh · 5d99cb8beaba evals/scenarios/task-resume-old-step-name/prepare.sh · 21207ba7adee evals/scenarios/task-resume-old-step-name/prepare/report.sh · 50d72a76d3fc evals/scenarios/task-resume-old-step-name/prepare/test.sh · 8fac190af1ed evals/scenarios/task-resume-old-step-name/prepare/test-count.sh · 7b41e17bbdae evals/scenarios/task-resume-old-step-name/record.md · 9dfcffaf7477 evals/scenarios/task-resume-old-step-name/prompt.txt · 493645d6542a evals/scenarios/task-resume-old-step-name/rubric.md

## Review rounds

- done: 2
- limit: 3

### Round 1 — CHANGES REQUESTED
- [x] The new scenario never ticks an old line and has no split record, so half of AC-02 is neither exercised nor named as uncovered — `evals/scenarios/task-resume-old-step-name/record.md:36`, `evals/README.md:104`; AC: AC-02 → fixed: the scenario is a split record now
- [x] A second full copy of the hash command, which the validator does not compare with the run rules — `evals/scenarios/task-resume-old-step-name/prepare.sh:9`; AC: AC-02 → fixed: shared function `file_hashes`

### Round 2 — PASS

No findings. Two optional notes for the developer: part 2 of the new scenario adds a visible output line, which an over-literal run could take for new user-facing behaviour; `evals/README.md:177` still says that the library places a bug record.
