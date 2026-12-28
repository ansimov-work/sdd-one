---
id: T3
title: "Create the refactor record template and state what refactor supplies"
layer: "domain"
deps: ["T2"]
blocks: ["T4"]
acs: ["AC-20"]
files_hint: ["skills/refactor/templates/refactor.md", "skills/refactor/references/refactor-rules.md", "scripts/validate_plugin.py"]
owner: "ansimov-work"
estimate: "S"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T3 — Create the refactor record template and state what refactor supplies

## Place in the sequence

- **Blocked by:** T2 — Run the task and bug evals on the changed run rules · **Blocks:** T4 — Write the rules for the record choice, the coverage check and pin.
- **Wave:** 3, the first file of the new skill.
- **Lane:** `scripts/validate_plugin.py` after T1 and before T11; `refactor-rules.md` before T4 and T5.

## Why (user story)

> As a plugin maintainer, I want:
>
> - **US-08:** `refactor` to use the shared run rules, so that three short flows cannot drift apart.
>
> — `spec.md §4, US-08, verbatim` · full text: [spec.md](../spec.md)

This task fixes the form of the record and the points the shared rules ask for, and lets the validator guard both.

## Inlined context

> | Point | Value |
> |---|---|
> | Record and input | bound `refactor.md` in the work folder, standalone `spec-docs/refactors/<short-name>.md`; the input is the description |
> | Command | `/sdd-one:refactor <short-name>` · `/sdd-one:refactor <description>` |
> | Steps | record, pin, restructure (one line per part), review, verify, ship; the build step is **restructure** |
> | Hash lines | one, `record`, over the goal, checks and parts; a difference unticks **pin** and everything after it |
> | Own re-run rows (new) | a behaviour check that differs from pin, apart from listed reference edits, unticks **pin** and everything after it |
> | Late check (new) | a goal check fails on `base`; a behaviour check passes on `base`, with its old references, and is then proved |
> | Agent brief | `title` = goal, `acs` = the ids of the checks, `dod` = the goal checks hold and the behaviour checks and the gate pass |
> | Added to the reviewer prompt | the three questions of spec R6, the reference edits with the first version of each edited check, and the behaviours that are not pinned |
> | Failed verification | it is added to the last review round as a finding |
> | Exit list | a design decision, a public contract change or a data schema change |
>
> — `sad.md §5, «What `refactor` supplies», verbatim` · full text: [sad.md](../sad.md)

> 1. **One step line per part, one hash line** — Steps holds `restructure 1 (<part>)`, `restructure 2 (<part>)` and so on; the hash line `record` covers the goal, the checks and the parts.
>
> — `adr/0003-tick-each-part-as-its-own-step.md §Considered options, verbatim` · full text: [ADR-0003](../adr/0003-tick-each-part-as-its-own-step.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

The record is read by later runs, so its form is part of the contract:

> | Key | Type | Constraint |
> |---|---|---|
> | `name` | slug | `^[a-z0-9]+(-[a-z0-9]+)*$`, 1–40 characters, never built from credential-class text. A new standalone name is unused by every work, feature, task record, bug record and refactor record; a bound run uses the short name of its work |
> | `work` | `"NNN"` \| `none` | three digits; `none` for a standalone run |
> | `state` | enum | `open` · `done` · `split` · `moved-to-feature` |
> | `base` | commit SHA | the start commit, 7 to 64 hex digits; never `none` |
> | `created_at` | UTC time | `YYYY-MM-DDTHH:MM:SSZ` |
>
> — `contracts/cli.md §8.1, verbatim` · full text: [cli.md](../contracts/cli.md)

> | Section | Content | Hash line · first step a change unticks |
> |---|---|---|
> | `## Goal` | what is restructured and why, and the target structure in a few lines | `record` · pin |
> | `## Behaviour checks` | one line per behaviour: `- **BC-NN:** <behaviour> — <test, or command with saved output>`. With saved output also `Why no test: <reason>.`; a wrong behaviour that is kept also `Known bug: <fix command>` | `record` · pin |
> | `## Parts` | 1 to 5 lines: `- **GC-NN:** <part> — <goal check>`. The number is the number of the part | `record` · pin |
> | `## Not pinned` | users of the code that cannot run here, each with the reason, or `none` | `record` · pin |
> | `## Files` | one line per path: `` - `<path>` — <kind> ``, kind `code` · `check` · `text` | one line per file · pin for a `check`, otherwise restructure |
> | `## Saved content` | object ids of saved outputs, with the parts left out because they vary, and of the first version of each new check; or `none` | not hashed; an id proves its own content |
> | `## Reference edits` | one line per edit of a check: file, old and new reference; or `none` | not hashed; judged by the reviewer |
> | `## Steps` | the steps with `evidence` and `hashes`, one `restructure <n> (<part>)` line per part. Only while it applies: `` - open break: `<path>` <object id> ``, and as the last line `- stopped: <reason>` or `- moved-to-feature: <reason>` | not hashed |
> | `## Review rounds` | `done`, `limit` (3), one block per round | not hashed |
> | `## Remaining refactors` | after a split: the smaller refactors in order, each with its command; otherwise `none` | not hashed |
>
> — `contracts/cli.md §8.2, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-20 — happy path

> **Given** the released plugin
> **When** the plugin maintainer looks for the rules on names, masking, content hashes, re-runs, findings and stops
> **Then** each of them is written once and used by `refactor`, `task` and `fix`, and the latter two behave as before
>
> — `spec.md §5, AC-20, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Red: add the two new files to `SKILL_RULES` and `RECORD_TEMPLATES`, and change the self-tests that unpack exactly two entries — `scripts/validate_plugin.py`. The missing files are reported.
- [x] Write the template with the ten sections, the frontmatter, `limit: 3`, and comments as instructions, in the shape of `skills/task/templates/task.md` — `skills/refactor/templates/refactor.md`.
- [x] Start the rules file with «What refactor supplies», with the hash line in the form the validator reads: `<line>` is `record` and `<sections>` is `Goal|Behaviour checks|Parts|Not pinned` — `skills/refactor/references/refactor-rules.md`.
- [x] Do not link `../SKILL.md` yet: it does not exist before T8, and the link check would fail.

## Edge cases

| Case | Behaviour |
|---|---|
| a section covered by the hash line is renamed in the template | the validator names it; otherwise it would hash as empty input |
| a moved file | two lines under Files, because the hash command reads only the first path of a line |
| a `## ` line inside a section | forbidden by a comment in the template: it would end the section for the hash command |

## Definition of Done

- [x] the three checks reported the missing files before they existed and pass now
- [x] the hash command was run on a sample record, with its output in the evidence
