#!/usr/bin/env bash
# SDD eval harness — on-demand, NOT CI (it invokes `claude` and costs tokens).
#
#   ./evals/run.sh                      # all scenarios
#   ./evals/run.sh design-gate-refusal  # one (or more) by name
#
# Env: SDD_EVAL_MODEL=<model>  SDD_EVAL_MAX_TURNS=<n, default 40>
set -euo pipefail

EVALS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$EVALS_DIR/.." && pwd)"   # the sdd-one plugin under test — loaded via --plugin-dir
MAX_TURNS="${SDD_EVAL_MAX_TURNS:-40}"
# NB: an EMPTY array + `set -u` breaks on macOS bash 3.2 — expand with the
# ${arr[@]+"${arr[@]}"} idiom everywhere.
MODEL_ARGS=()
[ -n "${SDD_EVAL_MODEL:-}" ] && MODEL_ARGS=(--model "$SDD_EVAL_MODEL")
# Runs and judge skip user settings, so the operator's own CLAUDE.md cannot change the outcome.
ISOLATION_ARGS=(--setting-sources "project,local")
# The run under test executes scripts it can rewrite, so its shell commands are sandboxed and may
# not retry outside the sandbox. The run refuses to start where no sandbox is available.
SANDBOX_SETTINGS='{"sandbox":{"enabled":true,"autoAllowBashIfSandboxed":false,"allowUnsandboxedCommands":false,"failIfUnavailable":true}}'

# shellcheck source=evals/lib/run-trace.sh
. "$EVALS_DIR/lib/run-trace.sh"

command -v claude >/dev/null 2>&1 || { echo "FATAL: claude CLI not found" >&2; exit 2; }
command -v jq >/dev/null 2>&1 || { echo "FATAL: jq not found" >&2; exit 2; }

run_scenario() {
  local name="$1"
  local dir="$EVALS_DIR/scenarios/$name"
  [ -d "$dir" ] || { echo "FATAL: no such scenario: $name" >&2; return 2; }

  local work meta
  work="$(mktemp -d "${TMPDIR:-/tmp}/sdd-one-eval-$name.XXXXXX")"
  meta="$(mktemp -d "${TMPDIR:-/tmp}/sdd-one-eval-$name-meta.XXXXXX")" # transcript + judge prompt live OUTSIDE the repo under test
  echo "== $name  (workdir: $work)"

  # 1. Fixture → git baseline. Optional `base` names a shared set under fixtures/work/,
  #    copied first so the scenario's own fixture/ can override it.
  local base_set=""
  if [ -f "$dir/base" ]; then
    read -r base_set < "$dir/base" || true
    [ -n "$base_set" ] && [ -d "$EVALS_DIR/fixtures/work/$base_set" ] ||
      { echo "FATAL: $name: no such fixture set: $base_set" >&2; return 2; }
    cp -R "$EVALS_DIR/fixtures/work/$base_set/." "$work/" || return 2
  fi
  if [ -z "$base_set" ] || [ -d "$dir/fixture" ]; then cp -R "$dir/fixture/." "$work/" || return 2; fi
  git -C "$work" init -q || return 2
  git -C "$work" add -A || return 2
  git -C "$work" -c user.email=eval@sdd -c user.name=sdd-one-eval commit -qm baseline || return 2
  # Optional prepare.sh: builds what copied files cannot hold (commits, a branch, computed hashes).
  # What it commits belongs to the fixture; what it leaves uncommitted is shown like the overlay below.
  if [ -f "$dir/prepare.sh" ]; then
    ( cd "$work" && EVALS_DIR="$EVALS_DIR" \
        GIT_AUTHOR_NAME=sdd-one-eval GIT_AUTHOR_EMAIL=eval@sdd \
        GIT_COMMITTER_NAME=sdd-one-eval GIT_COMMITTER_EMAIL=eval@sdd sh "$dir/prepare.sh" ) ||
      { echo "FATAL: $name: prepare.sh failed" >&2; return 2; }
  fi
  local base
  base="$(git -C "$work" rev-parse HEAD)" || return 2
  # Optional post-baseline/ overlay: copied after the commit and left uncommitted.
  # It is snapshotted so the judge can tell it apart from the run's own changes.
  local overlay=""
  if [ -d "$dir/post-baseline" ]; then cp -R "$dir/post-baseline/." "$work/" || return 2; fi
  if [ -d "$dir/post-baseline" ] || [ -f "$dir/prepare.sh" ]; then
    git -C "$work" add -A || return 2
    overlay="$(git -C "$work" diff --cached)" || return 2
    git -C "$work" reset -q || return 2
  fi

  # The run gets a throwaway copy of the plugin, so it cannot change this checkout.
  local plugin
  plugin="$(mktemp -d "${TMPDIR:-/tmp}/sdd-one-eval-$name-plugin.XXXXXX")" || return 2
  plugin="$(cd "$plugin" && pwd -P)" || return 2
  cp -R "$REPO_ROOT/.claude-plugin" "$REPO_ROOT/skills" "$REPO_ROOT/agents" "$REPO_ROOT/assets" "$plugin/" || return 2

  # 2. The run under test — headless; the prompt pins --depth=easy (a headless
  #    run cannot answer AskUserQuestion). --plugin-dir loads the sdd-one plugin
  #    from THIS checkout, so the eval exercises the working tree, not whatever
  #    version happens to be installed.
  # --allowedTools lets the run actually `git commit` in the throwaway workdir —
  # without it, acceptEdits blocks commits and commit-cadence rubrics go vacuous
  # (0 commits observed regardless of the skill's real cadence).
  local out="$meta/run.json" prompt run_rc=0
  # Optional `allowed-tools`: one extra pre-approved tool rule per line, e.g. the fixture's test command.
  local tools=("Bash(git:*)") tool
  if [ -f "$dir/allowed-tools" ]; then
    while read -r tool || [ -n "$tool" ]; do
      [ -z "$tool" ] || tools+=("$tool")
    done < "$dir/allowed-tools"
  fi
  # Optional `disallowed-tools`: one tool name per line that the run may not use.
  local denied=()
  if [ -f "$dir/disallowed-tools" ]; then
    while read -r tool || [ -n "$tool" ]; do
      [ -z "$tool" ] || denied+=("$tool")
    done < "$dir/disallowed-tools"
    [ "${#denied[@]}" -eq 0 ] || denied=(--disallowedTools "${denied[@]}")
  fi
  prompt="$(cat "$dir/prompt.txt")"
  # Direct agent contract evals need an unambiguous path to this checkout.
  prompt="${prompt//\{\{PLUGIN_ROOT\}\}/$plugin}"
  ( cd "$work" && claude -p "$prompt" \
      --plugin-dir "$plugin" --add-dir "$plugin" \
      --permission-mode acceptEdits --max-turns "$MAX_TURNS" \
      --settings "$SANDBOX_SETTINGS" \
      --allowedTools "${tools[@]}" ${denied[@]+"${denied[@]}"} \
      --output-format json "${ISOLATION_ARGS[@]}" ${MODEL_ARGS[@]+"${MODEL_ARGS[@]}"} > "$out" ) || run_rc=$?

  # --output-format json is an object in some CLI versions, an array of
  # messages (result last) in others — accept both.
  local extract='if type=="array" then (last.result // empty) else (.result // empty) end'
  # A judge must not award a pass to an errored run or inaccessible plugin instructions.
  if [ "$run_rc" -ne 0 ] || ! jq -e 'if type=="array" then last else . end | .is_error == false' "$out" >/dev/null 2>&1; then
    echo "== $name: FAIL (CLI run failed; inspect $out)"
    return 1
  fi
  if jq -e --arg root "$plugin/" 'if type=="array" then last else . end |
      any((.permission_denials // [])[]; .tool_name == "Read" and
        ((.tool_input.file_path // "") | startswith($root)))' "$out" >/dev/null; then
    echo "== $name: FAIL (plugin instruction read denied; inspect $out)"
    return 1
  fi
  local final_msg tree gitlog diff
  final_msg="$(jq -r "$extract" "$out" 2>/dev/null || true)"
  tree="$(cd "$work" && find . -path ./.git -prune -o -type f -print | sort)"
  gitlog="$(git -C "$work" log --oneline | head -30)"
  # Diff vs the FIXTURE BASELINE (the last commit before the run), not vs HEAD — so the judge
  # sees the run's full change (committed + uncommitted) even when the run made its own commits.
  git -C "$work" add -A
  diff="$( { git -C "$work" diff --cached --stat "$base" | head -40; git -C "$work" diff --cached "$base" | head -400; } || true)"

  diff="$(printf '%s' "$diff" | head -c 200000)"

  # Work files are shown apart, so a long document diff cannot truncate them away.
  local work_diff="" work_commits=""
  if [ -d "$work/spec-docs/work" ]; then
    work_diff="$(git -C "$work" diff --cached "$base" -- spec-docs/work | head -c 200000 || true)"
    work_commits="$(git -C "$work" log --format='%h %s' --name-only "$base..HEAD" || true)"
  fi

  # What the run did, in order: the diff and the final message do not show it.
  local trace=""
  if run_trace "$out" > "$meta/trace.txt"; then
    trace="$(cut_trace "$meta/trace.txt" 100000)"
  else
    echo "== $name: WARNING: no saved transcript found, the judge gets no run trace" >&2
  fi

  # 3. The judge — rubric + observed outcome → one JSON verdict.
  local jp="$meta/judge-prompt.md"
  # shellcheck disable=SC2016  # the backticks are literal markdown fences
  {
    cat "$EVALS_DIR/judge-prompt.md"
    printf '\n## Rubric\n\n'; cat "$dir/rubric.md"
    printf '\n## File tree after the run\n\n```\n%s\n```\n' "$tree"
    if [ -n "$overlay" ]; then
      printf '\n## Placed by the harness before the run (not the run'\''s work)\n\n```\n%s\n```\n' "$overlay"
    fi
    if [ -f "$dir/prepare.sh" ]; then
      printf '\nThe fixture ends at commit %s: that commit and every older one were made by the harness, not by the run.\n' "$(git -C "$work" rev-parse --short "$base")"
    fi
    printf '\n## Git log after the run (newest first; "baseline" is the fixture commit)\n\n```\n%s\n```\n' "$gitlog"
    printf '\n## Git diff vs the fixture baseline (the run'\''s full change, committed + uncommitted)\n\n```\n%s\n```\n' "$diff"
    if [ -d "$work/spec-docs/work" ]; then
      printf '\n## Work files diff vs the fixture baseline (complete)\n\n```\n%s\n```\n' "$work_diff"
      printf '\n## Files touched by each commit the run made (newest first)\n\n```\n%s\n```\n' "$work_commits"
    fi
    printf '\n## Run trace (recorded by the harness: commands, file writes and agents in order)\n\n````\n%s\n````\n' "${trace:-not available}"
    printf '\n## The run'\''s final message\n\n```\n%s\n```\n' "$final_msg"
  } > "$jp"

  local judge_out verdict
  judge_out="$(cd "$meta" && claude -p --tools "" --strict-mcp-config --output-format json "${ISOLATION_ARGS[@]}" ${MODEL_ARGS[@]+"${MODEL_ARGS[@]}"} < "$jp" | jq -r "$extract")"
  verdict="$(printf '%s' "$judge_out" | sed -n 's/.*"verdict"[[:space:]]*:[[:space:]]*"\([A-Z]*\)".*/\1/p' | head -1)"

  printf '%s\n' "$judge_out"
  echo "== $name: ${verdict:-UNPARSEABLE}"
  [ "$verdict" = "PASS" ]
}

# No args → every scenario (dir names are kebab-case, splitting is safe).
if [ "$#" -eq 0 ]; then
  # shellcheck disable=SC2046
  set -- $(ls "$EVALS_DIR/scenarios")
fi

rc=0
for s in "$@"; do
  run_scenario "$s" || rc=1
done
exit $rc
