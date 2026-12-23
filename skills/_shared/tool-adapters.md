# Tool adapters — running SDD under Codex CLI / Cursor / OpenCode / GitHub Copilot (the cross-tool mapping)

> **Reference-only.** Not a skill. The skills are written against Claude Code's mechanisms
> (`/sdd-one:<name>` invocation, `AskUserQuestion`, named subagents, `TeamCreate` / `Workflow`,
> `/clear`). SKILL.md is the open Agent Skills format, so Codex CLI, Cursor, OpenCode and GitHub Copilot
> run the **same files unchanged** — `install.sh` copies the repo subtree verbatim and each Claude-specific
> mechanism maps to the host tool's equivalent per the table below. At install time every skill
> name gets an `sdd-one-` prefix (the bare `review` / `design` / `api` would collide with generic
> names), so the Claude form `/sdd-one:specify` keeps its mapping: `sdd-one-specify`. OpenCode
> takes a skill's ID from its **directory**, so there the installer also renames each skill
> directory to `sdd-one-<name>` and rewrites the relative links into it — in an OpenCode install
> a link into the `config` skill points at its `sdd-one-config` directory. The OpenCode **plugin**
> (`.opencode-plugin/`) sets the IDs itself, so with it the directories keep their names.
>
> **GitHub Copilot** CLI needs no installer: it installs the repo as a native plugin from the
> `.claude-plugin/` manifests (skills keep their names and directories, invoked as `/sdd-one:<name>`
> and `sdd-one:<agent>` exactly as in Claude Code). GitHub documents the same plugin format for the
> GitHub Copilot app and VS Code. **Without the CLI** (Copilot in an IDE such as IntelliJ), the file route
> applies instead: `install.sh copilot` (macOS / Linux) or `install.cmd` (Windows, cmd.exe only) copies
> the skills into `.github/skills/` (or `~/.copilot/skills/`), **one flat `sdd-one-<name>` folder per skill**
> plus `sdd-one-shared` for the `_shared` docs, with `name:` set to the same string (VS Code and Visual
> Studio require name = folder name; in Copilot a skill is its own slash command: `/sdd-one-specify`).
> Like the OpenCode install, the relative links into renamed folders are rewritten, and the links to
> an agent doc now point at the generated `agents/sdd-one-<name>.agent.md` (`model`, `effort` and `color`
> dropped, `tools:` kept). Checked here: Copilot CLI (installed from GitHub; `/skills` lists the skills and `/agent` the `sdd-one:<agent>` agents) and the Copilot plugin for IntelliJ IDEA (its `/skills` list shows the plugin's skills; agents there unchecked). VS Code and Visual Studio: their docs name the same locations, not tried yet.

## The mapping

| Mechanism (as written in the skills) | Claude Code | Codex CLI | Cursor | OpenCode | GitHub Copilot (CLI · app) |
|---|---|---|---|---|---|
| Invoke a stage | `/sdd-one:specify <slug>` | `$sdd-one-specify <slug>` | type `/`, pick `sdd-one-specify` | `/sdd-one-specify <slug>` — one command per skill, registered by the plugin (`opencode plugin add github:ansimov-work/sdd-one`) or written by `install.sh opencode` into `.opencode/commands/`; it runs the skill of the same ID | `/sdd-one:specify <slug>` — a plugin skill runs as `/<plugin>:<skill>`, the Claude form (the file install without the CLI: `/sdd-one-specify <slug>`). Install once: `copilot plugin marketplace add ansimov-work/sdd-one`, then `copilot plugin install sdd-one@sdd-one` (the CLI reads the repo's `.claude-plugin/` manifests; no `install.sh` step) |
| Ask the user (`AskUserQuestion`) | the native tool | numbered questions in plain text — **stop and wait** for the answer, never assume one | same as Codex | the native `question` tool — same question, same options with the same descriptions; plain text (as Codex) only when it is denied or absent | the native `ask_user` tool — same question, same options; numbered plain text (as Codex) when it is disabled (`--no-ask-user`) or the run is non-interactive |
| Spawn a subagent (`subagent_type: "sdd-one:researcher"`) | the named plugin agent | custom agent `sdd-one-researcher` installed into `.codex/agents/` (dispatch via `/agent`), or run the agent file's instructions inline | subagent `sdd-one-researcher` installed into `.cursor/agents/`, or inline | subagent `sdd-one-researcher` (`mode: subagent`), registered by the plugin or installed into `.opencode/agents/`, dispatched with the `subagent` tool; or inline | plugin agent `sdd-one:researcher` (from `agents/`), dispatched by the `task` tool; or run the agent file's instructions inline |
| `TeamCreate` / `Workflow` (the `implement` engine modes) | native | sequential single-agent TDD — already the documented fallback floor | same as Codex | same as Codex | sequential single-agent TDD, as Codex. Copilot has `/fleet` and `copilot workflow`, but the engine does not drive them |
| Fresh context between stages | `/clear` | `/new` | start a new chat | `/new` (or Ctrl+X N) | `/new` (or `/clear`) |
| `model:` / `effort:` frontmatter | honored | advisory — the installer rewrites the generated agents' `model:` to `inherit`; the frontmatter in the verbatim skill/agent copies stays as documentation | same as Codex | advisory — the generated agents carry **no** `model:`, so each inherits the session's model; the verbatim copies keep theirs as documentation | advisory — a `model:` that cannot be honored falls back to the session's model instead of failing the dispatch; `effort:` and `color:` are not Copilot fields. The verbatim agent files keep them as documentation |
| Agent tool limits (`tools:` frontmatter) | honored | `sandbox_mode`: `workspace-write` for agents with Write/Edit, else `read-only` | the frontmatter is copied as-is | translated into `permissions`: each missing capability (edit · shell · webfetch · websearch) is a `deny`; `subagent` and `question` are always denied | honored — Copilot accepts the Claude names as aliases (`Read`→read, `Grep`/`Glob`→search, `Bash`→execute, `Write`/`Edit`→edit, `WebSearch`/`WebFetch`→web); the `mcp__pencil__*` names of `pen-keeper` are not aliases |
| Shared artifacts (`.size`, `.route`, `spec.md` + the other `spec-docs/features/<slug>/…` files, `.claude/sdd-one.local.md`) | repo-relative files the **model itself** reads/writes with its file tools | identical — no host involvement, so they work unchanged; `.claude/` is just a directory in the repo here, not a host config dir | same as Codex | same as Codex | identical — repo-relative files the model reads/writes itself; no host involvement |
| Native task list (`TaskCreate` / `TaskUpdate` — `implement` mirrors task status into it) | the native tools **when the session has them** (newer models expose them only with `CLAUDE_CODE_ENABLE_TODO_TOOLS`); absent → skip silently | none — skip silently; `tasks/tracker.md` + `tasks.json` stay the source of truth | same as Codex | same as Codex | none of the Claude task tools — skip silently; `tasks/tracker.md` + `tasks.json` stay the source of truth |
| Design-tool MCP (Figma / Pencil — used by `design-system` / `screens`) | the session's connected Figma / Pencil MCP tools, per the committed `spec-docs/design-system.md` `tool` choice. ⚠ Pencil MCP writes into the app's **active document** and ignores `filePath` — verify identity via `get_app_state` before any write, and only the user's Cmd+S persists to disk | MCP not available in the host/session → **`code` mode**: inline markdown wireframes in `screens.md` + a **named degradation** in the manifest §Source and the handoff — never a blocked stage | same as Codex | the session's MCP servers when the Figma / Pencil server is configured in `opencode.json` (same ⚠ as Claude Code for Pencil); otherwise `code` mode as Codex | the session's MCP servers when Figma / Pencil is configured (`copilot mcp`; same ⚠ as Claude Code for Pencil); otherwise `code` mode as Codex |

The `CLAUDE_CODE_*` env vars the roster mentions (`CLAUDE_CODE_SUBAGENT_MODEL`,
`CLAUDE_CODE_EFFORT_LEVEL`, `CLAUDE_CODE_FORK_SUBAGENT`) are **Claude Code-only** — Codex CLI,
Cursor, OpenCode and Copilot ignore them; use the host's own model settings instead.

**OpenCode also reads `.agents/skills/`** — the directory the Codex install writes. A repo with
both installs shows every skill twice in OpenCode (`specify` and `sdd-one-specify`); the
installer warns, and `install.sh codex --uninstall` removes the Codex copy.

**Copilot also reads `.agents/skills/` and `.claude/skills/`** (project) **and `~/.agents/skills/`**
(personal). With the plugin installed, a Codex install in the same repo lists every skill twice in
Copilot (the plugin's `specify` and the copy's `sdd-one-specify`). Use one route per repo.

## Interview interaction exception

`interview` detects the **actual available question channel**, not just the host name. Use a
native question tool if present; otherwise ask in plain text and wait. Decision questions may
have options; factual questions may be open text. Follow its adaptive exception in
[`ask-style.md`](./ask-style.md). A non-interactive/headless run stops before writes or helpers;
a missing branded `AskUserQuestion` alone does not mean no human can answer.
Inline helper fallback is a self-check, never an independent clean-context critique.

## The rule

When a mechanism is unavailable in the host tool, **degrade to the inline sequential
equivalent — never block the stage** on a missing host feature. One named exception: without
sub-agents, `task` stops before its review, and a fresh session reviews. An inline review by the session
that wrote the change would not be independent
([`run-rules.md`](../task/references/run-rules.md#hosts-without-sub-agents)). The same rule covers a missing
**model tier**: when the selected model is unavailable to the account, retry the dispatch once on
`inherit` and continue — canonical in [`agent-roster.md`](./agent-roster.md) §Model availability.
The stage-handoff block ([`handoff.md`](./handoff.md)) is still printed in full every run; only
substitute the host's invocation + fresh-context forms from the table above.
