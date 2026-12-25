# Contributing to sdd-one project

## Adding or editing a skill

A skill lives in `skills/<name>/` and is the **source of truth** for its stage.

1. **`SKILL.md` is a short spine.** Frontmatter (`name` + a third-person `description` with
   3–5 English trigger phrases) then a numbered Protocol. Keep it lean — target well
   under ~140 lines. Heavy detail goes in `references/`; output scaffolds go in `templates/`.
2. **Don't duplicate shared logic.** The 4-state Socratic machine, the clean-context critic,
   the size matrix, and the `AskUserQuestion` style live once in `skills/_shared/`. Reference
   them with a relative link and keep only a short per-skill **delta** (your decision-types,
   your section list, your F6 specialization).
3. **Stay stack-agnostic.** No hard-coded language, tracker, test framework, or load tool.
   Detect what the repo uses, or name the detected tool as «whatever your repo already uses».
4. **Gate your inputs.** If a prerequisite artifact is missing, hard-refuse with a pointer to
   the skill that produces it.
5. **One level of `references/`.** No nested reference folders.

## Every flow starts by its name

**Rule, for the whole project and every release:** a work type whose flow is available can be started by
typing its name, `/sdd-one:<work type>`, on every host. The short names live in the «Flow names» table of
[`skills/_shared/flows.md`](./skills/_shared/flows.md). When you add a flow, or make one available:

1. If the flow's only stage already has the name of the type (like `task`), nothing more is needed.
2. Otherwise add `skills/<work type>/SKILL.md`, a flow name that only follows another skill. It follows the
   stage itself when that stage takes free text and does the whole job in one session (`bug` → `fix`), and
   `start` with the type already picked in every other case (`feature` → `start`). Copy the shape of
   [`skills/bug/SKILL.md`](./skills/bug/SKILL.md) or [`skills/feature/SKILL.md`](./skills/feature/SKILL.md),
   and the `model`, `effort` and `agents` of the skill it follows.
3. For a name that opens `start`, add it to the **Direct pick** input of
   [`skills/start/SKILL.md`](./skills/start/SKILL.md).
4. Add its row to the «Flow names» table and to «Start by name» in the README.

A type without a flow of its own gets no name. Renaming the plugin or a stage never drops a flow name. The
validator checks all of this in every pull request, and the release workflow runs it again before it
publishes. Flow names are not counted as skills in "N atomic skills".

## Subagents

Engine subagents live in `agents/*.md` with `name` / `description` / `model` / `effort`
frontmatter and a system prompt that instructs them to read upstream artifacts directly. Each
agent pins the **role-fit tier alias** per
[`skills/_shared/agent-roster.md`](./skills/_shared/agent-roster.md) — `haiku` for scan, `sonnet`
for execution, `opus` for judgment — overridable at dispatch (the `judgment_model` switch, the
`model_<role>` keys, env). `install.sh` rewrites the generated Codex / Cursor agent copies to
`model: inherit`; the generated OpenCode agents carry no `model:` at all (OpenCode then inherits the
session's model) and turn `tools:` into `permissions` denies.

**The OpenCode plugin.** `.opencode-plugin/index.js` reads `skills/` and `agents/` at startup and
registers them, so a new skill or agent needs no plugin change. Keep it free of dependencies
(the validator checks this) and run `node scripts/check_opencode_plugin.mjs` after touching it.
OpenCode's plugin API is still changing; the plugin was checked against OpenCode 2.5.1.

**The Copilot plugin.** Copilot CLI installs the repo straight from `.claude-plugin/` (it reads
`plugin.json` and `marketplace.json` there), so there is no Copilot manifest to maintain and a
version bump covers it. Do **not** add `.github/plugin/plugin.json` or `.github/plugin/marketplace.json`:
Copilot checks those locations before `.claude-plugin/`, so they would shadow the shared manifests.
Run `bash scripts/check_copilot_plugin.sh` after changing a manifest, a skill folder or an agent's
frontmatter (it needs the `copilot` binary; CI installs it from npm). Copilot reads an agent's
`tools:` Claude names as aliases and falls back to the session model when `model:` can't be honored,
so the agent files need no Copilot variant.

**The Copilot file install and `install.cmd`.** For Copilot in an IDE without the CLI,
`install.sh copilot` lays the skills out **flat** under `.github/skills/` (global: `~/.copilot/skills/`):
one `sdd-one-<name>` folder per skill plus `sdd-one-shared`, `name:` equal to the folder (VS Code and
Visual Studio require it), relative links rewritten like the OpenCode install, and links to agent docs
retargeted to the generated `sdd-one-<name>.agent.md` agents (`model` / `effort` / `color` dropped) — pure
`sed`, no python3. CI asserts name = folder and that the link count/broken count equal the source's. Windows has only `cmd.exe` in the locked-down
case, which cannot rewrite text, so `scripts/build_copilot_bundle.sh` runs `install.sh copilot` into a
staging dir and zips `skills/` + `agents/`; the `release` workflow attaches that zip to every `v*`
tag and `install.cmd` downloads it (`releases/latest/download/`, or `--ref`). Keep `install.cmd` and
`scripts/check_install_cmd.cmd` **ASCII with CRLF line endings** (`.gitattributes` marks `*.cmd` as `-text` so git keeps the
CRLF bytes and `raw.githubusercontent.com` serves them; `cmd` can miss `goto` labels in LF files). The `install-cmd-windows` CI job runs the check under
real `cmd.exe`; there is no way to run it on macOS / Linux, so a change to `install.cmd` is
unverified until that job passes. Do not add PowerShell: blocked PowerShell is the reason it exists.

**What the installers may touch.** `install.sh` and `install.cmd` delete and overwrite only files named in
`sdd-one-install.txt`, the list they write next to the `agents` folder (one relative path per line, forward
slashes, `#` comments, LF or CRLF; both scripts read each other's). Never delete by a name pattern in the
target: count and search in the build folder or the bundle instead. The one exception is an install from
before the list existed, cleaned once by the literal prefix `sdd-one-`; keep that literal if the prefix ever
changes. The list can come with a cloned repo, so both scripts ignore entries that leave the skills /
agents / commands folders. Run `scripts/check_install_sh.sh` after changing `install.sh`, and keep its cases
and those of `scripts/check_install_cmd.cmd` in step.

**Cross-skill links and OpenCode.** OpenCode uses a skill's directory as its ID, so `install.sh`
renames every skill dir to `sdd-one-<name>` and rewrites relative links into skill dirs
(`../<skill>/…`, `../../<skill>/…`, `skills/<skill>/…`). Write cross-skill references in one of those
forms — a skill path without a `../` or `skills/` right before it (e.g. a bare `design/SKILL.md`)
won't be rewritten. CI compares the
installed tree's link count and broken-link count against the source and fails on any drift.

## Before you open a PR

Run the validator locally — it's the same gate the `validate` GitHub workflow runs, and it now
enforces the plugin's **conventions**, not just its structure:

```bash
python3 scripts/validate_plugin.py
```

It checks that the plugin + marketplace manifests agree on name / version / description, that the
version is semver, that every skill and agent carries its required frontmatter (and that `_shared/`
stays reference-only), **and** the consistency invariants in the checklist below. It also greps for
references to the excluded legacy dirs. (The check count is a moving target — CI asserts exit 0, not
a fixed number.)

### Pre-PR checklist

- [ ] **`python3 scripts/validate_plugin.py` passes** (exit 0).
- [ ] **One canonical source / DRY.** Shared logic — the Socratic machine, the critic, the size
      matrix, the ask-style, the surface taxonomy, the handoff block — lives once in
      `skills/_shared/`. Link to it with a relative path and keep only your per-skill *delta*; never
      copy a `_shared/` table (e.g. the surface taxonomy) into a `SKILL.md`.
- [ ] **Stack-agnostic.** No hard-coded language, tracker, test framework, or build/load tool —
      detect what the repo uses, or name it «whatever your repo already uses».
- [ ] **Every skill ends with the handoff block** ([`skills/_shared/handoff.md`](./skills/_shared/handoff.md))
      as its final step.
- [ ] **Every available flow starts by its name** — see [the rule](#every-flow-starts-by-its-name).
- [ ] **Invocation form is `/sdd-one:<name>`** — the namespaced form, never the hyphenated `/sdd-one-<name>`.
- [ ] **Relative links resolve.** A `[text](./path.md)` target is a real file. The one exception is a
      template-runtime path (`../spec.md`, `../sad.md`, `../contracts/…`, …) that resolves only inside
      a generated `spec-docs/features/<slug>/` folder — those are allowlisted in the validator.
- [ ] **References in `references/`, templates in `templates/`** — one level deep, no nested folders.
- [ ] **Skill frontmatter never pins an entitlement-gated tier** (`model: opus` / `model: fable`) —
      frontmatter executes before any settings are read, so an account without that tier hard-fails
      at skill start; skills declare `model: inherit` and the validator fails otherwise.
- [ ] **No version-pinned model-capability claims** (like «only on Opus 4.8») — they rot with every
      model release; phrase by tier / by what the resolved model supports.

### Behaviour evals (on-demand — NOT in CI)

`evals/` holds end-to-end skill-behaviour scenarios (they invoke `claude -p` headlessly and an
LLM judge — they cost tokens and are non-deterministic, so they never run in CI). When you change
a skill's *protocol* (gates, routing, artifact shape), run the closest scenario locally:

```bash
./evals/run.sh design-gate-refusal    # or: specify-happy-path, classify-size
```

See [`evals/README.md`](./evals/README.md) for prerequisites and how to add a scenario.

## Releasing

1. Bump the version in **all five** manifests (Copilot reads the two in `.claude-plugin/`; it has none of its own) — `.claude-plugin/plugin.json`,
   `.claude-plugin/marketplace.json`, `.codex-plugin/plugin.json`, `.cursor-plugin/plugin.json`,
   `package.json` (the OpenCode plugin) — the validator fails on any mismatch.
2. `python3 scripts/validate_plugin.py` → exit 0; push to `main`; tag `vX.Y.Z`.
3. Claude Code and Codex pick the release up straight from git (`/plugin install sdd-one@sdd-one` +
   `/reload-plugins`; `codex plugin marketplace upgrade sdd-one`). The `install.sh` path (Codex,
   Cursor, OpenCode) always downloads `main` (or `--ref vX.Y.Z`). OpenCode has no marketplace:
   `opencode plugin add github:ansimov-work/sdd-one` installs the default branch and
   `opencode plugin update` refreshes it (`#vX.Y.Z` pins a tag). Only the Cursor **marketplace**
   listing goes through a review — see below. The Windows `install.cmd` needs the release asset: pushing the `vX.Y.Z` tag runs
   `.github/workflows/release.yml`, which creates the GitHub release if missing and uploads
   `sdd-one-copilot.zip`. Copilot CLI installs from the same `.claude-plugin/`
   manifests (`copilot plugin marketplace add ansimov-work/sdd-one`, then `copilot plugin update sdd-one`).

### Publishing to the Cursor marketplace

Cursor plugins are distributed as public git repositories and **manually reviewed** — both the
first listing and every subsequent update:

1. **Pre-check locally.** Copy the repo to `~/.cursor/plugins/local/sdd-one`, restart Cursor (or run
   **Developer: Reload Window**), type `/` in the chat and confirm the skills appear.
2. **The repo already satisfies the format.** `.cursor-plugin/plugin.json` is the manifest (only
   `name` is strictly required; we also ship displayName / version / description / author /
   license), and `skills/` + `agents/` are auto-discovered from the repo root. A
   `.cursor-plugin/marketplace.json` is only needed for multi-plugin repos — not here.
3. **Submit** the repo URL at [cursor.com/marketplace/publish](https://cursor.com/marketplace/publish)
   and wait for the review. After approval the plugin appears on cursor.com/marketplace and in
   the in-app marketplace panel; users install it from there, project- or user-scoped.
4. **Updates are re-reviewed** before the marketplace refreshes; the `install.sh` git path keeps
   tracking `main` immediately, review or not.
