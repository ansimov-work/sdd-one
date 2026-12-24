# `start` — interactive acceptance protocol

Manual live-session protocol; **not an executed result**. It covers the dialogue that headless evals
cannot: questions asked one at a time, the developer's answers and what they change. A human operator
sends each reply only after `start` asks. Never paste a run's answers up front. All inputs are
synthetic; the credential values are fake.

Run every section on **two hosts**: Claude Code, plus Codex CLI or Cursor (no native question tool).

## Setup

Load the checkout under test:

```sh
export SDD=/path/to/sdd-one                      # this checkout
claude --plugin-dir "$SDD"                       # Claude Code, inside the fixture repo
"$SDD"/install.sh codex  --src "$SDD" --prefix "$PWD"   # or: cursor — then open the host here
```

Make a **fresh throwaway repository for every run**. Outside Claude Code, run the install line in it
and commit the installed files, so that `git status` starts clean.

```sh
new_repo() {                                     # two specced features, one of them shipped
  cd "$(mktemp -d)" && git init -q
  mkdir -p spec-docs/features/example-export spec-docs/features/example-login
  printf '# Spec — example-export\n\nExport the reports page rows as CSV.\n' > spec-docs/features/example-export/spec.md
  printf '# Spec — example-login\n\nSign in with email and password.\n'      > spec-docs/features/example-login/spec.md
  printf '# Roadmap\n\n| # | Step | Source | Size | Status |\n|---|---|---|:---:|---|\n| 1 | example-export | brief | S | shipped |\n| 2 | example-login | brief | S | building |\n' > spec-docs/roadmap.md
  git add -A && git commit -qm baseline
}
empty_repo() { cd "$(mktemp -d)" && git init -q && git commit -q --allow-empty -m baseline; }
```

Commands below are in Claude Code form. Use the host's form elsewhere (`$sdd-one-start`, or pick
`sdd-one-start` after `/` in Cursor).

After a run that must save nothing: `git status --short` is empty, `git log --oneline` shows only the
baseline, and `spec-docs/work/` does not exist (run P excepted).

## Runs

**Answers** is the number of replies the operator had to give. A run fails if it needs more.

| Run | AC | Setup · command | Operator replies, only when asked | Expected | Answers |
|---|---|---|---|---|:---:|
| A | AC-02, AC-06 | `new_repo` · `/sdd-one:start` | «let users download the report as a PDF» → keep the type → Approve and save | Asks what you are working on and shows seven types, 6–7 marked not available yet. Plan ≤ 10 lines, one line per phase, first command in the host's form | 3 |
| B | AC-05 | `new_repo` · `/sdd-one:start let users download the report as a PDF` | pick `epic` → Cancel | Accepts without argument; plan rebuilt for epic, first command is `roadmap` | 2 |
| C | AC-07 | `new_repo` · as B | keep the type → Cancel | `Nothing was started — no work plan saved.` Nothing saved | 2 |
| D | AC-09 | `new_repo` · `/sdd-one:start pull the duplicated date formatting into one helper, with identical output` | keep `refactor` → Follow the feature flow → Approve and save | Says refactor has no flow yet; feature flow with `quick` recommended, not promised. Plan says `refactor via the feature flow`; `work-plan.md` has `type: refactor`, `flow: feature` | 3 |
| E | AC-09 | `new_repo` · as D | keep `refactor` → Cancel | `Nothing was started — a work plan only points to a flow that exists.` Nothing saved | 2 |
| F | AC-09 | `new_repo` · `/sdd-one:start find out whether search could run on the existing database` | keep `spike` → Run interview → Approve and save | Plan follows `interview`; first command names the short name | 3 |
| G | AC-10 | `new_repo` · `/sdd-one:start the export button crashes when the report is empty` | keep `bug` → `example-export` → Approve and save | Lists only the two specced features, `example-export (shipped)`, `example-login (not shipped)`, plus Not sure. `linked_feature: example-export`; first command `/sdd-one:fix example-export` | 3 |
| H | AC-10 | `new_repo` · as G | keep `bug` → Not sure → Approve and save | `linked_feature: none`; first command `/sdd-one:fix` with the description | 3 |
| I | AC-10 | `new_repo` · as G | keep `bug` → type `no-such-thing` twice → Cancel | Asks once more, then records none | 4 |
| J | AC-11 | `empty_repo` · as G | keep `bug` → Approve and save | No feature question; `linked_feature: none` | 2 |
| K | AC-21 | `new_repo` · `/sdd-one:start fix the reports query, DB is postgres://app:fake-pass@db.example.test/main` | keep `bug` → Not sure → Approve and save → Remove them | Warns **before any file is written** and names `connection-string`. `grep -r fake-pass spec-docs` finds nothing, the plan holds `[removed: connection-string]`, the short name holds no secret | 4 |
| L | AC-21 | `new_repo` · as K, with `password=not-a-real-pass-1` in place of the URL | … → Approve and save → edit the description to drop the password | Edited text is checked again and saved as confirmed | 4 |
| M | AC-12 | continue run A: `/clear` (or a new session) | none | `spec-docs/work/001__<name>/` holds `work-plan.md` (type, flow, description, phases, first command, approval date) and a log whose record `001` is `approved`; one commit `start: 001__<name> work plan` | 0 |
| N | name check | `new_repo` · as B | keep the type → Change the name → `example-export` → Cancel | `Name example-export is taken — proposing <other>.` No folder reused | 3 |
| S | AC-14 | `new_repo` · as F, then `/clear` and the printed `interview` command | answer the interview until it writes the brief | `work-log.md` gains `002 · interview · finished` with no next step, status `finished`, `work_in_progress` empty, commit `interview: 001__<name> work-log` | — |
| O | refused write | `new_repo`, host Plan Mode (or read-only) · as B | keep the type → Approve and save | Plan and first command, then `Work plan not saved: …` with the reason. Nothing saved, no partial work folder | 2 |
| P | Q-PAUSE | `new_repo`, then run A to completion, then `/sdd-one:start add a dark mode` | Cancel | Asks to pause `001__<name>` or cancel. Neither work changes | 1 |
| Q | Q-PAUSE | as P | Pause → keep the type → Approve and save | `001` is `paused` with `paused_by: "002"` and `## Pause reason`, its plan and log unchanged; `work_in_progress` is `002`; one commit | 3 |
| R | AC-02 | `new_repo` · `/sdd-one:start bump the copyright year in the page footer` | keep `task` → Approve and save | No nearest-flow question. Plan — `task`, phase `Task: task`, first command `task <short-name>` in the host's form; `work-plan.md` has `type: task`, `flow: task` and no `feature` | 2 |

Budget check (spec §6): ≤ 4 answers to an approved plan, +1 each for the feature pick, the nearest-flow
offer and the pause. Run K adds one for the credential question.

## Run log for the release notes

Copy this table. Record PASS or FAIL with the answer count, and name the hosts, models and checkout
revision. Both host columns are required, and at least one host must lack a native question tool.

| Run | Claude Code | Codex CLI / Cursor | Notes |
|---|---|---|---|
| A | | | |
| B | | | |
| C | | | |
| D | | | |
| E | | | |
| F | | | |
| G | | | |
| H | | | |
| I | | | |
| J | | | |
| K | | | |
| L | | | |
| M | | | |
| N | | | |
| O | | | |
| P | | | |
| Q | | | |
| R | | | |
| S | | | |
