# GitHub Copilot plugin

The Copilot counterpart of `.claude-plugin/`, `.codex-plugin/`, `.cursor-plugin/` and
`.opencode-plugin/`.

**Why there is no manifest here:** Copilot CLI reads the plugin manifest from
[`.claude-plugin/plugin.json`](../.claude-plugin/plugin.json) and the marketplace listing from
[`.claude-plugin/marketplace.json`](../.claude-plugin/marketplace.json) (both are on its documented
lookup list), loads skills from `skills/` and agents from `agents/`, and takes the skill ID from
the folder name. The same files serve Claude Code and Copilot, so one version bump covers both and
nothing here can drift. A second manifest under `.github/plugin/` would be read first, shadow the
shared one, and sit next to the repo's own CI in `.github/workflows/`, so the repo does not add one.

| Piece | Role |
|---|---|
| [`../.claude-plugin/`](../.claude-plugin/) | the manifest and the self-marketplace Copilot reads |
| [`../scripts/check_copilot_plugin.sh`](../scripts/check_copilot_plugin.sh) | the guard: installs the plugin with the real `copilot` binary into a throw-away `HOME` and asserts that every skill is discovered. No login, no model call |

Install (Copilot CLI):

```sh
copilot plugin marketplace add ansimov-work/sdd-one
copilot plugin install sdd-one@sdd-one
```

Then start `copilot` and type `/sdd-one:specify <slug>`, or `/new` between stages. A plugin agent is
`sdd-one:<name>`, for example `copilot --agent sdd-one:reviewer`. Update with
`copilot plugin update sdd-one`; remove with `copilot plugin uninstall sdd-one`.

How every Claude-specific mechanism maps to Copilot:
[`skills/_shared/tool-adapters.md`](../skills/_shared/tool-adapters.md).

**No Copilot CLI?** Copilot in an IDE (IntelliJ and others) has no plugin install here, so use the
file route: `install.sh copilot` on macOS / Linux, `install.cmd` on Windows (cmd.exe only). Both lay
out the same files — installed once with `--global` under `~/.copilot` (skills in `skills/sdd-one-*/`,
agents as `agents/sdd-one-*.agent.md`) so every project sees them, or per project under `.github/` —
one `sdd-one-<name>` folder per skill with `name` equal to the folder (what VS Code, Visual Studio and
IntelliJ expect), so a skill runs as `/sdd-one-specify`. See the README for the commands.

**Use one route per repo.** Copilot also reads `.agents/skills/` and `.claude/skills/`, so the Codex
install (`install.sh codex`) next to the plugin lists every skill twice.

After changing a manifest, a skill folder or an agent, run `bash scripts/check_copilot_plugin.sh`
(needs `copilot` on `PATH`; CI installs it from npm). Copilot CLI is GitHub's proprietary software:
a dev and CI tool here, never bundled or redistributed by this repo.
