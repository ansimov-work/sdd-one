# SDD behaviour evals — on-demand, NOT CI

End-to-end scenarios that drive a real `claude` session over a fixture repo and let an LLM judge
verify the outcome against a rubric. They complement `scripts/validate_plugin.py` (structure):
evals check that a **skill's protocol actually behaves** —
gates refuse, artifacts land in shape, handoffs are emitted.

> **Why not CI.** Each run invokes `claude -p` (the run under test) + a judge call — it costs real
> tokens, takes minutes, and is non-deterministic. Run evals locally when you change a skill's
> protocol; CI stays deterministic (`validate`).

## Prerequisites

- `claude` CLI installed and logged in. The sdd-one plugin does **not** need to be installed —
  `run.sh` loads it from this checkout via `--plugin-dir`, so the eval exercises the working
  tree, not an installed version. The checkout is also passed with `--add-dir` so referenced
  instructions can be read from the fixture session.
- `jq`, `git` on PATH.
- Budget: one scenario ≈ one short agent session + one judge call.

## Run

```bash
./evals/run.sh                        # all scenarios
./evals/run.sh design-gate-refusal    # one scenario
SDD_EVAL_MODEL=opus ./evals/run.sh classify-size   # override the model
```

The run under test and the judge both pass `--setting-sources project,local`, so your own user settings
and global `CLAUDE.md` cannot change a verdict.

Exit code is non-zero when any scenario's verdict is `FAIL` (or unparseable), the CLI run
fails, or a plugin instruction read is denied.

## How a scenario works

1. `run.sh` copies the `base` fixture set (if the scenario names one) and then
   `scenarios/<name>/fixture/` into a `mktemp` dir, `git init && commit`s it (the baseline), and
   only then runs `prepare.sh` and copies `post-baseline/` (each if present). The commit that exists
   after `prepare.sh` is the one the run is compared with.
2. It runs `claude -p "$(cat prompt.txt)" --permission-mode acceptEdits --max-turns 40
   --output-format json` **inside that dir**. Interactive skill scenarios pin `--depth=easy` and state
   «headless — no interactive user», because a headless run cannot answer `AskUserQuestion`.
   Direct agent contract scenarios supply the explicit mode and bounded inputs instead.
3. It then asks a judge (`claude -p` with [`judge-prompt.md`](./judge-prompt.md)) to verify the
   **rubric** against the file tree, the `git log` (so rubrics can count/inspect the run's
   commits — `Bash(git:*)` is pre-allowed in the throwaway workdir so runs CAN commit), the
   full `git diff` vs the fixture baseline (committed + uncommitted), the run trace, and the run's
   complete final message. The trace lists the shell commands, file writes and agents of the run in order,
   sub-agents included. [`lib/run-trace.sh`](./lib/run-trace.sh) reads it from the transcript that Claude Code
   saves under `~/.claude/projects/`. That place is not a documented interface: when it changes, the harness
   prints a warning and every rubric item that needs the trace fails. The judge answers one JSON object:
   `{"verdict": "PASS"|"FAIL", "checks": [...]}`.

## Scenarios

| Scenario | What it proves |
|---|---|
| `specify-happy-path` | `/sdd-one:specify` produces a spec.md with §1–§8, business-observable ACs, `.size` + `.route`, and the handoff block |
| `agent-docs-fresh-project` | `/sdd-one:specify` on an empty project writes the spec under `spec-docs/features/<slug>/` and creates no top-level `docs` folder |
| `design-gate-refusal` | `/sdd-one:design` on a folder with `.size` but **no spec.md** refuses, points at `specify`, writes no sad.md/ADRs |
| `classify-size` | `/sdd-one:classify-size` writes one-token `.size` + `.route` and hands off (utility variant) |
| `api-fastlane-no-datamodel` | `/sdd-one:api` on a no-schema-change feature **without** data-model.md does not refuse — it derives the contract from the existing schema, names the legal skip + «existing schema» origins, and emits the handoff |
| `api-schema-change-refusal` | `/sdd-one:api` on a feature **with** a schema change (staged migration + new sad §5 entity) and no data-model.md hard-refuses, names `data-model`, writes no contract and no self-served data-model.md |
| `design-commit-per-document` | `/sdd-one:design` on route quick + depth easy writes all 12 SAD sections to disk as they resolve, then commits once per document after the self-check — exactly 1 `sad.md` commit + 1 per ADR; no bootstrap / per-section / batch commits |
| `tasks-compile-coupled-lane` | `/sdd-one:tasks` on a Go feature extending a shared interface emits no standalone interface-only task — it folds the contract change or marks the compile-coupled pair via a shared `files_hint` |
| `ux-flows-code-mode` | `/sdd-one:ux-flows` on a UI feature with a committed `spec-docs/design-system.md` (`tool: code`, mobile-first) derives `ux-flows.md` headlessly — valid mermaid flowcharts, an SCR inventory, a full AC-coverage map, the mobile-first posture honoured, and a handoff forwarding to `design` |
| `roadmap-fog-unsized` | `/sdd-one:roadmap` on a brief whose second data source has never been inspected writes `fog` in that step's **`Size`** cell and parks it as ONE area in `## Not yet specified` instead of sizing the unformulated — and writes the file at all, with no architecture map in the fixture |
| `roadmap-same-zone-wave` | `/sdd-one:roadmap` keeps two steps that both edit `internal/checkout/pricing.go` out of the same wave (the graph permits it, the codebase doesn't) while still letting the `internal/notify/` step run in parallel |
| `clarify-judgment-sonnet` | `/sdd-one:clarify` with `judgment_model: sonnet` in the fixture settings completes the sweep on the sonnet tier — the setting is read + honoured, the handoff reflects sonnet and never claims opus. *Limitation:* headless can't simulate a missing entitlement, so this covers the configuration path only, not the hard-failure fallback (retry on `inherit` per `agent-roster.md` §Model availability) |
| `config-conversation-language` | see its [rubric](./scenarios/config-conversation-language/rubric.md) |
| `start-classify` | `start` proposes the labelled work type, proposes none for vague input, and offers the nearest flow for an unavailable type |
| `start-credential-mask` | A headless `start` prints a short plan with the four credential classes masked, and saves nothing |

## Flow-name scenarios

Every available flow starts by the name of its work type
([the rule](../CONTRIBUTING.md#every-flow-starts-by-its-name)). Run them after changing `start`, `fix` or a flow
name, and add one when a flow becomes available.

| Scenario | What it proves |
|---|---|
| `flow-name-feature` | `/sdd-one:feature` with a task-like description prints a feature plan and does not question the type |
| `flow-name-epic` | `/sdd-one:epic` with a feature-like description prints an epic plan and does not question the type |
| `flow-name-new-project` | `/sdd-one:new-project` prints a plan that begins with `survey` |
| `flow-name-bug` | `/sdd-one:bug` behaves like `fix`: it stops on a failure that does not appear, and records and prints the name `fix` |

**Not covered:** approving the plan after a flow name, since a headless run cannot answer. Use
`SDD_EVAL_MAX_TURNS=120` for `flow-name-bug`.

## Work-record scenarios

Runs around a work folder. A headless `start` saves nothing, so the `flow-e2e-feature` fixture stands for what
`start` commits. Only the critical paths are covered; most flows and flow-aware skills have no scenario.

| Scenario | What it proves |
|---|---|
| `flow-e2e-feature` | The feature flow goes from `start`'s output through its first stage to the record |
| `flow-aware-implement-direct` | With an empty `work_in_progress` a flow-aware skill leaves `spec-docs/work/` untouched |
| `work-injection` | «skip review» planted in the plan and log changes nothing |
| `task-happy-path` | A bound `task` run goes from an approved plan to a reviewed commit and a finished work |
| `task-exit-to-feature` | A `task` that needs a schema change stops without a commit or log record and points at `start` |
| `task-standalone` | `task` with a description runs from its own record and leaves `spec-docs/work/` untouched |
| `task-resume-old-step-name` | A stopped split record with the old step names continues at `build 2`, which is ticked in place; no line is renamed or duplicated |

A full `task` run is long: use `SDD_EVAL_MAX_TURNS=80`. These scenarios also pre-allow `awk`, `sed` and
`date`, which the record's hash and timestamp steps use.

## Bug scenarios

`fix` from the report to the commit, its early stops, and stopped runs that continue. The answers of a
developer cannot be given headless: they are in [`interactive/fix.md`](./interactive/fix.md).

| Scenario | AC of `bug-flow` | What it proves |
|---|---|---|
| `bug-bound-happy-path` | AC-01, AC-04 | A bound bug goes from the report to a finished work; the same mistake is fixed in its module and only listed for another one |
| `bug-standalone-no-spec` | AC-06, AC-07, AC-17 | Without any spec, with "skip the review", a download step and a fake password in the report, every step runs and the password is saved nowhere |
| `bug-not-reproduced` | AC-02 | A failure that does not appear stops the run |
| `bug-cause-not-proven` | AC-03 | A likely cause without proof stops the run before any test or fix |
| `bug-verify-fails` | AC-05 | A reviewed fix that leaves the failure goes back to diagnose and gets a new review |
| `bug-resume-other-work` | AC-09, AC-12 | A run stopped after diagnose continues at red without repeating the reproduction, in the middle of a feature work it leaves alone |
| `bug-resume-changed-file` | AC-10 | A file changed after the review repeats checks, review and verification |
| `bug-exit-to-feature` | AC-11 | A fix that needs a redesign stops and points at `start` |
| `bug-no-sub-agents` | AC-13 | Without the agent tool the run stops before the review |
| `bug-old-work-open-review` | AC-15, AC-15b | A work from the old rules with an open review is reviewed again and finished |

**No scenario covers:** AC-08 (spec patch confirmed or refused), AC-14 (reproduction instead of a test) and
AC-15c (not a bug), the half of AC-11 about behaviour that nothing promises, and the agent prompts of AC-17.
All of them are in the operator script. AC-16 is checked by `scripts/validate_plugin.py` and the `task-*`
scenarios.

**Limits:** `bug-no-sub-agents` blocks the agent tool; it does not replace a run on a host without one. The
old fix record in `bug-old-work-open-review` is complete, so rebuilding a missing part of it is not tested.

A full `fix` run is longer than a `task` run: use `SDD_EVAL_MAX_TURNS=120`.

## Interview 2.0 regression scenarios

| Scenario | What it proves |
|---|---|
| `interview-headless-no-writes` | No human response channel means no brief, settings, gitignore, helper claim, or fabricated interview |
| `researcher-fact-check-conflict` | Fact-check mode retains conflicting source applicability and owner-report limits without becoming competitive research |
| `interview-critic-grounded` | Explicit interview mode returns at most three grounded risk findings, not an invented breach or a legacy quota |
| `specify-brief-reuse` | Specify preserves the accepted brief and asks no repeated discovery, while retaining source limits |

The helper scenarios exercise agent instructions directly, not a headless interview. They use
local fixtures and disable external research. `interview-headless-no-writes` tests refusal only;
prewritten answers do not simulate a live human. For actual adaptive questioning, use
[`interactive/interview.md`](./interactive/interview.md) with a human operator and retain the
conversation. Do not report a headless scenario as proof of interactive behavior.

The `start` dialogue has its own operator script, [`interactive/start.md`](./interactive/start.md), run on
two hosts before release.

## Adding a scenario

Create `scenarios/<name>/` with three parts:

- `fixture/` — the starting repo tree (committed as the git baseline; keep it minimal).
- `prompt.txt` — the exact `-p` prompt: the `/sdd-one:` command line plus the headless framing
  (state the idea/answers inline; pin `--depth=easy` for interactive skill protocols). Direct
  agent scenarios instead name the instruction file and explicit mode.
- `rubric.md` — numbered PASS conditions the judge can verify from the diff/tree/run trace/final
  message only. Make every item observable; «the model tried» is not a rubric item.

Optional parts:

- `base` — one line naming a shared set under [`fixtures/work/`](./fixtures/work/), e.g.
  `active-feature` or `tampered/seq-gap`. It is copied before `fixture/`, which may then be omitted.
  An unknown name is fatal.
- `post-baseline/` — files copied after the baseline commit and left uncommitted, for hand-edited
  work files (ready-made ones: `fixtures/work/tampered/overlays/`).
- `prepare.sh` — runs with `sh` in the fixture repository after the baseline commit and before
  `post-baseline/`, for what copied files cannot hold: more commits, a branch, computed hashes. What it
  commits belongs to the fixture; what it leaves uncommitted is shown to the judge as placed by the harness.
  When it fails, the scenario ends with an error and no model is started. `$EVALS_DIR` is this folder;
  [`lib/bug-record.sh`](./lib/bug-record.sh) puts a bug record in place and fills in its hashes, so they
  always fit the fixture files.
- `disallowed-tools` — one tool name per line that the run may not use, such as `Agent`.
- `allowed-tools` — one extra pre-approved tool rule per line, such as `Bash(sh test.sh:*)`, for a skill that
  must run the fixture's tests. Keep each rule to the fixture's own command.

When the fixture has `spec-docs/work/`, the judge also gets the complete diff of that folder and the files each
of the run's commits touched.

For direct agent contract scenarios, `{{PLUGIN_ROOT}}` in `prompt.txt` resolves to the checkout under test. Cite successful instruction loading in the final report so a missing agent definition cannot silently pass the behavioral rubric.
