# OpenCode plugin

The OpenCode counterpart of `.claude-plugin/`, `.codex-plugin/` and `.cursor-plugin/`.

**Why there is no `plugin.json` here:** OpenCode has no declarative plugin manifest. An OpenCode
plugin is an npm-compatible package, so its manifest is the repo's root
[`package.json`](../package.json). Its `exports["."]` points at [`index.js`](./index.js), and its
`files` list makes a git install include `skills/` and `agents/`.

| File | Role |
|---|---|
| [`../package.json`](../package.json) | the manifest: name, version (kept in step with the other manifests by `scripts/validate_plugin.py`), entry point, packaged files |
| [`index.js`](./index.js) | the plugin: at startup it registers every `skills/<name>/SKILL.md` as skill `sdd-one-<name>`, one `/sdd-one-<name>` command per skill, and every `agents/<name>.md` as subagent `sdd-one-<name>` |

Install: `opencode plugin add github:ansimov-work/sdd-one`. Without the plugin, use
`install.sh opencode`, which copies files into each project. How every Claude-specific mechanism
maps to OpenCode: [`skills/_shared/tool-adapters.md`](../skills/_shared/tool-adapters.md).

After changing `index.js`, run `node scripts/check_opencode_plugin.mjs`. The plugin has no
dependencies on purpose, and it was checked against OpenCode 2.5.1.
