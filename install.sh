#!/usr/bin/env bash
# SDD installer for Codex CLI, Cursor, OpenCode and GitHub Copilot (Claude Code installs natively via /plugin).
#
# SKILL.md is the open Agent Skills format, so all four tools run the repo's skills unchanged.
# The script copies the skills/ + agents/ subtree VERBATIM under <skills-root>/sdd-one/ (the
# relative cross-links between skills, _shared/ and agents/ keep resolving by construction),
# prefixes every skill name with `sdd-one-` (the bare review/design/api would collide with
# generic names), and generates the host tool's functional agents from agents/*.md. OpenCode
# takes a skill's ID from its directory, not its `name:` — there the skill dirs are renamed too
# and the relative links into them rewritten, plus one /sdd-one-<skill> command per skill.
# How each Claude-specific mechanism maps: skills/_shared/tool-adapters.md.
#
# Usage:
#   install.sh <codex|cursor|opencode|copilot|claude> [--global] [--prefix DIR] [--ref REF] [--src DIR] [--uninstall]
#
#   codex | cursor | opencode | copilot   target tool (claude just prints the native /plugin commands)
#                    copilot = the file route for the Copilot IDE plugins (IntelliJ, ...) that has no
#                    `copilot` CLI: skills → .github/skills, agents → .github/agents (--global: ~/.copilot)
#   --tool TOOL      the same target tool, named form — `--tool codex` == `codex`
#   --global         install for the user instead of the current directory ($HOME; OpenCode:
#                    ${XDG_CONFIG_HOME:-~/.config}/opencode)
#   --prefix DIR     install under DIR (overrides --global and $PWD; mainly for testing)
#   --ref REF        git ref of ansimov-work/sdd-one to download (default: main)
#   --src DIR        install from a local checkout instead of downloading
#   --uninstall      remove a previous install from the chosen prefix and exit
#
# Dependencies: curl + tar (download mode); python3 only for the Codex / OpenCode custom agents
# (optional — without it the skills still install and agent dispatch degrades to inline).
# Windows (cmd, no PowerShell, no bash): install.cmd installs the Copilot bundle instead.

set -euo pipefail

REPO="ansimov-work/sdd-one"

log()  { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die()  { printf 'error: %s\n' "$*" >&2; exit 1; }

usage() {
  # The header comment is the help text — but under `curl … | bash -s --` there is no script
  # file: $0 is just "bash" and BASH_SOURCE is empty. Reading "$0" then fails, and set -e kills
  # the script before `die` can say what was wrong. Fall back to the one-line synopsis.
  if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    sed -n '2,29p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
  else
    printf '%s\n' "usage: install.sh <codex|cursor|opencode|copilot|claude> [--global] [--prefix DIR] [--ref REF] [--src DIR] [--uninstall]" \
      "(full help: https://github.com/${REPO}/blob/main/install.sh)" >&2
  fi
}

TOOL=""
PREFIX=""
GLOBAL=0
REF="main"
SRC=""
UNINSTALL=0

while [ $# -gt 0 ]; do
  case "$1" in
    codex|cursor|opencode|copilot|claude) TOOL="$1" ;;
    --tool)
      shift
      case "${1:?--tool needs codex|cursor|opencode|copilot|claude}" in
        codex|cursor|opencode|copilot|claude) TOOL="$1" ;;
        *) usage; die "--tool must be codex, cursor, opencode, copilot or claude (got: $1)" ;;
      esac
      ;;
    --global)    GLOBAL=1 ;;
    --prefix)    shift; PREFIX="${1:?--prefix needs a directory}" ;;
    --ref)       shift; REF="${1:?--ref needs a git ref}" ;;
    --src)       shift; SRC="${1:?--src needs a directory}" ;;
    --uninstall) UNINSTALL=1 ;;
    -h|--help)   usage; exit 0 ;;
    *) usage; die "unknown argument: $1" ;;
  esac
  shift
done

[ -n "$TOOL" ] || { usage; die "missing target tool: codex | cursor | opencode | copilot | claude"; }

if [ "$TOOL" = "claude" ]; then
  cat <<'EOF'
SDD installs natively in Claude Code — run inside a Claude Code session:

  /plugin marketplace add ansimov-work/sdd-one
  /plugin install sdd-one@sdd-one
EOF
  exit 0
fi

USER_LEVEL=0   # --global without --prefix: OpenCode's user config lives under XDG, not $HOME/.opencode
if [ -z "$PREFIX" ]; then
  if [ "$GLOBAL" = 1 ]; then PREFIX="$HOME"; USER_LEVEL=1; else PREFIX="$PWD"; fi
fi

COMMANDS_DIR=""   # OpenCode only — skills are not slash commands there
case "$TOOL" in
  codex)  SKILLS_ROOT="$PREFIX/.agents/skills"; AGENTS_DIR="$PREFIX/.codex/agents" ;;
  cursor) SKILLS_ROOT="$PREFIX/.cursor/skills"; AGENTS_DIR="$PREFIX/.cursor/agents" ;;
  copilot)
    # Copilot reads skills/ and agents/ under .github (project) and ~/.copilot (personal) — the
    # same two folder names in both, so one bundle layout serves both scopes (install.cmd too).
    if [ "$USER_LEVEL" = 1 ]; then CP_ROOT="$HOME/.copilot"; else CP_ROOT="$PREFIX/.github"; fi
    SKILLS_ROOT="$CP_ROOT/skills"; AGENTS_DIR="$CP_ROOT/agents"
    ;;
  opencode)
    if [ "$USER_LEVEL" = 1 ]; then OC_ROOT="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
    else OC_ROOT="$PREFIX/.opencode"; fi
    SKILLS_ROOT="$OC_ROOT/skills"; AGENTS_DIR="$OC_ROOT/agents"; COMMANDS_DIR="$OC_ROOT/commands"
    ;;
esac

# Removes everything this script owns in the chosen location — never a file it did not write
# (all generated names carry the sdd-one prefix). The COMMANDS_DIR guard keeps an empty value
# from turning the glob into /sdd-one-*.md.
remove_install() {
  rm -rf "${SKILLS_ROOT:?}/sdd-one"
  # Copilot: a FLAT layout, one folder per skill, every one named sdd-one-* (also sdd-one-shared)
  if [ "$TOOL" = "copilot" ]; then rm -rf "${SKILLS_ROOT:?}"/sdd-one-*; fi
  rm -f "$AGENTS_DIR"/sdd-one-*.toml "$AGENTS_DIR"/sdd-one-*.md   # .md also matches *.agent.md
  if [ -n "$COMMANDS_DIR" ]; then rm -f "$COMMANDS_DIR"/sdd-one-*.md; fi
}

# --- idempotent clean (also the uninstall path) ------------------------------------------
remove_install

if [ "$UNINSTALL" = 1 ]; then
  log "uninstalled sdd-one from $PREFIX ($TOOL)"
  exit 0
fi

# --- resolve the source tree -------------------------------------------------------------
# cleanup also rolls back a PARTIAL install: if the script dies after the copy started but
# before the summary (INSTALL_DONE=1), the half-copied tree + generated agents are removed —
# the prefix is left clean, not with a silently broken install.
CLEANUP_DIR=""
INSTALL_DONE=0
cleanup() {
  if [ -n "$CLEANUP_DIR" ]; then rm -rf "$CLEANUP_DIR"; fi
  if [ "$INSTALL_DONE" != 1 ]; then remove_install; fi
}
trap cleanup EXIT

if [ -z "$SRC" ]; then
  command -v curl >/dev/null 2>&1 || die "curl is required to download $REPO"
  command -v tar  >/dev/null 2>&1 || die "tar is required to unpack $REPO"
  CLEANUP_DIR="$(mktemp -d)"
  log "downloading ${REPO}@${REF} …"
  curl -fsSL "https://codeload.github.com/${REPO}/tar.gz/${REF}" \
    | tar -xz --strip-components=1 -C "$CLEANUP_DIR" \
    || die "download/unpack of ${REPO}@${REF} failed — check the ref exists (e.g. --ref main or a release tag like v1.9.2) and your network"
  SRC="$CLEANUP_DIR"
fi

[ -f "$SRC/skills/specify/SKILL.md" ] \
  || die "source $SRC does not look like the sdd-one repo (skills/specify/SKILL.md missing)"

# --- collision check: a marketplace install would list every skill twice ------------------
# `codex plugin marketplace add` registers the ORIGINAL names ($specify); this script installs
# the sdd-one- prefixed copies. Both at once → a doubled skill list. Warn, don't block (README:
# "pick one of the two paths").
if [ "$TOOL" = "codex" ] && [ -f "$HOME/.codex/config.toml" ] \
   && grep -q 'plugins."sdd-one@' "$HOME/.codex/config.toml" 2>/dev/null; then
  warn "a marketplace install of sdd-one is already registered in ~/.codex/config.toml — adding the script install too will list each skill twice (\$specify AND \$sdd-one-specify); pick one path (see README), or remove the marketplace plugin"
fi

# OpenCode ALSO discovers .agents/skills (project and ~) — the very dir the Codex install writes.
# With both installs, OpenCode lists every skill twice (`specify` from the Codex copy AND
# `sdd-one-specify`). Warn from either side, don't block: the two tools can share one repo.
if [ "$TOOL" = "opencode" ]; then
  for codex_root in "$PREFIX/.agents/skills/sdd-one" "$HOME/.agents/skills/sdd-one"; do
    if [ -d "$codex_root" ]; then
      warn "a Codex install of sdd-one exists at $codex_root — OpenCode reads .agents/skills too, so it will list each skill twice (specify AND sdd-one-specify); remove it with 'install.sh codex --uninstall' if you don't use Codex here"
    fi
  done
elif [ "$TOOL" = "codex" ]; then
  for oc_skills in "$PREFIX/.opencode/skills/sdd-one" "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills/sdd-one"; do
    if [ -d "$oc_skills" ]; then
      warn "an OpenCode install of sdd-one exists at $oc_skills — OpenCode also reads the .agents/skills this Codex install writes, so it will list each skill twice"
    fi
  done
fi

# Copilot reads .agents/skills and .claude/skills too, and a Copilot CLI plugin install lists the
# same skills as sdd-one:<name>. Any second copy shows every skill twice — warn, don't block.
if [ "$TOOL" = "copilot" ]; then
  for dup in "$PREFIX/.agents/skills/sdd-one" "$HOME/.agents/skills/sdd-one"; do
    if [ -d "$dup" ]; then
      warn "a Codex install of sdd-one exists at $dup — Copilot reads .agents/skills too, so it will list each skill twice; remove it with 'install.sh codex --uninstall' if you don't use Codex here"
    fi
  done
  if ls -d "$HOME"/.copilot/installed-plugins/*/sdd-one >/dev/null 2>&1; then
    warn "the sdd-one plugin is installed in Copilot CLI (~/.copilot/installed-plugins) — this file install adds a second copy of every skill; pick one route (the plugin gives /sdd-one:<skill>, this gives /sdd-one-<skill>)"
  fi
elif [ "$TOOL" = "codex" ] && [ -d "$PREFIX/.github/skills/sdd-one-shared" ]; then
  warn "a Copilot install of sdd-one exists at $PREFIX/.github/skills — Copilot also reads the .agents/skills this Codex install writes, so it will list each skill twice"
fi

# --- copy the subtree verbatim: <skills-root>/sdd-one/{skills,agents} ------------------------
n_skills=0
COPILOT_LINKS=()   # sed -E expressions that retarget relative links to the renamed folders / agent files
if [ "$TOOL" = "copilot" ]; then
  # Copilot IDEs (VS Code, Visual Studio, IntelliJ) want the Agent Skills layout: each skill is a
  # DIRECT child of skills/ and its `name:` equals its folder name (lowercase, hyphens, no
  # namespace). So every folder becomes sdd-one-<name> — like OpenCode — and the shared docs
  # folder becomes sdd-one-shared. Relative links keep their `../` depth; only the folder names
  # inside them change, and links to an agent doc now point at the generated agent file.
  mkdir -p "$SKILLS_ROOT"
  for src_dir in "$SRC"/skills/*/; do
    base="$(basename "$src_dir")"
    if [ -f "$src_dir/SKILL.md" ]; then
      new="sdd-one-$base"; n_skills=$((n_skills + 1))
    elif [ "$base" = "_shared" ]; then
      new="sdd-one-shared"
    else
      continue
    fi
    cp -R "${src_dir%/}" "$SKILLS_ROOT/$new"
    # the trailing `/` keeps `design/` from matching `design-system/`
    COPILOT_LINKS+=(-e "s#((\\.\\./)+|skills/)${base}/#\\1${new}/#g")
  done
  for agent_md in "$SRC"/agents/*.md; do
    n="$(basename "$agent_md" .md)"
    COPILOT_LINKS+=(-e "s#((\\.\\./)+)agents/${n}\\.md#\\1agents/sdd-one-${n}.agent.md#g")
  done
  # list first, then rewrite — a find still walking the tree would pick up the .tmp files
  copilot_files="$(find "$SKILLS_ROOT"/sdd-one-* -type f)"
  while IFS= read -r f; do
    sed -E "${COPILOT_LINKS[@]}" "$f" > "$f.tmp"
    mv "$f.tmp" "$f"
  done <<< "$copilot_files"
  for skill_md in "$SKILLS_ROOT"/sdd-one-*/SKILL.md; do
    id="$(basename "$(dirname "$skill_md")")"
    tmp="${skill_md}.tmp"
    sed "s/^name: ${id#sdd-one-}\$/name: ${id}/" "$skill_md" > "$tmp"
    grep -q "^name: ${id}\$" "$tmp" \
      || die "rename failed for $skill_md (expected the exact line 'name: ${id#sdd-one-}')"
    mv "$tmp" "$skill_md"
  done
else
  mkdir -p "$SKILLS_ROOT/sdd-one"
  cp -R "$SRC/skills" "$SKILLS_ROOT/sdd-one/skills"
  cp -R "$SRC/agents" "$SKILLS_ROOT/sdd-one/agents"
fi

# --- rename pass: frontmatter `name: <base>` → `name: sdd-one-<base>` ------------------------
# The repo validator guarantees the exact line `name: <dirname>` AND that every skill dir name
# matches [a-z0-9-]+ (no BRE metacharacters), so interpolating $base into the sed pattern is
# safe on both GNU and BSD sed. A new skill with ./_+ etc. in its dir name would break this —
# the validator rejects it first.
if [ "$TOOL" != "copilot" ]; then
for skill_md in "$SKILLS_ROOT"/sdd-one/skills/*/SKILL.md; do
  base="$(basename "$(dirname "$skill_md")")"
  tmp="${skill_md}.tmp"
  sed "s/^name: ${base}\$/name: sdd-one-${base}/" "$skill_md" > "$tmp"
  grep -q "^name: sdd-one-${base}\$" "$tmp" \
    || die "rename failed for $skill_md (expected the exact line 'name: ${base}')"
  mv "$tmp" "$skill_md"
  n_skills=$((n_skills + 1))
done
fi

# --- OpenCode: the skill ID is the DIRECTORY name ------------------------------------------
# OpenCode ignores `name:` for the ID (it is only a display label) and takes the skill's own
# directory — .opencode/skills/sdd-one/skills/specify/ registers as `specify`, which would
# shadow or be shadowed by any other skill named specify/review/design/api. So rename each
# skill dir to sdd-one-<base> and rewrite every relative link INTO a skill dir to match:
#   ](../config/…)  ](../../implement/…)  `skills/implement/…`  →  sdd-one-<base>/
# `_shared/` and `agents/` keep their names, so links into them need no change. The trailing
# `/` in the pattern keeps `design/` from matching `design-system/`. Every file in the subtree is
# text (md + one yaml); CI re-checks that no relative link breaks after the rewrite.
if [ "$TOOL" = "opencode" ]; then
  link_expr=()
  for skill_dir in "$SKILLS_ROOT"/sdd-one/skills/*/; do
    base="$(basename "$skill_dir")"
    [ -f "$skill_dir/SKILL.md" ] || continue   # _shared/ is not a skill
    mv "$SKILLS_ROOT/sdd-one/skills/$base" "$SKILLS_ROOT/sdd-one/skills/sdd-one-$base"
    link_expr+=(-e "s#((\\.\\./)+|skills/)${base}/#\\1sdd-one-${base}/#g")
  done
  # list first, then rewrite — a find still walking the tree would pick up the .tmp files
  subtree_files="$(find "$SKILLS_ROOT/sdd-one" -type f)"
  while IFS= read -r f; do
    sed -E "${link_expr[@]}" "$f" > "$f.tmp"
    mv "$f.tmp" "$f"
  done <<< "$subtree_files"
fi

# --- functional agents per tool -----------------------------------------------------------
# (the verbatim copies under sdd-one/agents/ stay as documentation the skills cross-link)
mkdir -p "$AGENTS_DIR"
n_agents=0
n_commands=0

if [ "$TOOL" = "cursor" ]; then
  for agent_md in "$SRC"/agents/*.md; do
    n="$(basename "$agent_md" .md)"
    out="$AGENTS_DIR/sdd-one-${n}.md"
    # rewrite two frontmatter lines only: the name (prefix) and the model (host-agnostic)
    sed -e "1,/^---\$/ s/^name: ${n}\$/name: sdd-one-${n}/" \
        -e "1,/^---\$/ s/^model: .*/model: inherit/" \
        "$agent_md" > "$out"
    grep -q "^name: sdd-one-${n}\$" "$out" \
      || die "agent rewrite failed for $agent_md (expected the exact line 'name: ${n}')"
    n_agents=$((n_agents + 1))
  done
elif [ "$TOOL" = "copilot" ]; then
  # <agents>/sdd-one-<name>.agent.md — the .agent.md suffix is the form every Copilot surface
  # reads (the CLI also takes a plain .md, the IDE plugins may not). Frontmatter only: prefix the
  # name, and drop what Copilot has no field for or would resolve differently — `model:` (a
  # pinned tier alias may not exist for the user's plan; unset = inherit the session's model),
  # `effort:` and `color:` (Copilot ignores unknown fields with a warning). `tools:` stays: the
  # Claude names (Read, Grep, Glob, Bash, Write, Edit, WebSearch, WebFetch) are Copilot aliases.
  for agent_md in "$SRC"/agents/*.md; do
    n="$(basename "$agent_md" .md)"
    out="$AGENTS_DIR/sdd-one-${n}.agent.md"
    sed -e "1,/^---\$/ s/^name: ${n}\$/name: sdd-one-${n}/" \
        -e "1,/^---\$/ {/^model: /d;/^effort: /d;/^color: /d;}" \
        "$agent_md" | sed -E "${COPILOT_LINKS[@]}" > "$out"
    grep -q "^name: sdd-one-${n}\$" "$out" \
      || die "agent rewrite failed for $agent_md (expected the exact line 'name: ${n}')"
    n_agents=$((n_agents + 1))
  done
elif [ "$TOOL" = "opencode" ]; then
  # .opencode/agents/sdd-one-<name>.md (mode: subagent) + .opencode/commands/sdd-one-<skill>.md.
  # Agents are generated from the INSTALLED copy, so their bodies carry the rewritten skill paths.
  # No `model:` — an OpenCode subagent without one inherits the session's model, and a pinned
  # anthropic/… id would break every user on another provider. Claude `tools:` → OpenCode
  # `permissions`: each capability the agent lacks becomes an explicit deny on top of the
  # host's defaults; `subagent` and `question` are always denied — a clean-context helper
  # returns a report, it neither fans out further nor talks to the user (same as Claude Code).
  mkdir -p "$COMMANDS_DIR"
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$SKILLS_ROOT/sdd-one/agents" "$AGENTS_DIR" "$SKILLS_ROOT/sdd-one/skills" "$COMMANDS_DIR" <<'PYEOF'
import functools
import json
import re
import sys
from pathlib import Path

dumps = functools.partial(json.dumps, ensure_ascii=False)  # a JSON string is valid YAML
agents_src, agents_dst, skills_src, commands_dst = map(Path, sys.argv[1:5])


def frontmatter(md):
    """Scalar keys + the folded `description: >` block (no yaml module in stdlib)."""
    text = md.read_text()
    if not text.startswith("---"):
        sys.exit(f"{md}: no frontmatter")
    end = text.find("\n---", 3)
    block, body = text[3:end].strip("\n"), text[end + 4 :].lstrip("\n")
    fm, desc_lines, in_desc = {}, [], False
    for line in block.splitlines():
        if in_desc:
            if line.startswith((" ", "\t")):
                desc_lines.append(line.strip())
                continue
            in_desc = False
        if ":" in line and not line.startswith((" ", "\t")):
            key, _, val = line.partition(":")
            key, val = key.strip(), val.strip()
            if key == "description" and val in (">", "|", ">-", "|-"):
                in_desc = True
            else:
                fm[key] = val
    fm["description"] = fm.get("description") or " ".join(desc_lines)
    return fm, body


# Claude tool → the OpenCode permission action it needs; a missing tool → `deny`.
CAPABILITIES = [("edit", ("Write", "Edit")), ("shell", ("Bash",)),
                ("webfetch", ("WebFetch",)), ("websearch", ("WebSearch",))]

for md in sorted(agents_src.glob("*.md")):
    fm, body = frontmatter(md)
    tools = {t.strip() for t in fm.get("tools", "").split(",")}
    denied = [action for action, needs in CAPABILITIES if not tools & set(needs)]
    denied += ["subagent", "question"]
    perms = "".join(f'  - action: {a}\n    resource: "*"\n    effect: deny\n' for a in denied)
    name = "sdd-one-" + fm["name"]
    out = (f"---\ndescription: {dumps(fm['description'])}\nmode: subagent\n"
           f"permissions:\n{perms}---\n\n{body}")
    (agents_dst / f"{name}.md").write_text(out if out.endswith("\n") else out + "\n")
    print(f"  agent {name}.md")

# One command per skill: OpenCode skills are model-invoked (`skill` tool) or @-mentioned, never
# slash commands, so /sdd-one-<skill> <args> is the bridge to the Claude `/sdd-one:<skill>` form.
for skill_md in sorted(skills_src.glob("sdd-one-*/SKILL.md")):
    skill_id = skill_md.parent.name
    fm, _ = frontmatter(skill_md)
    # palette label: the description's first clause, kept short
    summary = re.split(r" — |\. ", fm["description"], maxsplit=1)[0].rstrip(".")
    if len(summary) > 100:
        summary = summary[:97].rstrip() + "…"
    (commands_dst / f"{skill_id}.md").write_text(
        f"---\ndescription: {dumps('sdd-one · ' + summary)}\n---\n\n"
        f"Load the `{skill_id}` skill with the `skill` tool, then follow its instructions for this run.\n\n"
        "Arguments (usually the feature slug; may be empty): $ARGUMENTS\n"
    )
PYEOF
    n_agents="$(find "$AGENTS_DIR" -name 'sdd-one-*.md' | wc -l | tr -dc '0-9')"
  else
    warn "python3 not found — skipping OpenCode custom agents; skills install anyway and agent dispatch degrades to inline (see sdd-one/skills/_shared/agent-roster.md)"
    # commands need no parsing — write them with a generic palette label
    for skill_dir in "$SKILLS_ROOT"/sdd-one/skills/sdd-one-*/; do
      skill_id="$(basename "$skill_dir")"
      # shellcheck disable=SC2016  # the backticks and $ARGUMENTS are literal command text
      printf -- '---\ndescription: "sdd-one · %s stage"\n---\n\nLoad the `%s` skill with the `skill` tool, then follow its instructions for this run.\n\nArguments (usually the feature slug; may be empty): $ARGUMENTS\n' \
        "${skill_id#sdd-one-}" "$skill_id" > "$COMMANDS_DIR/${skill_id}.md"
    done
  fi
  n_commands="$(find "$COMMANDS_DIR" -name 'sdd-one-*.md' | wc -l | tr -dc '0-9')"
else # codex: generate .codex/agents/sdd-one-<name>.toml (needs python3 — folded YAML description)
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$SRC/agents" "$AGENTS_DIR" <<'PYEOF'
import functools
import json
import sys
from pathlib import Path

dumps = functools.partial(json.dumps, ensure_ascii=False)
src, dst = Path(sys.argv[1]), Path(sys.argv[2])
for md in sorted(src.glob("*.md")):
    text = md.read_text()
    if not text.startswith("---"):
        sys.exit(f"{md}: no frontmatter")
    end = text.find("\n---", 3)
    block = text[3:end].strip("\n")
    body = text[end + 4 :].lstrip("\n")

    # parse the scalar keys + the folded `description: >` block (no yaml module in stdlib)
    fm, desc_lines, in_desc = {}, [], False
    for line in block.splitlines():
        if in_desc:
            if line.startswith((" ", "\t")):
                desc_lines.append(line.strip())
                continue
            in_desc = False
        if ":" in line and not line.startswith((" ", "\t")):
            key, _, val = line.partition(":")
            key, val = key.strip(), val.strip()
            if key == "description" and val in (">", "|", ">-", "|-"):
                in_desc = True
            else:
                fm[key] = val

    desc = fm.get("description") or " ".join(desc_lines)
    name = "sdd-one-" + fm["name"]
    tools = fm.get("tools", "")
    writes = any(t.strip() in ("Write", "Edit") for t in tools.split(","))
    sandbox = "workspace-write" if writes else "read-only"

    if not body.endswith("\n"):
        body += "\n"
    if "'''" in body:  # can't hold a TOML literal multi-line string — escape via JSON form
        instructions = "developer_instructions = " + dumps(body)
    else:
        instructions = "developer_instructions = '''\n" + body + "'''"

    toml = (
        f"name = {dumps(name)}\n"
        f"description = {dumps(desc)}\n"
        f"sandbox_mode = {dumps(sandbox)}\n"
        f"{instructions}\n"
    )
    (dst / f"{name}.toml").write_text(toml)
    print(f"  agent {name}.toml")
PYEOF
    n_agents="$(find "$AGENTS_DIR" -name 'sdd-one-*.toml' | wc -l | tr -dc '0-9')"
  else
    warn "python3 not found — skipping Codex custom agents; skills install anyway and agent dispatch degrades to inline (see sdd-one/skills/_shared/agent-roster.md)"
  fi
fi

# --- summary -------------------------------------------------------------------------------
INSTALL_DONE=1

# --- project settings file -----------------------------------------------------------------
# Codex CLI and Cursor install into the PROJECT directory, so the installer is standing in the
# repo the pipeline will run against — it can put .claude/sdd-one.local.md there and be done, which
# is what makes the settings deterministic without a host hook (Claude Code has no
# "plugin installed" event, SessionStart would fire in every repo, and Codex has no hooks at all;
# the six creating skills cover the Claude path in pure markdown).
# Skipped for --global: $HOME is not a project, and a settings file there configures nothing.
# Never overwrites an existing file, and --uninstall never removes it (it is the user's config).
SETTINGS_NOTE=""
if [ "$PREFIX" != "$HOME" ]; then
  settings_file="$PREFIX/.claude/sdd-one.local.md"
  canon="$SRC/skills/_shared/settings-file.md"
  if [ -f "$settings_file" ]; then
    SETTINGS_NOTE="kept (already present)"
  elif [ -f "$canon" ]; then
    # Extract the two canonical pieces from _shared/settings-file.md — never a second copy of
    # the template in this script, which would drift the moment a key is added.
    fm="$(awk '/^## The documented frontmatter/{f=1} f&&/^```yaml$/{y=1;next} y&&/^```$/{exit} y' "$canon")"
    body="$(awk '/^## What each key does$/{f=1;print;next} f&&/^## /{exit} f' "$canon")"
    # The installer knows the host with certainty ($TOOL) — a stronger signal than anything
    # config's detection can infer — so it writes the host-correct values straight away instead
    # of leaving Claude defaults for config to clamp on the first run. TeamCreate and Workflow
    # are Claude Code-only (skills/_shared/tool-adapters.md).
    fm="$(printf '%s\n' "$fm" | sed \
      -e "s|^team_mode: .*|team_mode: false           # set by install.sh ($TOOL): TeamCreate is Claude Code-only|" \
      -e "s|^workflow_mode: .*|workflow_mode: off         # set by install.sh ($TOOL): Workflow is Claude Code-only|" \
      -e "s|^max_parallel_agents: .*|max_parallel_agents: 1     # set by install.sh ($TOOL): no parallel host mechanism|")"
    if [ -n "$fm" ] && [ -n "$body" ] && mkdir -p "$PREFIX/.claude" 2>/dev/null; then
      {
        printf -- '---\n%s\n---\n\n' "$fm"
        # shellcheck disable=SC2016  # `$sdd-one-config` is literal prose, not an expansion
        printf '# SDD settings\n\nPer-project, per-developer, gitignored. Run `sdd-one-config` (Cursor) / `$sdd-one-config` (Codex) /\n`/sdd-one-config` (OpenCode, Copilot) to change a value — it patches keys in place and keeps your comments.\n\n'
        printf '%s\n' "$body"
      } > "$settings_file" && SETTINGS_NOTE="created with documented defaults, ${TOOL}-clamped parallelism"
    fi
  fi
  if [ -z "$SETTINGS_NOTE" ]; then
    warn "could not write $settings_file (template missing or unwritable) — the skills create it on their first run instead"
  fi
  # .gitignore: both entries are per-developer and must never be committed.
  if [ -n "$SETTINGS_NOTE" ]; then
    gitignore="$PREFIX/.gitignore"
    touch "$gitignore" 2>/dev/null || true
    if [ -w "$gitignore" ]; then
      grep -qxF '.claude/*.local.md' "$gitignore" || printf '%s\n' '.claude/*.local.md' >> "$gitignore"
      grep -qxF '.worktrees/'        "$gitignore" || printf '%s\n' '.worktrees/'        >> "$gitignore"
    fi
  fi
fi

log ""
log "installed sdd-one ($TOOL):"
if [ "$TOOL" = "copilot" ]; then
  log "  skills  → $SKILLS_ROOT/sdd-one-*  (${n_skills} skills, one folder each)"
else
  log "  skills  → $SKILLS_ROOT/sdd-one  (${n_skills} skills)"
fi
if [ "$n_agents" -gt 0 ]; then
  log "  agents  → $AGENTS_DIR  (${n_agents} agents, sdd-one-* prefixed)"
fi
case "$TOOL" in
  copilot)
    log "  invoke  → type /sdd-one-… in Copilot chat, e.g. /sdd-one-specify <slug>  (fresh context: a new chat / /new)"
    log "  restart → restart the IDE (or start a new Copilot chat) so it re-reads the skills"
    ;;
  codex)  log "  invoke  → type \$sdd-one-… in codex, e.g. \$sdd-one-specify <slug>" ;;
  cursor) log "  invoke  → type / in the chat and pick sdd-one-…, e.g. sdd-one-specify" ;;
  opencode)
    log "  commands→ $COMMANDS_DIR  (${n_commands} commands)"
    log "  invoke  → type /sdd-one-… in opencode, e.g. /sdd-one-specify <slug>  (fresh context: /new)"
    ;;
esac
if [ -n "$SETTINGS_NOTE" ]; then
  log "  config  → $PREFIX/.claude/sdd-one.local.md  (${SETTINGS_NOTE})"
fi
if [ "$TOOL" = "copilot" ]; then
  log "  mapping → $SKILLS_ROOT/sdd-one-shared/tool-adapters.md"
else
  log "  mapping → $SKILLS_ROOT/sdd-one/skills/_shared/tool-adapters.md"
fi
log "  remove  → re-run with --uninstall (re-running install is also safe: it cleans first)"
