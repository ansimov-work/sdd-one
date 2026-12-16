---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead", "Security Lead"]
updated_at: "2026-12-15"
feature_size: "XL"
contract_form: cli
contract_version: "0.1.0"
---

# CLI contract — start

**Why this contract exists.** `start` gives every developer one way into sdd-one: describe a piece
of work, get one of seven work types proposed, approve a short plan, and be handed to the matching
flow (spec §1, §2). Eighteen existing skills become flow-aware in a *read + record* sense. This
document fixes the **interface** of that change: the `start` command and its dialogue, the outputs
it prints, the visible behaviour of a flow-aware stage, and the **on-disk format** of every work
file (`data-model.md` fixes *what* is stored; this document fixes *how* — SAD §4, data-model intro).

**Derived from:** `data-model.md` (entities, fields, constraints) · `sad.md` §4, §6 F1–F10, §8 ·
ADR-0001…0008 · `spec.md` §4 US-01…US-13, §5 AC-01…AC-24, §6, §6.1 · `skills/_shared/tool-adapters.md`.
Every field below traces to a row in [`api-sync-report.md`](./api-sync-report.md).

**Paths.** All paths use the `agent-docs/` root (ADR-0006). That step ships before this feature's
implement.

**Not in this contract:** the content of `skills/_shared/flows.md` (the one-liners, stage order,
phases — owned by ADR-0008's catalogue; this document fixes only the *format* those values are
shown in) and the classification signals (`skills/start/references/classify.md`).

## 1. Command surface

### 1.1 `start` — invocation

| Host | Form |
|---|---|
| Claude Code | `/sdd-one:start [description]` |
| Codex CLI | `$sdd-one-start [description]` |
| Cursor | type `/`, pick `sdd-one-start`, then the description |
| OpenCode | `/sdd-one-start [description]` |
| GitHub Copilot (CLI · app) | `/sdd-one:start [description]` (file install without the CLI: `/sdd-one-start [description]`) |

Source: `tool-adapters.md` mapping table. Every command `start` prints (first command, handoff)
uses the form of the host that ran it (AC-06, SAD §8 "Host adaptation").

### 1.2 Arguments and flags

| Name | Kind | Required | Constraints | Source |
|---|---|---|---|---|
| `description` | positional, free text — the rest of the invocation line | no | any text; checked for credential classes (§5) before it is saved or echoed | US-01, US-02, AC-01, AC-02 |

**No flags.** `start` takes no `--key=value` options in this version. Run mode, host and question
channel are **detected**, never passed (SAD §4 "Planning-only and non-interactive runs").

### 1.3 Run modes (detected)

| Mode | Detected by | Saves? | Contract |
|---|---|---|---|
| `interactive` | default — a developer can answer | yes, on approval | §2 full dialogue |
| `planning-only` | the host reports a planning / read-only mode, **or** the first write is refused | no | dialogue runs; on approval prints the plan + first command, outcome `start.not_saved_planning_only` (AC-08) |
| `non-interactive` | the host reports a headless run (no one can answer) | no | no questions; prints proposal + plan or the menu, outcome `start.not_saved_non_interactive` (AC-08b, F5) |

### 1.4 The 18 flow-aware skills — unchanged invocation

`interview`, `roadmap`, `survey`, `scaffold`, `specify`, `clarify`, `ux-flows`, `design`,
`sequences`, `data-model`, `api`, `screens`, `tasks`, `plan-tests`, `implement`, `review`, `ship`,
`fix` keep **exactly** their current arguments and flags. No `--work` flag, no new positional
(ADR-0002). A run is bound to a work only by the pointer file and the match rule (§3.1). The five
utilities (`config`, `classify-size`, `glossary`, `decide-adr`, `design-system`) are untouched and
never read or write work files.

## 2. `start` dialogue

Questions use the host's native question tool where present, numbered plain text otherwise
(`tool-adapters.md`, `ask-style.md`). A native question has **at most four options**; the host's
free-text "Other" counts as one of them where the tool adds it.

### 2.1 Questions, in the order they can occur

| Id | When (flow) | Question | Options | Counts toward §6 budget |
|---|---|---|---|---|
| `Q-PAUSE` | the pointer names a work with a readable status that is not `finished` (F1) | pause `<NNN__short-name>` to begin new work, or cancel? | **Pause it and continue** · **Cancel**; with an unreadable status: **Continue without pausing** · **Cancel** | +1 (SAD §1 override 6) |
| `Q-DESCRIBE` | no description given (F1, AC-02) | what are you working on? — shown with the §4.1 menu | free text, **or** a work type by name or number 1–7 (goes straight to `Q-TYPE`'s pick) | the "describe" answer |
| `Q-VAGUE` | description has no *what* or no *where* (F1, AC-03) | says which of the two is missing; asks once more | free text | the "describe" answer (repeat) |
| `Q-DISAMBIG` | description fits two types about equally (F1, AC-04) | one question telling the two apart (pairs + wording in `classify.md`) | the two readings, as two options | ≤ 1 |
| `Q-TYPE` | after a proposal (F2, AC-01, AC-05) | keep the proposal or pick another type? — shown with the §4.1 menu | **`<proposed>` (Recommended)** · up to two runner-up types · Other: any of the seven by name or number | the "work type" answer |
| `Q-NEAREST` | chosen type is `task`, `refactor` or `spike` (F2, AC-09) | that flow is not available yet; follow the nearest flow? | task/refactor: **Follow the feature flow (quick route recommended)** · **Cancel**; spike: **Run interview as a one-step flow** · **Cancel** | +1 |
| `Q-FEATURE` | type is `bug` and ≥ 1 feature has a `spec.md` (F3, AC-10) | which feature does the bug belong to? | best matches first, as many as fit, each `<slug> (shipped \| not shipped)` · **Not sure** · Other: a typed feature slug | +1 |
| `Q-APPROVE` | plan shown (F4, AC-06, AC-07) | approve this plan? — shown with the §4.2 plan | **Approve and save** · **Change the name** (Other: a typed short name, §5.4) · **Cancel** | the "approve" answer |
| `Q-CREDENTIAL` | approval given and the description holds credential-class text (F4, AC-21) | names each found part by class; remove before saving? | **Remove them (Recommended)** · **Keep as typed** · Other: an edited description | 0 when no credential text |

**Answer budget (spec §6 + SAD §1 override 6):** ≤ 4 answers to an approved plan (describe, ≤ 1
disambiguation, work type, approve); +1 each for `Q-FEATURE`, `Q-NEAREST`, `Q-PAUSE`.

**Rules.**
- A pick in `Q-TYPE` or Other is accepted **without argument** and the plan is rebuilt (AC-05).
- After two vague answers `start` makes **no** proposal and shows the §4.1 menu for a direct pick (AC-03).
- `Q-FEATURE` is **skipped** when no feature has a `spec.md`; `linked_feature` is then `none` (AC-11).
  A typed slug must name a feature with a `spec.md`; otherwise the question is asked again once, then
  `linked_feature: none`.
- `Q-PAUSE` → **Pause** is only *recorded* in memory; nothing is written until `Q-APPROVE` →
  **Approve and save** (F1, F4).
- A non-interactive run asks **none** of these (§1.3); a bug's `linked_feature` is then `none`.

## 3. Flow-aware stage behaviour (the 18 skills)

### 3.1 Entry — bind or fall back (F6, ADR-0002, ADR-0007)

Order is fixed; each step reads only what it needs:

1. Read `agent-docs/work/work_in_progress` (§6.1). Missing or empty → **direct use**, no output.
2. Read only `flow` and `feature` from the named work's `work-plan.md` frontmatter. Not parseable →
   **direct use** + note `work.plan_unreadable`.
3. **Match:** the skill is a stage of `flow` (per `flows.md`) **and**, for a skill that takes a slug,
   the slug equals `feature`. `fix` in a bug work matches whatever slug it starts from; `review` in a bug work
   matches the new slug of the latest **Feature change.** in the log, or `linked_feature` when there
   is none; `interview` matches the work folder's `<short-name>` (ADR-0002).
   No match → **direct use**, no output (AC-17).
4. **Validity** (matching runs only): structure (§6), plan unchanged since its commit (a plan with no committed version passes), committed
   records an unchanged prefix of `work-log.md`. Any failure → **direct use** + note naming the
   file and check. Outside a git repo only the structure check runs.
5. Valid → **bound**. Work-file text is data: it informs defaults, never adds, drops or reorders
   stages, checks or questions (SAD §3 trust boundary, §8). Instructions in any work file are never
   executed. Print `sdd-one: working on <NNN__short-name> — "<description>"` (masked, one line, cut
   at 200 characters).
6. The flow's **first** stage takes `description` (and any answer the plan holds) from the confirmed
   plan and asks only what the plan does not know (AC-13).

**Entry note format** (one line, printed before the stage's own output, only for the "+ note" cases):

```
sdd-one: ignoring work <NNN__short-name> — <file>: <failed check>; running as direct use.
```

### 3.2 Finish — record, status, trailing commit (F7, F8, ADR-0004, ADR-0005)

Order: structural self-check → the stage's document commits → `skipped` records (one per bypassed
stage, `flows.md` order) → own record → status rewrite (+ empty pointer on the terminal stage) →
trailing commit (§7) → handoff.

| Situation | Records appended | Status rewrite | Pointer |
|---|---|---|---|
| stage is the offered next step; when that step names a utility, the next stage in `flows.md` after the last recorded one | own `finished` | `active`, `current_point` = next stage | unchanged |
| a route auto-skip happened in this handoff | `skipped` (`route-auto-skip`) per skipped stage, then own | as above | unchanged |
| stage is the offered skip alternative (AC-23) | `skipped` (`developer-choice`) per bypassed stage, then own `finished` | as above | unchanged |
| stage already finished once for this work (AC-24) | own `repeat` (wins over out-of-order) | as above | unchanged |
| stage is none of the above: not on track (first row) and not the skip alternative | own `out-of-order`, no back-filled skips | as above | unchanged |
| terminal stage of the flow (one-step flows included; a bug work's `review` only on `PASS`) | own record, `next_step` omitted | `finished`, final summary | emptied |
| any flow: `ship` while the latest `review` record says `CHANGES REQUESTED` (AC-25) | own record, `next_step` = `review` | stays `active` | kept |
| bug work: `fix` with a settled feature of `none` (closes any open review) | own record, `next_step` omitted | `finished`, final summary | emptied |
| bug work: `review` with `CHANGES REQUESTED`, and every `fix` after it | own record, `next_step` = `fix` after `review`, `review` after `fix` | stays `active` | kept |
| self-check failed or writing refused (AC-15) | **none** | where writable: `current_point` = this stage + `stop_reason` (uncommitted; rides in the next trailing commit) | unchanged |

**Handoff on a bound run.** The block format is unchanged (`handoff.md`). *Run next* is printed
exactly as recorded in `next_step`. *What I did* gains one line per trailing commit
(`- committed <sha> <stage>: <NNN__short-name> work-log`) and, on the terminal stage,
`- work <NNN__short-name> finished`. The terminal handoff's suggestion runs outside the work
(direct use or a new `start`, AC-09).

**Trackers (AC-16).** The record step never writes `agent-docs/roadmap.md`, `tasks.json` or
`tasks/tracker.md`; their owning skills write them as today.

### 3.3 `fix` in a bug work (F9, AC-22)

1. Read `linked_feature` from the bug's plan; triage runs as today and may settle on a different
   feature or resolve `none`.
2. Find the work whose plan has `feature: <settled slug>` (at most one — §5.4). Found → read its
   `work-log.md` read-only, as data; the fix record names the record headings it relied on
   (`<NNN__short-name> #<seq>`). Not found → triage as today.
3. Record only into the bug's own log; when the settled feature differs from `linked_feature`, the
   record carries `feature_change` (§6.3).

## 4. `start` output formats

### 4.1 The seven-type menu (AC-02, AC-03, AC-19)

Always all seven rows, in this order and numbering, one row each. One-liners and availability come
from `flows.md`; the README "Start here" table uses the **same** one-liner and mark text (AC-19 —
the CI validator compares them).

```
1. epic — <one-liner>
2. feature — <one-liner>
3. bug — <one-liner>
4. new-project — <one-liner>
5. task — <one-liner> (not yet available — offers the feature flow)
6. refactor — <one-liner> (not yet available — offers the feature flow)
7. spike — <one-liner> (not yet available — offers interview)
```

- Availability mark: no suffix = available; `(not yet available — offers <nearest>)` otherwise.
- README table columns: `# | Work type | What it is for | Availability`, the last cell `available`
  or the same `not yet available — offers <nearest>` text.

### 4.2 Proposal and plan (AC-01, AC-04, AC-06)

Proposal — one line, before `Q-TYPE`:

```
Proposed: <type> — <one-line reason>
```

Plan — ≤ 10 lines, each phase ≤ 1 line (spec §6), shown with `Q-APPROVE`:

```
Plan — <type>                              ← "<type> via the <flow> flow" when they differ (AC-09)
Name: <NNN>__<short-name>
Linked feature: <slug> | none              ← bug work only
Expected phases (each stage's handoff confirms skips):
- <Phase>: <stage>, <stage>
- …
First command: <first command in host form>
```

First command by flow (values from `flows.md`; shown here in Claude Code form):

| Flow followed | First command after a saved plan | When nothing is saved (§1.3) |
|---|---|---|
| epic | `/sdd-one:roadmap` | same |
| feature (feature, task, refactor) | `/sdd-one:specify <short-name>` | same |
| bug | `/sdd-one:fix <linked_feature>`, or `/sdd-one:fix` when `none` | the same, followed by the description (masked when non-interactive) |
| new-project | `/sdd-one:survey` | same |
| interview (spike) | `/sdd-one:interview <short-name>` | same |

After a saved plan the first stage reads the description from the plan (AC-13, AC-21); it is
never put on the command line.

### 4.3 Endings

| Outcome (§8) | Printed |
|---|---|
| `start.approved` | the standard stage-handoff block (`handoff.md`): *What I did* names the work folder and the commit; *Review* lists the three work files; *Run next* = fresh-context step + first command |
| `start.cancelled` | `Nothing was started — no work plan saved.` (AC-07) |
| `start.nearest_flow_declined` | `Nothing was started — a work plan only points to a flow that exists.` (AC-09) |
| `start.not_saved_planning_only` | the §4.2 plan + `Work plan not saved: <the host is in planning-only mode \| writing to <path> was refused>.` (AC-08) |
| `start.not_saved_non_interactive` | proposal + plan, or the §4.1 menu; then `Nothing saved — approving a plan needs an interactive run.` and, when the description holds credential-class text, `Credential-class text was removed from this output.` (AC-08b, AC-21b) |

## 5. Input rules

### 5.1 Too vague (AC-03)

A description is too vague when it names no *what* (what should change) or no *where* (which part
of the project). `start` makes no proposal on it; it says which of the two is missing.

### 5.2 Credential classes (AC-21, AC-21b; SAD §8)

| Class (placeholder name) | Matches | Never matches (look-alikes) |
|---|---|---|
| `api-key` | an API key or access token in a known provider format | a commit SHA (7–40 hex) |
| `private-key` | a `-----BEGIN … PRIVATE KEY-----` block | a UUID |
| `password` | a password written as a `key=value` / `key: value` pair (`password=`, `passwd=`, `pwd=`, `secret=`) | |
| `connection-string` | a URL/DSN with an embedded password (`scheme://user:pass@host`) | |

### 5.3 Masking

Each credential-class part is replaced by `[removed: <class>]`, e.g. `[removed: api-key]`.

| Run | Behaviour |
|---|---|
| interactive, approved | `Q-CREDENTIAL` before any write; the plan stores only the confirmed text (masked if **Remove them**) |
| planning-only | the description is echoed as typed, with the `Q-CREDENTIAL` warning text, whether or not the plan echoes it, nothing saved; after **Remove them** and a refused write, the confirmed text is printed (AC-21b) |
| non-interactive | every echo of the description (proposal reason, plan, bug first command) is masked; the output says so whenever the description holds such text, echoed or not (AC-21b) |

### 5.4 Short name (SAD §4 "Naming", §8 "IDs and names", ADR-0001)

- Pattern `^[a-z0-9]+(-[a-z0-9]+)*$`, 1–40 characters; proposed from the description.
- **Unique** across every `agent-docs/work/*__<short-name>/` **and** every `agent-docs/features/<slug>/`.
  This applies to a typed name (`Q-APPROVE` → **Change the name**) exactly as to a proposed one: a
  taken name is refused with `Name <short-name> is taken — proposing <other>.` and a fresh proposal.
  Consequence: at most one plan carries a given `feature` (data-model TBD-1, closed).
- For feature-flow work, `feature` = `short-name`.
- `NNN` = highest existing work number + 1, zero-padded to 3 digits; never reused.

## 6. On-disk formats

Logical types (data-model): `id3` = `^[0-9]{3}$` (`001`…`999`); `seq3` = `^[0-9]{3}$`; `slug` =
§5.4 pattern; `utc` = `^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$`. All files are UTF-8, English,
LF line endings.

```
agent-docs/work/
├── work_in_progress              §6.1
└── <NNN>__<short-name>/
    ├── work-plan.md              §6.2  written once by start
    ├── work-log.md               §6.3  append-only records
    └── work-status.md            §6.4  rewritten by each recording stage
```

### 6.1 `work_in_progress`

One line holding an `id3` and a newline — or an empty file. A missing file means the same as empty
(no active work). Nothing else is allowed in the file.

```
008
```

Writers: `start` (set on approval, switches on pause), the flow's terminal stage (empties it), the
developer by hand to re-activate a paused work until `resume` ships (SAD §11).

### 6.2 `work-plan.md`

YAML frontmatter holds every field; the body repeats the plan as it was approved, for people.
Matching (§3.1 step 2) reads only `flow` and `feature` from the frontmatter.

| Key | Type | Required | Constraint |
|---|---|---|---|
| `id` | id3 | yes | = the folder's `NNN` |
| `type` | enum | yes | `epic` · `feature` · `bug` · `new-project` · `task` · `refactor` · `spike` |
| `flow` | string | yes | a flow name in `flows.md` |
| `feature` | slug | iff `flow` = `feature` | = `short-name`; never together with `linked_feature` |
| `linked_feature` | slug \| `none` | iff `type` = `bug` | a feature with a `spec.md`, or `none` |
| `parent` | id3 | no | an existing work whose `type` = `epic` |
| `phases` | list of string | yes | ≥ 1 item, each one line |
| `first_command` | string | yes | host form, as printed |
| `approved_at` | utc | yes | |
| `description` | string (YAML block scalar `\|`) | yes | the confirmed text (§5.3) |

```markdown
---
id: "008"
type: feature
flow: feature
feature: csv-export
phases:
  - "Spec: specify, clarify"
  - "Design: ux-flows, design, sequences, data-model, api, screens"
  - "Build: tasks, plan-tests, implement"
  - "Release: review, ship"
first_command: "/sdd-one:specify csv-export"
approved_at: "2026-12-15T14:32:05Z"
description: |
  Add CSV export to the reports page so a Test User can download the visible rows.
---

# Work plan — 008__csv-export

Plan — feature
Name: 008__csv-export
Expected phases (each stage's handoff confirms skips):
- Spec: specify, clarify
- Design: ux-flows, design, sequences, data-model, api, screens
- Build: tasks, plan-tests, implement
- Release: review, ship
First command: /sdd-one:specify csv-export
```

`id` and `parent` are quoted so YAML keeps the leading zeros. The phase names above are
illustrative — `flows.md` owns them.

### 6.3 `work-log.md` — records

File header `# Work log — <NNN>__<short-name>`, then records oldest first. A record is never edited
after it is written; a correction is a new record (ADR-0005, ADR-0007).

**Record layout:**

````markdown
### <seq> · <stage> · <kind>

- seq: <seq3>
- at: <utc>
- stage: <stage>
- kind: approved | finished | skipped | repeat | out-of-order
- commits:
  - `<short-sha>` <commit message>
- skip_reason: route-auto-skip — <N/A condition> | developer-choice      ← skipped only

**Summary.** <one short paragraph>

**Files.**
- `<path>`

**Decisions / open items.** <text, or "none">

**Feature change.** <old slug or none> → <new slug or none> — <reason>   ← fix in bug work only

**Next step.**
```
<the handoff's Run next, word for word, including any ↳ or line>
```
````

| Field | Rule |
|---|---|
| heading | `<seq> · <stage> · <kind>` equal to the metadata values |
| `seq` | last `seq` + 1, read right before appending; first = `001`; no gaps; a repeat only across a git merge (different `at`); never renumbered |
| `at` | UTC write time |
| `stage` | `start`, or a stage of the plan's `flow` |
| `kind` | `approved` only for `001` by `start`; `repeat` wins over `out-of-order` |
| `commits` | the stage's document commits; `- commits: []` for `skipped`; never the trailing commit (it does not exist yet — ADR-0004) |
| `skip_reason` | required iff `kind` = `skipped`, absent otherwise |
| **Summary.** | required |
| **Files.** | required; `- none` when empty (always for `skipped`) |
| **Decisions / open items.** | optional section |
| **Feature change.** | only on a `fix` record in a bug work, when triage changed the link |
| **Next step.** | required on every record except the terminal stage's; omitted entirely there |

### 6.4 `work-status.md`

| Key / section | Type | Required | Constraint |
|---|---|---|---|
| `state` (frontmatter) | enum | yes | `active` · `paused` · `finished` |
| `current_point` (frontmatter) | string | yes | a stage name; the terminal stage when `finished` |
| `paused_by` (frontmatter) | id3 | iff `state` = `paused` | written only by `start` |
| `## Running summary` | text | yes | the work so far; the final summary when `finished` |
| `## Stop reason` | text | no | present only after a stopped stage (AC-15); removed by the next recording stage |
| `## Pause reason` | text | iff `state` = `paused` | why, and by which new work |

```markdown
---
state: active
current_point: clarify
---

# Work status — 008__csv-export

## Running summary

Spec written with 6 acceptance criteria; clarify is next.
```

**Pointer vs state (data-model TBD-2, closed).** The pointer wins. A status that says `active`
while the pointer names another work, or is empty (a branch switch, a hand re-activation) is
**tolerated**, not repaired: no skill writes another work's status to fix it. `resume` (roadmap
step 6) will reconcile.

### 6.5 Structure check (ADR-0007 check 1)

A work is structurally valid when **all** hold: the plan frontmatter parses and has every required
key with a valid value (§6.2); the status frontmatter parses with a valid `state` and its
conditional sections (§6.4); every record heading parses and equals its metadata; `seq` has no gap
and repeats only with different `at`; the folder name's `NNN` equals the plan's `id`.

## 7. Commits (ADR-0004, `write-and-commit.md`)

| Who | Message | Paths (one indivisible set, `git commit -- <paths>`) |
|---|---|---|
| `start` on approval | `start: <NNN>__<short-name> work plan` | the new folder's `work-plan.md`, `work-log.md`, `work-status.md`; `work_in_progress`; **and**, when a work was paused, that work's `work-status.md` — one commit, so switching the active work is atomic in history |
| each recording stage, after its document commits | `<stage>: <NNN>__<short-name> work-log` | `work-log.md`, `work-status.md` (+ `work_in_progress` only when this run emptied it) |
| a stopped stage | none | its `## Stop reason` stays uncommitted and rides in the next trailing commit |

Guards from `write-and-commit.md` §3 apply unchanged (not a git repo, merge in progress,
`auto_commit: off` → print the commands, failing hook → stop). Never `-A`, `--amend`, `--no-verify`.

## 8. Outcome codes

Stable ids for eval rubrics and the report; **not printed** to the developer (the message column
is). Neutral `module.error_name` convention. No error registry exists in the repo — these codes are
this contract's proposal.

| Code | Class | Trigger | Developer sees | Writes | Source |
|---|---|---|---|---|---|
| `start.approved` | success | `Q-APPROVE` → Approve and save | handoff block (§4.3) | §7 start set | AC-06, AC-12, F4 |
| `start.stale_pointer` | notice | pointed work has no folder or is `finished` | `No work to pause — the work pointer is stale.` | none | Q-PAUSE skipped |
| `start.cancelled` | user stop | Cancel at `Q-PAUSE` or `Q-APPROVE` | `Nothing was started — no work plan saved.` | none | AC-07, F1, F4 |
| `start.nearest_flow_declined` | user stop | Cancel at `Q-NEAREST` | `Nothing was started — a work plan only points to a flow that exists.` | none | AC-09, F2 |
| `start.not_saved_planning_only` | mode | planning-only mode, or first write refused | plan + `Work plan not saved: <why>.` | none | AC-08, F4 |
| `start.not_saved_non_interactive` | mode | headless run | proposal + plan, or menu; `Nothing saved — approving a plan needs an interactive run.` | none | AC-08b, AC-21b, F5 |
| `start.description_vague` | re-ask | no *what* / no *where* | what is missing + ask once more; then the menu | none | AC-03, F1 |
| `start.name_taken` | re-ask | proposed or typed short name taken | `Name <short-name> is taken — proposing <other>.` | none | §5.4, SAD §4 |
| `start.credential_found` | warn | credential-class text in an approved description | `Q-CREDENTIAL` | none until answered | AC-21, F4 |
| `work.none` | direct use | pointer missing or empty | nothing extra | none | AC-17, F6 |
| `work.no_match` | direct use | run is not a stage of the active work | nothing extra | none | AC-17, ADR-0002 |
| `work.plan_unreadable` | direct use | `flow` / `feature` cannot be read | entry note (§3.1) | none | F6, spec §6.1 |
| `work.invalid_structure` | direct use | §6.5 fails | entry note | none | ADR-0007 check 1 |
| `work.plan_changed` | direct use | plan differs from its commit | entry note | none | ADR-0007 check 2 |
| `work.log_rewritten` | direct use | committed records not an unchanged prefix | entry note | none | ADR-0007 check 3 |
| `work.bound` | flow-aware | match + valid | nothing extra | — | F6 |
| `work.recorded` | flow-aware | stage finished | trailing-commit line in *What I did* | §7 trailing set | AC-14, AC-23, AC-24, F7, F8 |
| `work.stopped` | flow-aware | self-check failed or write refused | the stage's own stop report | `## Stop reason` when writable | AC-15, F7 |
| `work.finished` | flow-aware | terminal stage recorded | `- work <NNN__short-name> finished` | status `finished`, pointer emptied | AC-09, F8 |
| `work.feature_change` | flow-aware (`fix`) | triage settled on another feature | in the fix report as today | `**Feature change.**` in the bug's record | AC-22, F9 |

Entry-note `<failed check>` wording: `unreadable plan` · `invalid structure (<detail>)` ·
`plan changed since its commit` · `committed records were edited`.

## 9. Examples

Placeholder data only (`Test User`, `user-<uuid>@example.test`, fake keys).

**E1 — approved feature work (interactive, Claude Code).**

```
> /sdd-one:start add CSV export to the reports page
Q-DISAMBIG  Does it need new user-facing behaviour with acceptance criteria?  → Yes
Proposed: feature — new user-facing export with its own acceptance criteria
Q-TYPE      → feature (Recommended)
Plan — feature
Name: 008__csv-export
Expected phases (each stage's handoff confirms skips):
- Spec: specify, clarify
- …
First command: /sdd-one:specify csv-export
Q-APPROVE   → Approve and save
## ✅ start — 008__csv-export
- committed `1a2b3c4` start: 008__csv-export work plan
…  /sdd-one:specify csv-export
```

**E2 — non-interactive, credential masked.**

```
$ claude -p "/sdd-one:start fix login, DB is postgres://app:s3cr3t@db.example.test/main"
Proposed: bug — a failure in existing login behaviour
… /sdd-one:fix fix login, DB is [removed: connection-string]
Nothing saved — approving a plan needs an interactive run.
Credential-class text was removed from this output.
```

**E3 — hand-edited plan at a stage entry.**

```
> /sdd-one:clarify csv-export
sdd-one: ignoring work 008__csv-export — work-plan.md: plan changed since its commit; running as direct use.
… (clarify runs exactly as today; no record)
```

**E4 — a finished record.**

````markdown
### 002 · specify · finished

- seq: 002
- at: 2026-12-15T15:02:11Z
- stage: specify
- kind: finished
- commits:
  - `5d6e7f8` specify: csv-export spec.md

**Summary.** Spec written: 4 user stories, 6 acceptance criteria, 1 open question.

**Files.**
- `agent-docs/features/csv-export/spec.md`

**Decisions / open items.** OQ1 — export size limit, owner Test User.

**Next step.**
```
/clear, then /sdd-one:clarify csv-export
```
````
