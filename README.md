<h1 align="left">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/brand/sdd-one-logo-dark.svg">
    <img src="./assets/brand/sdd-one-logo-light.svg" width="400" alt="sdd-one — Spec-Driven Development, Agentic Framework">
  </picture>
</h1>

<p align="left">
  <a href="./package.json"><img src="https://img.shields.io/github/package-json/v/ansimov-work/sdd-one?label=version&color=blue" alt="version"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/github/license/ansimov-work/sdd-one" alt="license: Apache-2.0"></a>
  <a href="https://github.com/ansimov-work/sdd-one/actions/workflows/validate.yml"><img src="https://img.shields.io/github/actions/workflow/status/ansimov-work/sdd-one/validate.yml?branch=main&label=validate" alt="validate"></a>
  <a href="#all-skills-at-a-glance"><img src="./assets/badges/skills.svg" alt="25 skills"></a>
  <a href="./agents"><img src="./assets/badges/agents.svg" alt="10 agents"></a>
</p>

<p align="left">
  <a href="#claude-code"><img src="./assets/badges/claude-code.svg" alt="Claude Code"></a>
  <a href="#codex-cli"><img src="./assets/badges/codex-cli.svg" alt="Codex CLI"></a>
  <a href="#codex-cli"><img src="./assets/badges/cursor.svg" alt="Cursor"></a>
  <a href="#opencode"><img src="./assets/badges/opencode.svg" alt="OpenCode"></a>
  <a href="#github-copilot"><img src="./assets/badges/github-copilot.svg" alt="GitHub Copilot"></a>
</p>

A self-contained, harness-agnostic agentic framework that carries a feature from a one-line idea to
**reviewed, verified, shipped** code through **25 atomic, stack-agnostic skills** and a
**TDD implementation engine** — with a living decomposition roadmap above the per-feature flow and a
**design pipeline** (design-system · ux-flows · screens) for UI features. A small, well-understood
change takes a shorter path: one [`task`](#small-changes-task) session, still test-first and
independently reviewed.

Every skill is Socratic (it walks decisions with you, it doesn't dump a wall of output),
gated (a stage hard-refuses when its prerequisite artifact is missing), and stack-agnostic
(no language, tracker, or test tool is hard-coded — the skills detect what your repo uses).
The Q&A skills are **depth-tunable** (easy / medium / hard) and run on **any plan or model
tier** of the supported harnesses — no skill requires a specific one; judgment agents default to `opus` and degrade
gracefully when it's unavailable (see [Levers](#levers)).

## The flows

Which stages you run depends on the kind of work. `start` proposes the work type and you confirm it. If you
already know the type, [start by its name](#start-by-name): `/sdd-one:bug`, `/sdd-one:feature`.

<p align="center">
  <img src="./assets/start-flow.svg" width="100%" alt="sdd-one start: the steps describe, propose, choose, plan, approve and save, where nothing is saved before you approve. Then you run the first command of the work type: new-project (no code yet) survey; epic (several parts that ship one by one) roadmap; feature (new or changed behaviour that users notice) specify; task (a small, clear change with no new behaviour to specify) task; bug (something that exists behaves wrongly) fix; refactor (a new structure, the same behaviour) refactor; spike (a question to answer before anything is built) interview for now. If you already know the type, new-project, epic and feature skip propose and choose, and task, bug and refactor run at once without a plan.">
</p>

Each work type then follows its own flow:

<p align="center">
  <img src="./assets/flows.svg" width="100%" alt="sdd-one flows by work type: new-project runs survey then scaffold; epic runs roadmap; feature runs specify, clarify, ux-flows, design, sequences, data-model, api, screens, tasks, plan-tests, implement (TDD for each task, on by default), review, ship; task runs task, one test-driven (TDD) session with the steps record (sets the goal and the criteria), red (adds a test that fails first), code, review, verify, ship; bug runs fix, one test-driven (TDD) session with the steps reproduce, diagnose, red, fix, review, verify, ship; refactor runs refactor, one session with the steps record (checks the existing tests and finds gaps), pin (improves weak tests and adds missing ones), restructure, review, verify, ship; spike runs interview for now.">
</p>

**Features, bugs and tasks are built test first (TDD).** A test has to fail before the code is written, and
pass after it.

**A refactor starts with the tests.** Before any code is restructured, `refactor` checks the existing tests,
improves the weak ones and adds the missing ones, functional and end-to-end tests first. Each test has to fail
on deliberately broken code, so you know that it would notice a change in behaviour.

### All skills at a glance

There are three kinds of skill. Most of your time is the **backbone** — a straight line you
walk in order. A few are **utilities** you call whenever you need them. Two **close the loop**
after the code is written.

<p align="center">
  <img src="./assets/skill-flow.svg" width="100%" alt="sdd-one skill flow: A foundation (interview, survey, roadmap, scaffold) feeds B backbone (specify → clarify → ux-flows → design → sequences → data-model → api → screens → tasks → plan-tests → implement), then C review → ship; D utilities (config, classify-size, glossary, decide-adr, fix, task) can be called anytime.">
</p>

## Install

### Claude Code

**Claude Code** — native plugin. Run inside a Claude Code session (these are slash commands, not shell commands):

```text
/plugin marketplace add ansimov-work/sdd-one
/plugin install sdd-one@sdd-one
/reload-plugins
```

Check: type `/sdd-one:` — the skill list appears. To update, see [Updating](#updating).

### Codex CLI

**Codex CLI** — `cd` into your project first (installs into `.agents/skills/` + `.codex/agents/`
of the current directory; `--global` for `~`, `--prefix DIR` for an arbitrary directory):

```sh
cd your-project
curl -fsSL https://raw.githubusercontent.com/ansimov-work/sdd-one/main/install.sh | bash -s -- codex
```

Restart codex and type `$sdd-one-specify`. Alternative: `codex plugin marketplace add ansimov-work/sdd-one`,
then **inside codex** `/plugins` → the `sdd-one` tab → **Install plugin** — registers the
**unprefixed** names (`$specify`) instead of the script's `$sdd-one-specify`. **Pick one path, not
both** — running both shows every skill twice. Undo: `install.sh codex --uninstall` (script) or
`/plugins` → uninstall (marketplace). Windows: run the installer from Git Bash or WSL — the
dot-directories it writes are hidden by default in Explorer.

### Cursor

**Cursor** (2.4+) — the same script (`.cursor/skills/` + `.cursor/agents/`); restart Cursor (or
**Developer: Reload Window**), then type `/` and pick `sdd-one-specify`:

```sh
cd your-project
curl -fsSL https://raw.githubusercontent.com/ansimov-work/sdd-one/main/install.sh | bash -s -- cursor
```

### OpenCode

**OpenCode** (2.5+) — a native plugin, installed once for every project:

```sh
opencode plugin add github:ansimov-work/sdd-one
```

Then type `/sdd-one-specify <slug>`, and `/new` between stages. Update: `opencode plugin update`;
undo: `opencode plugin remove github:ansimov-work/sdd-one`. OpenCode has no `plugin.json`: a plugin
is a package, so this repo's root `package.json` is the manifest and
[`.opencode-plugin/index.js`](./.opencode-plugin/index.js) registers the 25 skills and the
4 [flow names](#start-by-name) (`sdd-one-<skill>`), one `/sdd-one-<skill>` command per skill (OpenCode skills are not slash
commands), and the 10 subagents. The subagents have no pinned model (they use the session's) and
get permissions from their tool lists. No npm dependencies.

*Alternative, per project, no plugin:* the same script as above copies the files into
`.opencode/skills/` + `.opencode/agents/` + `.opencode/commands/` (`--global`:
`~/.config/opencode/`). OpenCode uses a skill's folder name as its ID, so this route renames each
skill folder to `sdd-one-<skill>` and rewrites the links into it. **Pick one route**: both register
the same IDs, and you'd be keeping two copies up to date. OpenCode also reads `.agents/skills/`,
where the Codex install goes, so with both installed in one repo every skill appears twice (the
script warns). Undo: `install.sh opencode --uninstall`.

```sh
cd your-project
curl -fsSL https://raw.githubusercontent.com/ansimov-work/sdd-one/main/install.sh | bash -s -- opencode
```

### GitHub Copilot

**GitHub Copilot** has two routes. Pick **one** per machine or repo.

#### Copilot CLI

*Route A — Copilot CLI:* a native plugin, the same repo and the same `/sdd-one:` names as Claude Code:

```sh
copilot plugin marketplace add ansimov-work/sdd-one
copilot plugin install sdd-one@sdd-one
```

Start `copilot`, then type `/sdd-one:specify <slug>`, and `/new` between stages. Update:
`copilot plugin update sdd-one`; undo: `copilot plugin uninstall sdd-one`. There is no installer
script and no Copilot-specific manifest: Copilot reads `.claude-plugin/plugin.json` and
`marketplace.json` directly (see [`.copilot-plugin/`](./.copilot-plugin/README.md)). The 10 subagents
appear as `sdd-one:<name>` in `/agent` (the 25 skills and 4 [flow names](#start-by-name) in `/skills`); their `model:` is advisory (an unavailable one falls back to
the session's model). Copilot also reads `.agents/skills/`, where the Codex install goes, so use one
route per repo. Verified on the CLI: install from GitHub, `/skills`, `/agent`. GitHub documents the
same plugin format for the GitHub Copilot app and VS Code, but those are not verified here.

#### Copilot in an IDE

*Route B — Copilot in an IDE, no `copilot` CLI* (for example only the Copilot plugin for IntelliJ
IDEA is allowed): plain files, no plugin machinery. **Install it once, globally, and every project
sees it.** The installer copies the skills to `~/.copilot/skills/` (one `sdd-one-<name>` folder each, plus
`sdd-one-shared`) and the agents to `~/.copilot/agents/` (`sdd-one-<name>.agent.md`). Every skill's `name` equals
its folder name, which is what the Copilot IDEs expect:

```sh
# macOS / Linux — needs curl + tar only (no python3, no Copilot CLI); run it from any directory
curl -fsSL https://raw.githubusercontent.com/ansimov-work/sdd-one/main/install.sh | bash -s -- copilot --global
```

```bat
:: Windows — cmd.exe only (no PowerShell, no bash); needs the curl.exe and tar.exe that Windows 10 1803+ ships
curl.exe -fsSL -o "%TEMP%\sdd-one-install.cmd" https://raw.githubusercontent.com/ansimov-work/sdd-one/main/install.cmd
"%TEMP%\sdd-one-install.cmd" --global
```

Restart the IDE (or open a new Copilot chat), then type `/sdd-one-specify <slug>` in any project.
Undo: `--global --uninstall` (`install.sh copilot --global --uninstall`, `install.cmd --global --uninstall`).
On Windows the bundle comes from the GitHub **release** (`sdd-one-copilot.zip`, built by
`scripts/build_copilot_bundle.sh`), because `cmd` cannot rewrite the skill names itself; with no
release yet, build the zip on another machine and run `install.cmd --global --src <unzipped-dir>`.
`install.cmd` also takes `--ref vX.Y.Z`.

**Which IDEs:** the same files are what the docs of IntelliJ IDEA, **VS Code** and **Visual Studio** (the
full Windows IDE) read — personal skills from `~/.copilot/skills/`, project skills from `.github/skills/`,
agents from `agents/*.agent.md` — and the last two require a skill's `name` to equal its folder name,
which is why the folders are renamed. Status: **IntelliJ IDEA** — the skills show up (checked).
**VS Code** and **Visual Studio** — expected to work per their docs, **not tried yet**; an IDE that
shows none of the skills, or no agents, is worth a bug report with the IDE and Copilot version.
In VS Code you can alternatively install the repo as a plugin (**Chat: Install Plugin from Source**,
enter `ansimov-work/sdd-one`; VS Code reads the Claude plugin format from `.claude-plugin/`): the skills
then keep their plain names, no installer, also not tried yet. Visual Studio has no plugins, only the file install.

*Only for one project:* leave out `--global` and run the same command from the project's folder; it
then installs into that project's `.github/skills/sdd-one-*` and `.github/agents` (commit them to share with
your team). Don't combine route B with route A or with the Codex install on the same machine:
Copilot also reads `.agents/skills`, and every skill would show twice.

How every Claude-specific mechanism — `AskUserQuestion`, subagents, `/clear`, the implement
engine modes — maps to Codex / Cursor / OpenCode / Copilot is one table:
[`skills/_shared/tool-adapters.md`](./skills/_shared/tool-adapters.md).

## Updating

Update the same way you installed, then restart the tool or open a new session.

**Claude Code** (shell commands):

```sh
claude plugin marketplace update sdd-one
claude plugin update sdd-one@sdd-one
```

**Plugin installs on other hosts:**

| Installed with | Update with |
|---|---|
| Codex CLI marketplace | `codex plugin marketplace upgrade sdd-one` |
| OpenCode plugin | `opencode plugin update` |
| Copilot CLI | `copilot plugin update sdd-one` |

**Installer script** (Codex, Cursor, OpenCode, Copilot in an IDE): run the same command you installed
with, from the same directory and with the same flags (`--global`, `--prefix`). It replaces
only the files it installed itself, so your local edits to those files are lost, but files you added stay.
If the download fails, the version you have keeps working. For example:

```sh
curl -fsSL https://raw.githubusercontent.com/ansimov-work/sdd-one/main/install.sh | bash -s -- copilot --global
```

On Windows, download `install.cmd` again and re-run it
([Copilot in an IDE](#copilot-in-an-ide) has the commands).

The script installs `main` unless you pin a release with `--ref vX.Y.Z`.

The installed files are named in `sdd-one-install.txt`, next to the `agents` folder. Keep that file, and
commit it if you commit the installed skills: updating and uninstalling rely on it. If the installer finds
a file it would have to overwrite but did not install, it names the file, stops and changes nothing.
An install from before this list existed is cleaned once by name: everything called `sdd-one-*` in its
folders is replaced, so rename your own files that start with `sdd-one-` before that first update.

### Coming from 4.x

Versioning restarted at 0.1.0: sdd-one has diverged from the project it was derived from, and its usage
model is still changing. 0.1.0 is newer than every 4.x version. If your tool doesn't offer the update,
uninstall and reinstall. 1.0.0 will follow once all seven [work types](#start-here) have their own
released flow; refactor and spike are still to come.

From 4.2.0 on, including 0.1.0, every stage reads and writes its pipeline documents under `spec-docs/`. Earlier releases
used `agent-docs/` (4.0–4.1) and `docs/` (before 4.0). No stage looks for the old folder or moves
anything, so a project started on an earlier version looks empty until you rename the folder by hand:

```sh
git mv agent-docs spec-docs   # from 4.0–4.1
```

Before 4.0, move only the pipeline documents out of `docs/` (`roadmap.md`, `idea-brief.md`,
`architecture-map.md`, `design-system.md`, `adr/`, `features/`) into `spec-docs/`; documents you wrote
yourself stay where they are.

## Start here

Don't know which stage to run first? Describe the work and let `start` work it out:

```text
/sdd-one:start add CSV export to the reports page
```

| Host | Form |
|---|---|
| Claude Code | `/sdd-one:start [description]` |
| Codex CLI | `$sdd-one-start [description]` |
| Cursor | type `/`, pick `sdd-one-start`, then the description |
| OpenCode | `/sdd-one-start [description]` |
| GitHub Copilot (CLI · app) | `/sdd-one:start [description]` (file install without the CLI: `/sdd-one-start [description]`) |

`start` proposes a work type, you confirm or change it, and it shows a short plan. Once you approve,
it saves the plan and prints the first command to run. It never runs a stage for you.

| # | Work type | What it is for | Availability |
|---|---|---|---|
| 1 | new-project | an empty repository that needs its stack, foundation and skeleton | available |
| 2 | epic | a large goal to break down into ordered steps before building any of them | available |
| 3 | feature | new or changed behaviour that needs its own spec and acceptance criteria | available |
| 4 | task | a small, well-understood change that adds no new behaviour to specify | available |
| 5 | bug | something that already exists behaves wrongly and has to be fixed | available |
| 6 | refactor | restructuring code while its behaviour stays the same | not yet available — offers the feature flow |
| 7 | spike | a time-boxed investigation that answers a question before anything is built | not yet available — offers interview |

### Start by name

If you already know the type, type its name instead of `start`:

| Command | What happens |
|---|---|
| `/sdd-one:new-project [description]` | `start` with the type already chosen: you approve a short plan, then run the first command it prints |
| `/sdd-one:epic [description]` | the same, for an epic |
| `/sdd-one:feature [description]` | the same, for a feature |
| `/sdd-one:task [description or short-name]` | runs [`task`](#small-changes-task) at once, without a plan |
| `/sdd-one:bug [report or short-name]` | runs [`fix`](#bugs-fix) at once, without a plan |

On other hosts the names change like every other command, for example `$sdd-one-bug` in Codex CLI. `refactor`
and `spike` get a name when they have their own flow; until then use `start`.

### Where the work is saved

Each work has its own folder. Stages that belong to it read it and record what they did:

```text
spec-docs/work/
  work_in_progress          # number of the active work, or empty
  001__csv-export/
    work-plan.md            # the approved plan, never rewritten
    work-log.md             # one record per finished or skipped stage, append-only
    work-status.md          # where the work stands now
    task.md                 # only for type task: the task record
    bug.md                  # only for type bug: the bug record
```

A task or a fix run on its own, without `start`, keeps its record in `spec-docs/tasks/` or
`spec-docs/bugs/` instead (see [Small changes](#small-changes-task) and [Bugs](#bugs-fix)).

A skill run that doesn't match the active work behaves as it always has and records nothing. The
flows and their stages are listed in [`skills/_shared/flows.md`](./skills/_shared/flows.md).

**Resume a paused work.** Starting a new work pauses the active one. There is no `resume` command
yet: write the paused work's number (for example `001`) into `spec-docs/work/work_in_progress`.
The next stage that records marks it active again.

## Small changes: `task`

Use `task` for a small, well-understood change that adds no new behaviour to specify. A reported bug
belongs to [`fix`](#bugs-fix). There are two ways to run it:

- **Through `start`:** choose the type task, then run `/sdd-one:task <short-name>`. The record is
  `task.md` in the work folder.
- **On its own:** `/sdd-one:task <description>`. The record is `spec-docs/tasks/<short-name>.md`, and
  other work is left as it is.

Either way the run prints the record and goes on without asking you to approve it. You can stop it at
any time.

| Host | Form |
|---|---|
| Claude Code | `/sdd-one:task [description or short-name]` |
| Codex CLI | `$sdd-one-task [description or short-name]` |
| Cursor | type `/`, pick `sdd-one-task`, then the description or short name, if any |
| OpenCode | `/sdd-one-task [description or short-name]` |
| GitHub Copilot (CLI · app) | `/sdd-one:task [description or short-name]` (file install without the CLI: `/sdd-one-task [description or short-name]`) |

One session goes **record → red → code → review → verify → ship**: a one-page task record, a failing
test first (or a named check when only text, configuration values or metadata change), the code, an
independent review that is never skipped, a real check of every criterion, and only then the commit.
It proposes the PR command and never pushes or merges.

**Continue a stopped run** with `/sdd-one:task <short-name>`. Without an argument, `task` continues the
active task work or, when there is none, the only open record in `spec-docs/tasks/`; if there are
several, it asks which. On a host without sub-agents it stops before review and prints the command for
a fresh session.

What a run records, shortened:

```text
/sdd-one:task show the order total with two decimals in the CSV export

record   spec-docs/tasks/csv-total-decimals.md: goal, criteria, files, how to verify
red      got "12.5", want "12.50"
code     checks clean
review   PASS, round 1
verify   exported a real order, read 12.50
ship     code commit, record commit, PR command
```

When the change turns out to need new user-facing behaviour, a schema change or a public contract
change, the run stops without committing: run `/sdd-one:start <description>` and choose feature.

## Bugs: `fix`

Use `fix` when something that already exists behaves wrongly. One command takes the bug from the report
to a reviewed commit, with or without a feature spec. There are two ways to run it:

- **Through `start`:** choose the type bug, then run `/sdd-one:fix <short-name>`. The record is
  `bug.md` in the work folder.
- **On its own:** `/sdd-one:fix <report>` or `/sdd-one:bug <report>`, which do the same. The report is a
  sentence, an error message or a failing request. The record is `spec-docs/bugs/<short-name>.md`, and other work is left as it is.

The run asks at most two questions about the report, prints the record and goes on without asking you to
approve it. You can stop it at any time.

| Host | Form |
|---|---|
| Claude Code | `/sdd-one:fix [report or short-name]` |
| Codex CLI | `$sdd-one-fix [report or short-name]` |
| Cursor | type `/`, pick `sdd-one-fix`, then the report or short name, if any |
| OpenCode | `/sdd-one-fix [report or short-name]` |
| GitHub Copilot (CLI · app) | `/sdd-one:fix [report or short-name]` (file install without the CLI: `/sdd-one-fix [report or short-name]`) |

One session goes **reproduce → diagnose → red → fix → review → verify → ship**:

- **reproduce:** the failure is seen for real, not only read about;
- **diagnose:** the cause is proven, and the same mistake is looked for elsewhere: in the same module it
  is fixed too, in other places it is named as a follow-up. The bug is traced to the acceptance
  criterion it breaks. When the criterion is unclear or missing, you are shown the new wording and
  decide whether the spec changes;
- **red:** a failing test for each fixed place, or a named check when no test can show the bug;
- **fix:** the smallest change that removes the cause, with all checks clean;
- **review:** an independent review that is never skipped;
- **verify:** the original steps are repeated on the fixed code;
- **ship:** only now the commits. It proposes the PR command and never pushes or merges.

**Continue a stopped run** with `/sdd-one:fix <short-name>`. Without an argument, `fix` continues the
active bug work or, when there is none, the only open record in `spec-docs/bugs/`; if there are
several, it asks which. On a host without sub-agents it stops before review and prints the command for
a fresh session.

What a run records, shortened:

```text
/sdd-one:fix discounts are applied twice when the user clicks pay twice fast

reproduce  two quick requests: 2 discounts, expected 1
diagnose   no check for an existing discount; breaks AC-04 of checkout-discounts
red        got 2, want 1
fix        checks clean
review     PASS, round 1
verify     the same two requests: 1 discount
ship       code commit, record commit, PR command
```

When nothing promises the behaviour you want, or the fix needs a redesign, the run stops without
committing: run `/sdd-one:start <description>` and choose feature.

**From an earlier version.** A bug work that was started before and is not finished: run `/sdd-one:fix`
again, and it finishes the work, review included. Old fix records in `_fixes/` stay where they are and are
still searched for bugs that come back.

## First run

This is the feature flow. For a small change use [`task`](#small-changes-task), for a bug use [`fix`](#bugs-fix);
if you're not sure, [`start`](#start-here) picks the flow.

The flow is a straight line: **each stage writes a file the next one reads**, and refuses to run
if its input is missing — so you can't skip ahead by accident. The argument every stage takes is
a kebab-case **feature slug** you make up once (here `checkout-discounts`); it becomes
`spec-docs/features/checkout-discounts/`, so use the same slug at every stage.

```text
/sdd-one:interview                          # optional: pressure-test a raw idea → spec-docs/idea-brief.md
/sdd-one:survey                             # once per repo: map the current architecture
/sdd-one:roadmap                            # optional: decompose into steps + waves
/sdd-one:specify       checkout-discounts   # interview → spec (reads the architecture map)
/sdd-one:clarify       checkout-discounts
/sdd-one:ux-flows      checkout-discounts   # UI features only — user flows + screen inventory
/sdd-one:design        checkout-discounts
/sdd-one:sequences     checkout-discounts
/sdd-one:data-model    checkout-discounts
/sdd-one:api           checkout-discounts
/sdd-one:screens       checkout-discounts   # UI features only — the per-state screen manifest
/sdd-one:tasks         checkout-discounts
/sdd-one:plan-tests    checkout-discounts
/sdd-one:implement     checkout-discounts
/sdd-one:review        checkout-discounts   # independent review of the whole change
/sdd-one:ship          checkout-discounts   # verify it runs, changelog, PR
```

**Every stage ends with a copy-ready handoff block** ([`skills/_shared/handoff.md`](./skills/_shared/handoff.md)) —
*What I did* + *Review before continuing* + *Run next*: **`/clear`**, then the next `/sdd-one:…`
command, ready to copy. `/clear` matters because each stage **re-reads its inputs from disk**, so
clearing keeps context small instead of letting one stage's chatter drift into the next
(loop-backs like `review` → `implement` are the exception; utilities make it optional):

```md
## ✅ specify — checkout-discounts
**What I did** — wrote spec-docs/features/checkout-discounts/spec.md, size M; commit `spec: checkout-discounts`
**Review** — spec.md: goals, user stories, the §5 acceptance criteria
**Run next** — /clear, then: /sdd-one:clarify checkout-discounts
```

Three notes: **`classify-size` is optional up front** — `specify` writes `.size` itself when it's
absent; run it only to size *before* specifying, or to re-classify. **Skip the depth question**
with `/sdd-one:specify checkout-discounts --depth=easy` (also `clarify`/`design`; see [Levers](#levers)).
And **`ux-flows`/`screens` auto-skip** for backend-only work, no confirmation needed.

### Step 0 — survey (once per repo, before the backbone)

| # | Skill | What it does | Reads → Produces |
|---|---|---|---|
| 0 | **survey** | Existing repo → scans once, persists the current architecture. Empty repo → level-adaptive foundation session → fixes the foundation + emits a scaffold `tasks.json` for `scaffold`. | the repo (+ `spec-docs/idea-brief.md` if present) → `spec-docs/architecture-map.md` (+ scaffold `tasks.json` on greenfield) |
| 0b | **scaffold** | *Greenfield only:* materializes the skeleton the foundation planned — sequentially inline, anchored on the **skeleton smoke test** (builds + boots + empty test suite + migration tool) | `architecture-map.md` + `_scaffold/tasks.json` → the committed skeleton |
| 0c | **design-system** | *Once per repo, before the first UI feature:* fixes the committed design canon — the drawing tool (Figma / Pencil / code), platform posture, tokens, component inventory | the repo (+ design MCPs) → `spec-docs/design-system.md` |

### Backbone — the straight line (run in order)

| # | Skill | What it does | Reads → Produces |
|---|---|---|---|
| 1 | **specify** | Interviews you to capture the idea, writes the product spec + acceptance criteria (reads the architecture map for constraints) | *your idea*, `architecture-map.md` → `spec.md` |
| 2 | **clarify** | Sweeps the spec for ambiguities (a devil's-advocate pass), closes or defers each | `spec.md` → tightened `spec.md` |
| 3 | **ux-flows** | *UI features only (auto-skipped otherwise):* derives one user flow per UI-touching user story (happy + AC-driven error branches) + the `SCR-NN` screen inventory — always markdown+mermaid, whatever the design tool | `spec.md`, `design-system.md` → `ux-flows.md` |
| 4 | **design** | **Matches the feature to your existing architecture** + **declares the target surfaces** (reading `ux-flows.md` as evidence), writes the Arc42 SAD + C4 + ADRs | `spec.md` (+ `ux-flows.md`, `CONTEXT.md` if present) → `sad.md`, `adr/*` |
| 5 | **sequences** | Draws the runtime flows as Mermaid sequence diagrams (UI-driven flows agree with `ux-flows.md`) | `sad.md` → `sad.md §6` |
| 6 | **data-model** | Designs the schema and writes the actual forward+rollback migrations — **staged** under the feature folder, not the live tree (`implement` promotes them) | `spec.md`, `sad.md`, sequences → `data-model.md`, staged `migrations/*.up/down.sql` |
| 7 | **api** | Derives the OpenAPI contract from the data model (or the existing schema on the fast lane) + sequences + spec | `data-model.md`, sequences, `spec.md` → `contracts/openapi.yaml` |
| 8 | **screens** | *UI features only (auto-skipped otherwise):* the canonical screen manifest — every screen in every state (default / loading / empty / error / …), reuse-first components; drawn per the canon's tool | `ux-flows.md`, `sad.md`, contracts, `design-system.md` → `screens.md` |
| 9 | **tasks** | Breaks the work into atomic ≤1-day tasks + a `tasks.json` dependency DAG (each `ui` task cites `screens.md` SCR ids + states) | all of the above → `tasks/*`, **`tasks.json`** |
| 10 | **plan-tests** | Maps every acceptance criterion to ≥1 test (inline in the spec for XS/S; e2e-through-UI paths from `ux-flows.md`, component states from `screens.md`) | `spec.md`, `data-model.md` → `test-plan.md` (M+) or an inline `## Test plan` in `spec.md` (XS/S) |
| 11 | **implement** | The TDD engine: writes a failing test, makes it pass, gates, commits — per task; **promotes** each staged migration into the live `migrations/` as it builds; a `ui` task builds to the `screens.md` states, reusing the inventory | `tasks.json` + all artifacts → code + tests + promoted migrations, committed |

### Close the loop (after the code is written)

| # | Skill | What it does | Reads → Produces |
|---|---|---|---|
| 12 | **review** | An **independent, clean-context** code review of the *whole* change against spec/AC + quality (incl. built-screen ↔ `screens.md` match) | the diff + `spec.md` → review record, `PASS` / `CHANGES REQUESTED` |
| 13 | **ship** | **Verifies the feature actually runs** (not just green tests), writes the changelog, opens the PR | the reviewed change → changelog + PR (never auto-merges) |

`review` can bounce back to `implement` if it finds an unmet acceptance criterion. `ship` is the
end: a reviewed, verified change with a changelog and an open PR — merging to main stays your call.
Tests-pass happens continuously inside `implement` (a per-task gate); `review` is the cross-cutting
whole-change check a human reviewer would do; `ship` runs the feature for real.

### Utilities — call whenever you need them (not part of the line)

- **interview** *(before roadmap / specify)* — gets the idea out of your head and onto disk: an
  adaptive engineering interview with bounded fact-checking and risk-based critique. Writes the
  8-section `spec-docs/idea-brief.md` with decisions, evidence and readiness. Outside a repo or in Plan
  Mode it stays talk-only; headless it stops before writes/helpers. `specify` reuses its answers.
- **config** — the per-project settings file `.claude/sdd-one.local.md`: creates it with documented
  defaults, then walks five grouped questions and patches only the keys you confirm (your comments,
  key order and unknown keys survive untouched). The **only** skill that changes a setting — the six
  creating skills create and read, they never offer to tune.
- **classify-size** — size the feature XS/S/M/L/XL (writes `.size`); later skills read it. Run it
  at the start, or any time scope changes.
- **glossary** — capture a domain term in `CONTEXT.md`. Run it whenever a new term shows up;
  `design` and the spec read it.
- **decide-adr** — write a standalone ADR after the fact, when `tasks` (or a review) flags a
  decision that needs recording but wasn't captured during `design`.
- **fix** — one reported bug in one session: reproduce it, prove the cause, pin it with a failing test,
  the smallest fix, an independent review, the original steps repeated, then the commit. Patches the spec
  when you confirm it, continues a stopped run from disk, and works on a repo with no specs at all.
- **task** — one small, well-understood change in one session: a one-page task record, a failing test
  first, the code, an independent review, a real check, then the commit. Continues a stopped run from
  disk, and points you to `start` when the change turns out to need a spec.

## Above a single feature

The backbone builds one feature at a time. Three utilities carry what's above it.

**The idea, out of your head.** `interview` (optional) writes the 8-section `spec-docs/idea-brief.md`
(raw idea, problem, users, why now, out of scope, risks, recommendation, open questions).
`specify` reuses its accepted answers/evidence and asks only specification gaps; without a brief,
it retains standalone discovery. `roadmap` refuses to decompose without a source. The interview
can also end `needs-evidence`, `reframe`, or `stop` rather than force an unready idea downstream.
Its saved/explicit depth is a ceiling (easy ≤4, medium ≤10, hard ≤15 questions), with no opening
selector or minimum count. Research follows a decision-changing gap; critique follows risk.

**The codebase, studied once.** `survey` persists `spec-docs/architecture-map.md` — module layout,
datastores, conventions, a C4 of what exists — so no later stage re-opens "what's the current
architecture?" `specify`/`design`/`data-model`/`implement` all read it. An empty repo gets a short
foundation session instead (`mode: greenfield-bootstrap` + a scaffold `tasks.json` that
`/sdd-one:scaffold` materializes — after `roadmap` when there is a brief, since the skeleton is the
roadmap's step 1). Refresh once the repo drifts past its recorded `reflects_commit`.

**The idea, decomposed.** `roadmap` breaks it into `spec-docs/roadmap.md`: source-anchored steps sized
XS–XL or `fog` (unformulated work waits in `Not yet specified` until a recon pass sharpens it), a
dependency graph, and conflict-safe execution waves for parallel worktree lanes. No RICE, no dates
— order is the prioritization, and delivery keeps it current (`specify` marks spec'd, `ship`
marks shipped).

## Levers

Four dials tune how much a skill decides for you vs. asks — each is a floor-not-pin default,
never a change to *what* gets covered:

| Lever | What it decides | Set via | Canonical |
|---|---|---|---|
| **Interview depth** (easy / medium / hard) | how many questions `specify` / `clarify` / `design` ask | `/sdd-one:config`, or `--depth=` inline for one run | [`interview-depth.md`](./skills/_shared/interview-depth.md) |
| **Target surface** (backend-service / web-frontend / mobile-app / desktop-app / cli / worker / library-sdk) | which C4 container the feature targets; gates the `ui` task layer, UI-driven sequences, and the frontend test tiers | declared by `design` §4, from the spec's "for whom" | [`surfaces.md`](./skills/_shared/surfaces.md) |
| **Judgment model & effort** | which model tier the judgment agents (reviewer/critic/devils-advocate/strategist/analyst) run at; L/XL escalates critical verifications to `effort: xhigh` | `/sdd-one:config` (writes `judgment_model`, `model_<role>`, `effort_<role>`) | [`agent-roster.md`](./skills/_shared/agent-roster.md) |
| **Route** (quick / standard / full) | how aggressively optional stages (clarify/sequences/data-model/api/plan-tests) auto-skip when their N/A condition holds | `.route`, defaulted by size (XS/S → quick, M → standard, L/XL → full) and confirmed at `classify-size` | [`size-matrix.md`](./skills/_shared/size-matrix.md) |

No dial weakens diagram presentation (always confirmed **in prose**, written to file, never
dumped raw — [`diagram-presentation.md`](./skills/_shared/diagram-presentation.md)) or acceptance-criteria
coverage (every spec §4 story + §5 AC traced end-to-end, `easy`/XS just asks fewer questions).

### The settings file

Six skills — `interview`, `survey`, `roadmap`, `scaffold`, `specify`, `implement` — **create**
`.claude/sdd-one.local.md` after their entry gate (`interview` defers creation until its final
writable brief step), so the file exists before downstream stages need it
instead of surfacing three stages later. It's per-project, gitignored (the `.gitignore` patch is
the only committed part), and self-documenting: every key carries its default and allowed values
inline. **`/sdd-one:config` is the only thing that changes a value** — it creates the file first, so
you have a working config before answering anything, then asks five grouped questions and patches
only the keys you confirm.

This is exactly what lands on disk, defaults and all:

```yaml
interview_depth: medium    # easy | medium | hard — plugin-wide default for specify/clarify/design
tdd: true                  # enforce red→green→refactor
team_mode: false           # true → agent team via TeamCreate
workflow_mode: auto        # auto → dynamic Workflow; off → never
max_parallel_agents: 3     # integer ≥1 — fan-out cap for team/workflow modes (1 = sequential)
isolation: worktree        # worktree | inplace (parallel>1 ⇒ forces worktree)
stop_on_red: true          # halt on a red that survives escalation, vs drop-and-continue
max_red_retries: 3         # integer ≥1 — RED→GREEN attempts before escalation
gate_lint: true            # true | false — include lint in the per-task gate
gate_vet: true             # true | false — include vet / static-analysis in the per-task gate
require_integration: auto  # auto | always | never (Docker-probed)
auto_commit: per_task      # per_task | per_phase | off — off also stops document-stage commits
branch_strategy: feature   # feature | current
cmd_test_unit: ""          # empty = autodetect (escape hatch)
cmd_test_integration: ""
cmd_lint: ""
cmd_vet: ""
model_test_author: sonnet  # per-role model; inherit = session model
model_implementer: sonnet
model_reviewer: opus
judgment_model: opus       # tier alias (haiku|sonnet|opus|fable), inherit, or a full model id
effort_test_author: medium # per-role effort; raised to high on escalation
effort_implementer: medium
effort_reviewer: high
```

Grouped the way `/sdd-one:config` asks about them — one answer per group, several keys per answer:

| Group | Keys | Default | What it decides |
|---|---|---|---|
| **Interview depth** | `interview_depth` | `medium` | how many questions `specify` / `clarify` / `design` ask before deciding for you; never changes *what* is covered |
| **Model tier** | `judgment_model`, `model_test_author`, `model_implementer`, `model_reviewer`, `effort_test_author`, `effort_implementer`, `effort_reviewer` | judgment `opus`, execution `sonnet` | which tier the judgment agents and the execution agents run at. `judgment_model` is one switch for all five judges; `opus` is a floor, not a pin |
| **Strictness & gates** | `tdd`, `stop_on_red`, `max_red_retries`, `gate_lint`, `gate_vet`, `require_integration` | `true` / `true` / `3` / `true` / `true` / `auto` | whether the failing test comes first, what a surviving red does to the run, and which tiers the per-task gate runs |
| **Execution & commits** | `team_mode`, `workflow_mode`, `max_parallel_agents`, `isolation`, `auto_commit`, `branch_strategy` | `false` / `auto` / `3` / `worktree` / `per_task` / `feature` | sequential vs. agent team vs. dynamic workflow, how wide it fans out, and how finely the work commits (every document stage also commits its own documents, one commit per document; `auto_commit: off` turns that off too). `team_mode` / `workflow_mode` need Claude Code — on Codex CLI, Cursor and OpenCode they clamp to sequential |
| **Commands** *(never asked)* | `cmd_test_unit`, `cmd_test_integration`, `cmd_lint`, `cmd_vet` | `""` | empty means autodetect, which beats a pinned command that goes stale. Fill one only for a repo the cascade can't read |

**What `task` and `fix` use.** They read this file but never create it. They use the commands, `gate_lint`,
`gate_vet`, `require_integration`, `max_red_retries`, `auto_commit`, `branch_strategy`, and the model and
effort keys. The other keys have no effect on them: `tdd: false` doesn't turn off their test-first step.

Command detection (for the checks `implement`, `fix` and `task` run) is a stack-agnostic cascade: settings override →
`test_cmd` / `lint_cmd` in `spec-docs/architecture-map.md` → Makefile → `package.json` scripts → language manifests → Docker probe for integration.

## The design pipeline (UI features)

Three skills carry a UI feature from user flows to a per-state screen manifest, auto-skipped
end-to-end for backend-only work ([`size-matrix.md`](./skills/_shared/size-matrix.md)):

- **`design-system`** *(once per repo)* — the committed canon `spec-docs/design-system.md`: which tool
  screens are drawn with (Figma MCP / Pencil MCP / inline markdown), platform posture, tokens,
  component inventory.
- **`ux-flows`** *(after `clarify`)* — one mermaid flow per UI-touching user story + the `SCR-NN`
  screen inventory; `design` reads it as evidence for the target-surface declaration.
- **`screens`** *(between `api` and `tasks`)* — every screen in every state, derived from the ACs +
  sequence branches + contract errors; reuse-first — a `NEW` component only with a
  why-no-primitive-fits justification, registered back into the canon.

Downstream, the manifest is the contract: `tasks` cites SCR ids + states, `implement` builds to
the declared states with the named components, `review` checks the built screen against it.

## The implementation engine

`implement` reads `tasks.json`, builds a dependency DAG, and runs a **TDD cycle per task** —
`SELECT → RED → GREEN → REFACTOR → GATE → COMMIT`: a failing test first, proof the failure is for
the right reason, the minimal code to pass, refactors that stay green, the gate, then a commit
with `SDD-Task` / `SDD-AC` trailers.

Three execution modes, chosen automatically from settings + DAG shape (graceful fallback):

- **Sequential single-agent TDD** — the default and the floor everything degrades to.
- **Agent team** (`team_mode: true`) — `test-author` → `implementer` → `reviewer` over the DAG,
  coordinated through a shared task list, one git worktree per agent.
- **Dynamic workflow** (`workflow_mode: auto`) — a generated `Workflow` pipeline that fans out
  independent tasks up to a parallelism cap.

### When a stage refuses

Stages are gated: each one **hard-refuses when the artifact it consumes is missing** and names the
stage to run first. A refusal is not an error — it's the pipeline telling you which step was
skipped.

| Refusal | What it means | What to do |
|---|---|---|
| `design`: «run `specify` first» | there's no `spec.md` for this slug yet (or the slug is spelled differently) | run `/sdd-one:specify <slug>`; check the slug matches the folder under `spec-docs/features/` |
| `api`: «run `data-model` first» | the feature **changes the schema** but has no `data-model.md`. (No schema change → `api` doesn't refuse: it derives from the existing schema) | run `/sdd-one:data-model <slug>` |
| `tasks`: «no Accepted ADR» | `design` spawned no ADR (rare — usually a sign the SAD walk was cut short) | run `/sdd-one:decide-adr <slug>` for the key decision, or re-run `/sdd-one:design <slug>` |

`task` needs no earlier artifact, but it can stop too. Whatever the reason, it names it and prints the
command to run next. The most common cases:

| `task` stops because | What it means | What to do |
|---|---|---|
| the name is unknown | a single word, or words joined only by hyphens, matches no task; it may be a typo, so nothing is built | check the name, or describe the change in several words |
| a file it has to change already has uncommitted changes | the two changes couldn't be committed apart | commit or stash only that file, not the changes the task made, then run the command the stop message prints |
| three reviews are done and findings are still open | the change isn't good enough to commit yet | choose two more review rounds, the feature flow, or stop |
| a commit hook fails, or a merge, rebase or cherry-pick is in progress | the change is ready, but it can't be committed now | fix the cause or finish the Git operation, then run the printed command |
| no unit test command is found | nothing can run the test the change needs | set `cmd_test_unit` with `/sdd-one:config` |
| the change needs new user-facing behaviour, a schema change or a public contract change | it is a feature, not a small change; nothing is committed, and code already written stays in place | run `/sdd-one:start <description>` and choose feature |

`fix` stops for the same reasons, except the last one, and for these:

| `fix` stops because | What it means | What to do |
|---|---|---|
| the failure doesn't appear | the steps were run and the result was right; no code was changed. The record lists what was tried and what is missing | add the missing information to the record, then run `/sdd-one:fix <short-name>` |
| the cause can't be proven | there is a likely cause, but nothing shows that it is the real one, so nothing is fixed. The record lists the causes that were ruled out | add what you know to the record, then run `/sdd-one:fix <short-name>` |
| no test can show the bug, and you didn't agree to a check instead | without a test or a check nobody can tell whether the fix works | run `/sdd-one:fix <short-name>` again and accept the reproduction as the check, or make the code testable first |
| nothing promises the behaviour, or the fix needs a redesign | it is a feature, not a bug; the record says why, nothing is committed, and code already written stays in place | run `/sdd-one:start <description>` and choose feature |

## Repository layout

```
.claude-plugin/   plugin.json + marketplace.json (self-marketplace)
.codex-plugin/    Codex CLI plugin manifest (+ .agents/plugins/marketplace.json — its self-marketplace)
.cursor-plugin/   Cursor plugin manifest (skills/ + agents/ auto-discovered from the root)
.opencode-plugin/ OpenCode plugin code (registers skills, commands, subagents); its manifest is the root package.json
.copilot-plugin/ GitHub Copilot note — no manifest of its own: Copilot CLI reads .claude-plugin/ directly
install.cmd       Windows (cmd.exe only) installer for Copilot in an IDE — downloads the release bundle and copies it
package.json      OpenCode plugin manifest — `opencode plugin add github:ansimov-work/sdd-one`
install.sh        Codex CLI / Cursor / OpenCode / Copilot installer — copies the subtree, prefixes skill names, generates functional agents (+ OpenCode commands)
agents/           explorer, test-author, implementer, reviewer, critic, devils-advocate, researcher, strategist, analyst, pen-keeper
scripts/          check_opencode_plugin.mjs (CI: what the OpenCode plugin registers) + check_copilot_plugin.sh (CI: Copilot CLI installs the plugin and finds every skill) + build_copilot_bundle.sh / check_install_cmd.cmd (the Windows bundle + its cmd.exe test) + check_install_sh.sh (CI: install.sh touches only its own files) + validate_plugin.py (CI gate: manifests + skill/agent frontmatter + the consistency invariants — links resolve, /sdd-one: form, handoff block, single-source taxonomy, no _shared orphans)
skills/_shared/   canonical agent-roster / ask-style / critic / diagram-presentation / flows / handoff / interview-depth / mermaid-check / run-rules / self-check / settings-file / size-matrix / socratic-loop / surfaces / tool-adapters / work / write-and-commit (referenced, not duplicated)
skills/<name>/    SKILL.md spine + references/ (heavy detail) + templates/ (output scaffolds)
```

## License

Copyright 2026 Oleksandr Ansimov. Licensed under the [Apache License, Version 2.0](LICENSE).

sdd-one is derived from [sdd](https://github.com/genkovich/sdd) by Kyrylo Genkov, released under the
MIT License. The original MIT notice is kept in [`third_party_license/sdd.MIT.txt`](third_party_license/sdd.MIT.txt);
see [`NOTICE`](NOTICE) for attribution details.
