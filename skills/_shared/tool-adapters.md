# Tool adapters — running SDD under Codex CLI / Cursor / OpenCode (the cross-tool mapping)

> **Reference-only.** Not a skill. The skills are written against Claude Code's mechanisms
> (`/sdd-one:<name>` invocation, `AskUserQuestion`, named subagents, `TeamCreate` / `Workflow`,
> `/clear`). SKILL.md is the open Agent Skills format, so Codex CLI, Cursor and OpenCode run the
> **same files unchanged** — `install.sh` copies the repo subtree verbatim and each Claude-specific
> mechanism maps to the host tool's equivalent per the table below. At install time every skill
> name gets an `sdd-one-` prefix (the bare `review` / `design` / `api` would collide with generic
> names), so the Claude form `/sdd-one:specify` keeps its mapping: `sdd-one-specify`. OpenCode
> takes a skill's ID from its **directory**, so there the installer also renames each skill
> directory to `sdd-one-<name>` and rewrites the relative links into it — in an OpenCode install
> a link into the `config` skill points at its `sdd-one-config` directory. The OpenCode **plugin**
> (`.opencode-plugin/`) sets the IDs itself, so with it the directories keep their names.

## The mapping

| Mechanism (as written in the skills) | Claude Code | Codex CLI | Cursor | OpenCode |
|---|---|---|---|---|
| Invoke a stage | `/sdd-one:specify <slug>` | `$sdd-one-specify <slug>` | type `/`, pick `sdd-one-specify` | `/sdd-one-specify <slug>` — one command per skill, registered by the plugin (`opencode plugin add github:ansimov-work/sdd-one`) or written by `install.sh opencode` into `.opencode/commands/`; it runs the skill of the same ID |
| Ask the user (`AskUserQuestion`) | the native tool | numbered questions in plain text — **stop and wait** for the answer, never assume one | same as Codex | the native `question` tool — same question, same options with the same descriptions; plain text (as Codex) only when it is denied or absent |
| Spawn a subagent (`subagent_type: "sdd-one:researcher"`) | the named plugin agent | custom agent `sdd-one-researcher` installed into `.codex/agents/` (dispatch via `/agent`), or run the agent file's instructions inline | subagent `sdd-one-researcher` installed into `.cursor/agents/`, or inline | subagent `sdd-one-researcher` (`mode: subagent`), registered by the plugin or installed into `.opencode/agents/`, dispatched with the `subagent` tool; or inline |
| `TeamCreate` / `Workflow` (the `implement` engine modes) | native | sequential single-agent TDD — already the documented fallback floor | same as Codex | same as Codex |
| Fresh context between stages | `/clear` | `/new` | start a new chat | `/new` (or Ctrl+X N) |
| `model:` / `effort:` frontmatter | honored | advisory — the installer rewrites the generated agents' `model:` to `inherit`; the frontmatter in the verbatim skill/agent copies stays as documentation | same as Codex | advisory — the generated agents carry **no** `model:`, so each inherits the session's model; the verbatim copies keep theirs as documentation |
| Agent tool limits (`tools:` frontmatter) | honored | `sandbox_mode`: `workspace-write` for agents with Write/Edit, else `read-only` | the frontmatter is copied as-is | translated into `permissions`: each missing capability (edit · shell · webfetch · websearch) is a `deny`; `subagent` and `question` are always denied |
| Shared artifacts (`.size`, `.route`, `spec.md` + the other `docs/features/<slug>/…` files, `.claude/sdd-one.local.md`) | repo-relative files the **model itself** reads/writes with its file tools | identical — no host involvement, so they work unchanged; `.claude/` is just a directory in the repo here, not a host config dir | same as Codex | same as Codex |
| Native task list (`TaskCreate` / `TaskUpdate` — `implement` mirrors task status into it) | the native tools **when the session has them** (newer models expose them only with `CLAUDE_CODE_ENABLE_TODO_TOOLS`); absent → skip silently | none — skip silently; `tasks/tracker.md` + `tasks.json` stay the source of truth | same as Codex | same as Codex |
| Design-tool MCP (Figma / Pencil — used by `design-system` / `screens`) | the session's connected Figma / Pencil MCP tools, per the committed `docs/design-system.md` `tool` choice. ⚠ Pencil MCP writes into the app's **active document** and ignores `filePath` — verify identity via `get_app_state` before any write, and only the user's Cmd+S persists to disk | MCP not available in the host/session → **`code` mode**: inline markdown wireframes in `screens.md` + a **named degradation** in the manifest §Source and the handoff — never a blocked stage | same as Codex | the session's MCP servers when the Figma / Pencil server is configured in `opencode.json` (same ⚠ as Claude Code for Pencil); otherwise `code` mode as Codex |

The `CLAUDE_CODE_*` env vars the roster mentions (`CLAUDE_CODE_SUBAGENT_MODEL`,
`CLAUDE_CODE_EFFORT_LEVEL`, `CLAUDE_CODE_FORK_SUBAGENT`) are **Claude Code-only** — Codex CLI,
Cursor and OpenCode ignore them; use the host's own model settings instead.

**OpenCode also reads `.agents/skills/`** — the directory the Codex install writes. A repo with
both installs shows every skill twice in OpenCode (`specify` and `sdd-one-specify`); the
installer warns, and `install.sh codex --uninstall` removes the Codex copy.

## Interview interaction exception

`interview` detects the **actual available question channel**, not just the host name. Use a
native question tool if present; otherwise ask in plain text and wait. Decision questions may
have options; factual questions may be open text. Follow its adaptive exception in
[`ask-style.md`](./ask-style.md). A non-interactive/headless run stops before writes or helpers;
a missing branded `AskUserQuestion` alone does not mean no human can answer.
Inline helper fallback is a self-check, never an independent clean-context critique.

## The rule

When a mechanism is unavailable in the host tool, **degrade to the inline sequential
equivalent — never block the stage** on a missing host feature. The same rule covers a missing
**model tier**: when the selected model is unavailable to the account, retry the dispatch once on
`inherit` and continue — canonical in [`agent-roster.md`](./agent-roster.md) §Model availability.
The stage-handoff block ([`handoff.md`](./handoff.md)) is still printed in full every run; only
substitute the host's invocation + fresh-context forms from the table above.
