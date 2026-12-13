#!/usr/bin/env bash
# Checks that GitHub Copilot CLI installs this repo as a plugin and discovers every skill.
#
# Copilot CLI reads .claude-plugin/plugin.json and .claude-plugin/marketplace.json, so there is
# no Copilot-specific manifest: this script is the guard that the shared manifests keep working
# for it. It drives the real `copilot` binary against a throw-away HOME, needs no login and
# never starts a model session, so no repo content leaves the machine.
#
# Usage: scripts/check_copilot_plugin.sh        (needs `copilot` and python3 on PATH)

set -euo pipefail

die() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }

command -v copilot >/dev/null || die "copilot not on PATH (brew install --cask copilot-cli | npm i -g @github/copilot)"
command -v python3 >/dev/null || die "python3 not on PATH"

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# isolate from the real ~/.copilot (config, installed plugins, marketplaces, caches)
export HOME="$WORK/home"
mkdir -p "$HOME"
unset COPILOT_HOME COPILOT_GITHUB_TOKEN GH_TOKEN GITHUB_TOKEN
cd "$WORK"

n_skills=$(find "$ROOT/skills" -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l | tr -dc '0-9')
version=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["version"])' "$ROOT/.claude-plugin/plugin.json")
test "$n_skills" -ge 16 || die "found only $n_skills skills in the source tree"

echo "== marketplace add + plugin install (local source)"
copilot plugin marketplace add "$ROOT" >/dev/null
out=$(copilot plugin install sdd-one@sdd-one 2>&1)
echo "$out"
grep -q "Installed $n_skills skills" <<<"$out" \
  || die "install did not report $n_skills skills"

echo "== plugin list / skill list (JSON)"
copilot plugin list --json > "$WORK/plugins.json"
copilot skill list --json > "$WORK/skills.json"
python3 - "$WORK/plugins.json" "$WORK/skills.json" "$ROOT/skills" "$version" <<'EOF'
import json, sys
from pathlib import Path
plugins = json.load(open(sys.argv[1]))
skills = json.load(open(sys.argv[2]))
src = Path(sys.argv[3])
version = sys.argv[4]

mine = [p for p in plugins if p["name"] == "sdd-one"]
assert len(mine) == 1, plugins
assert mine[0]["enabled"] and mine[0]["version"] == version, mine[0]

want = {d.name for d in src.iterdir() if (d / "SKILL.md").exists()}
got = {s["name"] for s in skills if s.get("source") == "plugin"}
assert got == want, ("missing", sorted(want - got), "unexpected", sorted(got - want))
assert all(s["enabled"] for s in skills if s.get("source") == "plugin")
print(f"plugin sdd-one v{version}: {len(got)} skills discovered, all enabled")
EOF

echo "== uninstall leaves no plugin skills behind"
copilot plugin uninstall sdd-one >/dev/null
left=$(copilot skill list --json | python3 -c 'import json,sys; print(sum(1 for s in json.load(sys.stdin) if s.get("source")=="plugin"))')
test "$left" -eq 0 || die "$left plugin skills remain after uninstall"

echo "OK: Copilot CLI installs sdd-one and discovers $n_skills skills"
