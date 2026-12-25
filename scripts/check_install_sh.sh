#!/usr/bin/env bash
# CI + local check of what install.sh may touch: it deletes and overwrites only the files it
# installed itself (they are named in sdd-one-install.txt), and a failed run changes nothing.
# scripts/check_install_cmd.cmd checks the same rules for install.cmd.
#
# Usage: scripts/check_install_sh.sh

set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
export HOME="$WORK/home"   # the collision warnings must not read the real one
unset XDG_CONFIG_HOME
mkdir -p "$HOME"

FAILED=0
ok()   { printf 'ok   %s\n' "$*"; }
fail() { printf 'FAIL %s\n' "$*" >&2; FAILED=1; }
# expect <what> <command…>: the command must succeed; reject: it must fail
expect() { local what="$1"; shift; if "$@"; then ok "$what"; else fail "$what"; fi; }
reject() { local what="$1"; shift; if "$@"; then fail "$what"; else ok "$what"; fi; }

LOG="$WORK/log"
run() { "$ROOT/install.sh" "$@" >"$LOG" 2>&1; }
# every file, link and folder with the content of the files, to compare two states
snapshot() { (cd "$1" && find . | LC_ALL=C sort && find . -type f -exec cksum {} + | LC_ALL=C sort -k 3); }
same() { [ "$(snapshot "$1")" = "$2" ]; }

# a source with one more skill, to see a dropped skill disappear on update
mkdir "$WORK/more" "$WORK/broken"
cp -R "$ROOT/skills" "$ROOT/agents" "$WORK/more/"
cp -R "$WORK/more/skills/design" "$WORK/more/skills/dropped"
sed 's/^name: design$/name: dropped/' "$ROOT/skills/design/SKILL.md" > "$WORK/more/skills/dropped/SKILL.md"
# a source that fails half-way: the rename pass does not find the expected name
cp -R "$ROOT/skills" "$ROOT/agents" "$WORK/broken/"
sed 's/^name: design$/name: broken-on-purpose/' "$ROOT/skills/design/SKILL.md" > "$WORK/broken/skills/design/SKILL.md"

for tool in codex cursor opencode copilot; do
  p="$WORK/$tool dir"   # a space in the path, on purpose
  case "$tool" in
    codex)    base="$p";           skills=.agents/skills; agents=.codex/agents;  list="$p/.codex" ;;
    cursor)   base="$p";           skills=.cursor/skills; agents=.cursor/agents; list="$p/.cursor" ;;
    opencode) base="$p/.opencode"; skills=skills;         agents=agents;         list="$base" ;;
    copilot)  base="$p/.github";   skills=skills;         agents=agents;         list="$base" ;;
  esac
  list="$list/sdd-one-install.txt"
  case "$tool" in
    codex)    own=sdd-one/skills/specify;         dropped=sdd-one/skills/dropped;         ext=toml ;;
    cursor)   own=sdd-one/skills/specify;         dropped=sdd-one/skills/dropped;         ext=md ;;
    opencode) own=sdd-one/skills/sdd-one-specify; dropped=sdd-one/skills/sdd-one-dropped; ext=md ;;
    copilot)  own=sdd-one-specify;                dropped=sdd-one-dropped;                ext=agent.md ;;
  esac
  S="$base/$skills"; A="$base/$agents"

  # --- a failed first install leaves nothing
  mkdir -p "$p"
  before=$(snapshot "$p")
  reject "$tool: a broken source is refused" run "$tool" --src "$WORK/broken" --prefix "$p"
  expect "$tool: a failed first install leaves nothing behind" same "$p" "$before"

  if [ "$(id -u)" != 0 ]; then
    mkdir -p "$A"; chmod a-w "$A"
    reject "$tool: a first install that cannot write is reported" run "$tool" --src "$ROOT" --prefix "$p"
    chmod u+w "$A"
    expect "$tool: … and taken back" test -z "$(find "$p" -type f)"
  fi

  # --- other people's files, with names that start like ours
  mkdir -p "$S/sdd-one-mine" "$A"
  echo mine > "$S/sdd-one-mine/SKILL.md"
  echo mine > "$A/sdd-one-mine.$ext"
  foreign=("$S/sdd-one-mine/SKILL.md" "$A/sdd-one-mine.$ext")
  if [ "$tool" = opencode ]; then
    mkdir -p "$base/commands"; echo mine > "$base/commands/sdd-one-mine.md"
    foreign+=("$base/commands/sdd-one-mine.md")
  fi
  others_alive() { local f; for f in "${foreign[@]}"; do [ "$(cat "$f" 2>/dev/null)" = mine ] || return 1; done; }

  expect "$tool: installs" run "$tool" --src "$WORK/more" --prefix "$p"
  expect "$tool: first install keeps other people's files" others_alive
  expect "$tool: writes the file list" test -f "$list"
  listed_exist() {
    local f n=0
    while IFS= read -r f; do
      case "$f" in ''|'#'*) continue ;; esac
      n=$((n + 1)); [ -f "$base/$f" ] || return 1
    done < "$list"
    [ "$n" -gt 100 ]
  } 2>/dev/null
  expect "$tool: every listed file exists" listed_exist
  expect "$tool: the summary does not count foreign agents" \
    grep -q "($(find "$ROOT/agents" -name '*.md' | wc -l | tr -dc 0-9) agents" "$LOG"

  # --- update: a file added inside our folder stays, a dropped skill goes
  echo mine > "$S/$own/my-notes.md"; foreign+=("$S/$own/my-notes.md")
  expect "$tool: the extra skill is there before the update" test -f "$S/$dropped/SKILL.md"
  expect "$tool: updates" run "$tool" --src "$ROOT" --prefix "$p"
  expect "$tool: update keeps other people's files" others_alive
  reject "$tool: update removes a skill that was dropped" test -e "$S/$dropped"

  # --- a failed update changes nothing
  before=$(snapshot "$p")
  reject "$tool: an update from a broken source fails" run "$tool" --src "$WORK/broken" --prefix "$p"
  expect "$tool: a failed update keeps the working install" same "$p" "$before"
  reject "$tool: an update from a missing source fails" run "$tool" --src "$WORK/nope" --prefix "$p"
  expect "$tool: a missing source keeps the working install" same "$p" "$before"

  # --- a list is only a text file in the project: it must not reach outside our folders
  echo keep > "$WORK/victim"; echo keep > "$p/victim"; echo keep > "$base/victim"
  mkdir -p "$WORK/elsewhere"; echo keep > "$WORK/elsewhere/victim"
  ln -s "$WORK/elsewhere" "$S/link"
  printf '%s\n' "$WORK/victim" ../victim ../../victim victim "$skills/../victim" "$skills/../../victim" \
    "$skills/link/victim" "$skills" "$skills/" . '' >> "$list"
  # Windows writes CRLF
  sed "s/\$/$(printf '\r')/" "$list" > "$WORK/crlf" && cat "$WORK/crlf" > "$list"
  expect "$tool: uninstalls" run "$tool" --prefix "$p" --uninstall
  victims_alive() { cat "$WORK/victim" "$p/victim" "$base/victim" "$WORK/elsewhere/victim" >/dev/null 2>&1; }
  expect "$tool: a tampered list deletes nothing outside our folders" victims_alive
  expect "$tool: uninstall keeps other people's files" others_alive
  ours_gone() {
    local left
    left=$(find "$p" -type f ! -name victim ! -name '*mine*' ! -name my-notes.md ! -path '*/sdd-one-mine/*' \
      ! -name .gitignore ! -name sdd-one.local.md)
    [ -z "$left" ] || { printf '%s\n' "$left" | head -5 >&2; return 1; }
  }
  expect "$tool: uninstall removes every file of ours" ours_gone
  rm -rf "$p"

  # --- a file we would have to overwrite, but did not install
  # (critic / design, not specify / reviewer: those two mark an install from before the list)
  if [ "$tool" = copilot ]; then clash="$S/sdd-one-design/SKILL.md"; else clash="$A/sdd-one-critic.$ext"; fi
  mkdir -p "$(dirname "$clash")"; echo mine > "$clash"
  before=$(snapshot "$p")
  reject "$tool: refuses to overwrite a foreign file" run "$tool" --src "$ROOT" --prefix "$p"
  expect "$tool: names the foreign file" grep -qF "$clash" "$LOG"
  expect "$tool: a refused install changes nothing" same "$p" "$before"
  rm -rf "$p"

  # --- an install from before the list existed: cleaned once by the old prefix
  expect "$tool: installs again" run "$tool" --src "$WORK/more" --prefix "$p"
  rm -f "$list"
  expect "$tool: updates an install without a list" run "$tool" --src "$ROOT" --prefix "$p"
  reject "$tool: … and removes its dropped skill" test -e "$S/$dropped"
  expect "$tool: … and writes the list" test -f "$list"
  mv "$list" "$WORK/list"; echo keep > "$WORK/victim"; ln -s "$WORK/victim" "$list"
  run "$tool" --src "$ROOT" --prefix "$p" || true
  expect "$tool: does not write the list through a symlink" grep -qx keep "$WORK/victim"
  rm -f "$list"; mv "$WORK/list" "$list"

  # --- a copy that fails half-way (no write permission on the agents folder; root ignores it)
  if [ "$(id -u)" != 0 ]; then
    chmod a-w "$A"
    reject "$tool: an interrupted update is reported" run "$tool" --src "$ROOT" --prefix "$p"
    chmod u+w "$A"
    expect "$tool: … keeps its list" test -s "$list"
    expect "$tool: … and a re-run repairs it" run "$tool" --src "$ROOT" --prefix "$p"
    expect "$tool: … completely" listed_exist
  fi

  rm -f "$list"
  expect "$tool: uninstalls an install without a list" run "$tool" --prefix "$p" --uninstall
  expect "$tool: … completely" ours_gone
  expect "$tool: a second uninstall is harmless" run "$tool" --prefix "$p" --uninstall
done

# --- user-level installs: the two tools whose folders differ from a project install
expect "copilot --global installs" run copilot --global --src "$ROOT"
expect "copilot --global writes its list" test -f "$HOME/.copilot/sdd-one-install.txt"
expect "copilot --global uninstalls" run copilot --global --uninstall
reject "copilot --global uninstall is complete" test -e "$HOME/.copilot/skills/sdd-one-specify"
expect "opencode --global installs" run opencode --global --src "$ROOT"
expect "opencode --global writes its list" test -f "$HOME/.config/opencode/sdd-one-install.txt"
expect "opencode --global uninstalls" run opencode --global --uninstall
reject "opencode --global uninstall is complete" test -e "$HOME/.config/opencode/skills/sdd-one"

[ "$FAILED" = 0 ] || { echo "FAIL: install.sh touched files it does not own, see above" >&2; exit 1; }
echo "OK: install.sh changes only its own files"
