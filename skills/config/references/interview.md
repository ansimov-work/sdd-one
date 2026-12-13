# The config interview — five questions, three calls, 20 of 24 keys

> **Reference-only.** Read by [`../SKILL.md`](../SKILL.md) steps 3 and 5. Every question here is
> phrased per [`../../_shared/ask-style.md`](../../_shared/ask-style.md): English, action-form
> labels, every technical term glossed inline, the trade-off spelled out in the description.
> Hosts without a native `AskUserQuestion` ask the same questions as **numbered plain text, one at
> a time, stop and wait** — same shape, same glosses, nothing skipped.

## Three standing rules

- **On a repeat run the current value is the first option, marked «(Recommended)»** — so re-running
  `/sdd-one:config` shows what the project is set to today and changes nothing by accident.
- **Group by decision, not by key.** A person tunes «how strict are the gates», not `gate_vet`.
  One answer therefore writes several keys, and the `old → new` output names each one.
- **When the current state matches no option exactly** — the normal case after a host clamp, or
  after someone hand-edited one key of a bundle — do **not** force it into the nearest option.
  Prepend a «Keep as is» option that spells out the actual current values of that group,
  mark it «(Recommended)», and say in the question text which key is the odd one out. Silently
  re-bundling a hand-edited value back into a preset is the way this skill loses a user's edit.

## Question → keys map

| # | Call | Question (the decision) | Keys it writes |
|---|---|---|---|
| 0 | opening | Stay on defaults, or tune? | none — the fork |
| 1 | 1 | Which tool is this session running in? | none directly; **clamps** `team_mode` · `workflow_mode` · `max_parallel_agents` on a non-Claude host |
| 2 | 1 | Which model tier should the agents run at? | `judgment_model` · `model_test_author` · `model_implementer` · `model_reviewer` · `effort_test_author` · `effort_implementer` · `effort_reviewer` |
| 3 | 2 | How strict should the tests and gates be? | `tdd` · `stop_on_red` · `max_red_retries` · `gate_lint` · `gate_vet` · `require_integration` |
| 4 | 2 | How should tasks execute and commit? | `team_mode` · `workflow_mode` · `max_parallel_agents` · `isolation` · `auto_commit` · `branch_strategy` |
| 5 | 3 | How deeply should the pipeline interview you? | `interview_depth` |

**20 keys.** The remaining four — `cmd_test_unit`, `cmd_test_integration`, `cmd_lint`, `cmd_vet` —
are **never asked**. Empty means the command-detection cascade reads the repo's own Makefile,
package scripts and language manifests, which is a better answer than a command pinned once and
left to rot. They stay in the derived list of the step-6 output, named as «left empty for
autodetect».

---

## Q0 — the fork (step 3, before anything is asked)

> **CONTEXT.** `.claude/sdd-one.local.md` is already on disk with documented defaults, so the pipeline
> works right now — medium-depth interviews, TDD on, opus-tier judgment agents,
> a commit per task. The question is only whether we walk through the settings together and change
> some of them. **WHY IT MATTERS.** Nothing here is irreversible: every key can be changed later by
> running `/sdd-one:config` again, and each one carries its meaning inline in the file itself, so you
> can also just open it in an editor. The cost of tuning now is about five questions.
> **READ OPTIONS.**

- **«Stay on defaults» (Recommended)** — I change nothing. The `.claude/sdd-one.local.md` file is already in the repository with documented values, and every key in it carries an explanatory comment. The pipeline works right away: medium-depth questions, TDD on, a commit after each task. You can come back and tune it any time with the same `/sdd-one:config`.
- **«Go through the five questions»** — I ask five grouped questions and, after each of your answers, patch the matching keys, showing `old → new`. The groups: host confirmation, model tier, strictness of tests and gates, execution and commit mode, interview depth. Your comments and unknown keys in the file stay untouched. Takes a few minutes.

---

## Call 1 — the ground the rest stands on

### Q1 — host confirmation

> **CONTEXT.** Two pipeline settings work only in Claude Code: `team_mode` (an agent team
> via `TeamCreate`) and `workflow_mode` (a dynamic `Workflow` that parallelises independent tasks).
> Codex CLI, Cursor, OpenCode and GitHub Copilot don't have these mechanisms, so there the engine always runs sequentially with one agent.
> **WHY IT MATTERS.** If they are written as enabled on a host that lacks them, the setting will look
> like it works but behave differently — and the person will only find out at `implement`. That is why we confirm
> the tool explicitly. Here is what I saw: `<list the signals from detection.md and what they point to; on
> contradictory traces — name the contradiction directly>`. **READ OPTIONS.**

- **«Claude Code»** — I keep the execution-mode question (Q4) in full: the agent team, Workflow and parallelism greater than 1 are all available. I clamp nothing.
- **«Codex CLI»** — I clamp `team_mode: false`, `workflow_mode: off`, `max_parallel_agents: 1` and say so on a separate line of the «derived rather than asked» list. This is no loss: sequential TDD with one agent is the documented baseline that both modes degrade to anyway. The other questions stay unchanged.
- **«Cursor»** — The same as for Codex: the same three keys are clamped for the same reason, the other questions unchanged.
- **«OpenCode, GitHub Copilot or another host»** — The same as for Codex: the same three keys are clamped for the same reason, the other questions unchanged. OpenCode and Copilot can run subagents in the background (Copilot also has `/fleet`), but nothing here maps `TeamCreate` / `Workflow` onto that, so the engine stays sequential. (One option for all of them: `AskUserQuestion` takes at most four options, and the clamp is identical.)

### Q2 — model tier

> **CONTEXT.** The pipeline runs two different kinds of agents. Executors (`test-author`, `implementer`)
> write tests and code. Judges (`reviewer`, `critic`, `devils-advocate`, `strategist`, `analyst`)
> evaluate: they look for holes in the spec, review diffs, attack the idea. One key, `judgment_model`,
> sets the model tier for all five judges at once, and `model_<role>` sets it for each executor separately.
> **WHY IT MATTERS.** I ask directly because the session fundamentally cannot see the list of models available to your
> account: a blind pick would produce a setting that fails on the very first dispatch. If the chosen model
> turns out to be unavailable after all, the dispatch is retried once on `inherit` (the current session's model) and does not
> block the stage. **READ OPTIONS.**

- **«Judges on opus, executors on sonnet» (Recommended)** — The default: `judgment_model: opus`, `model_test_author` and `model_implementer` on `sonnet`, `model_reviewer` on `opus`. The logic is simple: judgment justifies a stronger model, mechanically writing a test does not. Effort (`effort_*`) stays `medium` for the executors and `high` for the reviewer, and on large features (L/XL) the engine raises the executors to `high` on its own. The `opus` default here is a floor, not a pin: if the session runs on a stronger tier, the judges go to `inherit` instead of a silent downgrade.
- **«Everything on sonnet»** — `judgment_model: sonnet` plus all three `model_*` on `sonnet`. This is the supported path for accounts without Opus access: the pipeline runs end to end, reviews get slightly shallower. Cheaper and faster. If you don't have Opus, pick this rather than the default, because then you see the real tier right away instead of through a degradation.
- **«Inherit the session model»** — `judgment_model` and all three `model_*` become `inherit`: every agent runs on whatever model the session runs on. The `effort_*` keys are **not changed**: `inherit` is not in their value set (`low | medium | high | xhigh | max` or a number), so they stay as they were — this is named in the «derived rather than asked» list. The simplest option when you don't want to think about tiers at all, and the most predictable on cost. Downside: the judges lose their separate lever, i.e. a review can no longer be stronger than the rest of the work.
- **«Judges on fable»** — `judgment_model: fable` raises all five judges to the Fable tier, the executors stay on `sonnet`. Makes sense when it is specifically the quality of reviews and spec critique that hurts. Requires the account to have access to that tier, otherwise the dispatch falls back once to `inherit`.

---

## Call 2 — how the work is actually done

### Q3 — strictness and gates

> **CONTEXT.** After each task the engine runs the gates: unit tests, integration tests (if the
> Docker daemon responds), lint (style checking) and vet (static analysis that catches suspicious
> constructs without running the code). Plus the TDD cycle itself: first a red test, then minimal code
> to turn it green. **WHY IT MATTERS.** Stricter gates catch more, but every extra tier
> adds time per task and can block work in a repository where lint isn't set up yet. Gates
> for which no command was found are skipped on their own, without failing. **READ OPTIONS.**

- **«Full gates, stop on red» (Recommended)** — `tdd: true`, `stop_on_red: true`, `max_red_retries: 3`, `gate_lint: true`, `gate_vet: true`, `require_integration: auto`. The test is written first; if it is still red after three attempts, the run stops and you see the problem right away. Integration tests run when Docker responds and are silently skipped when it doesn't. This is the default, and in most repositories there is no point in changing it.
- **«Don't stop on red»** — The same, but `stop_on_red: false`. A task that stayed red is dropped, its dependents are automatically blocked, and the remaining DAG branches keep going. Useful on a long overnight run, where finishing 8 tasks out of 10 beats stopping at the second. Downside: at the end you have to read the report carefully, because part of the work is not done.
- **«Light gates»** — `gate_lint: false`, `gate_vet: false`, `require_integration: never`, the rest as in the default. Only unit tests remain. Makes sense in a repository where lint and static analysis aren't set up yet and every run would otherwise spew noise. The price is obvious: style and static errors will be caught by review instead of the gates.
- **«No TDD»** — `tdd: false`: the engine writes the code straight away, without a red test up front. Faster, but you lose the safety net — it is the red test that proves the test really checks what it should rather than passing by accident. I will warn about this every time in the banner. Pick it only if tests in this repository are written differently.

### Q4 — execution and commits

> **CONTEXT.** `implement` takes `tasks.json`, builds a dependency graph and executes the tasks. It can run
> sequentially with one agent, as an agent team (`team_mode`), or as a dynamic Workflow that parallelises
> independent branches. Parallel agents each work in their own git worktree — a separate working copy of the
> repository, so two agents don't edit the same files. **WHY IT MATTERS.** Parallelism saves time
> on a wide graph and gives nothing on a narrow one, but always makes the log harder to read. Commit
> granularity decides how finely you will be able to roll the work back later.
> `<on a non-Claude host: the first two options are unavailable — I say so directly and make «Strictly
> sequential, one thread» the first option marked «(Recommended)», because that is the actual state
> after the clamp>` **READ OPTIONS.**

- **«Let the engine decide, commit per task» (Recommended)** — `team_mode: false`, `workflow_mode: auto`, `max_parallel_agents: 3`, `isolation: worktree`, `auto_commit: per_task`, `branch_strategy: feature`. This is the default, and the name is literal: the mode is chosen by the shape of the graph. A narrow chain of tasks runs sequentially, but **a wide independent graph runs as a Workflow and really does start up to three agents at once**, each in its own worktree under `.worktrees/`. If you want a guaranteed single thread, that is «Strictly sequential, one thread», not this one. Each task is closed by a separate commit with the `SDD-Task` and `SDD-AC` trailers, and the work goes on a separate feature branch.
- **«Agent team»** — `team_mode: true`: `test-author` → `implementer` → `reviewer` over the graph, coordinated through a shared task list, one worktree per agent. The fastest mode on a large feature with many independent tasks. Downside: the log becomes harder to read, and on a narrow graph there is no gain at all. Works only in Claude Code.
- **«Strictly sequential, one thread»** — `team_mode: false`, `workflow_mode: off`, `max_parallel_agents: 1`, `isolation: inplace`: one working copy, no worktrees, tasks one after another, no exceptions. The easiest to read and debug, slower on a wide graph. It is also what a non-Claude host is clamped to, so on Codex, Cursor and OpenCode this option describes the actual behaviour, not a choice. Pick it when you want to see exactly one stream of work.
- **«Leave commits to me»** — `auto_commit: off` plus the defaults for the rest: the engine writes code and runs the gates but commits nothing. The document stages (`specify`, `design`, `tasks` and the rest) also stop committing their documents and only print ready-made commands in the handoff. You decide what to commit and how. Downside: you lose the `SDD-Task` / `SDD-AC` trailers that later drive the «acceptance criterion → commit» traceability.

---

## Call 3 — the key people change most often

### Q5 — interview depth

> **CONTEXT.** The depth dial decides how many questions `specify`, `clarify` and `design` ask, and
> how much they decide on their own. On `easy` the skill takes sensible defaults and records them in an
> assumptions list that you veto in one move; on `hard` it walks every decision and shows the
> trade-off each time. **WHY IT MATTERS.** This is the most noticeable setting in day-to-day work, and it removes nothing
> from coverage: every acceptance criterion stays mandatory at every level, only
> the number of questions changes. The value here is the default, which you can always override on the spot with the
> `--depth=` argument. **READ OPTIONS.**

- **«Medium» (Recommended)** — `interview_depth: medium`. The skill walks every real decision but doesn't spell out the obvious: typically 3-5 questions per stage. It asks about the ideological forks, takes the conventional defaults itself and names them. This is the balance most people work with.
- **«Easy»** — `interview_depth: easy`. I ask only what cannot be derived from context; I decide the rest myself and put it into an assumptions list that you review as one block at the end. The fastest pass. The risk is obvious: an assumption you didn't notice in the list travels further into the spec.
- **«Deep»** — `interview_depth: hard`. I walk every decision, bring the trade-off to the surface each time, and on `specify` run the full set of ideation agents (market researcher, strategist, analyst, devil's advocate). The most complete result and the longest dialogue. Makes sense on a feature where the cost of a mistake is high.
