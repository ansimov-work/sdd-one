#!/usr/bin/env bash
# Builds the GitHub Copilot bundle: skills/ (one sdd-one-<name> folder each, plus sdd-one-shared) +
# agents/ exactly as `install.sh copilot` lays them out under <project>/.github (project) or ~/.copilot (global) — the same two folder names in
# both. install.cmd (Windows, cmd.exe only) downloads this zip and copies it; it cannot rewrite
# text, so the rewriting (skill names, agent frontmatter) is done here, once, by install.sh.
#
# Usage: scripts/build_copilot_bundle.sh [OUT.zip]     (default: dist/sdd-one-copilot.zip)
# Needs: bash, and `zip` or python3. The release workflow attaches the result to every v* tag.

set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
OUT=${1:-"$ROOT/dist/sdd-one-copilot.zip"}
case "$OUT" in /*) ;; *) OUT="$PWD/$OUT" ;; esac

STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

# HOME is isolated so the installer's collision checks cannot read the real one
HOME="$STAGE/home" "$ROOT/install.sh" copilot --src "$ROOT" --prefix "$STAGE/proj" >/dev/null
BUNDLE="$STAGE/proj/.github"
test -f "$BUNDLE/skills/sdd-one-specify/SKILL.md" || { echo "FAIL: bundle has no skills" >&2; exit 1; }
test -n "$(ls "$BUNDLE"/agents/sdd-one-*.agent.md 2>/dev/null)" || { echo "FAIL: bundle has no agents" >&2; exit 1; }

mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"
if command -v zip >/dev/null 2>&1; then
  (cd "$BUNDLE" && zip -qr "$OUT" skills agents)
elif command -v python3 >/dev/null 2>&1; then
  (cd "$BUNDLE" && python3 -m zipfile -c "$OUT" skills agents)
else
  echo "FAIL: need zip or python3" >&2; exit 1
fi
echo "built $OUT ($(wc -c < "$OUT" | tr -dc '0-9') bytes)"
