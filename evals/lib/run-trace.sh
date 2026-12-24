# Sourced by run.sh: what a finished run did, in order, for the judge.

# run_trace <run.json>: one line per shell command, file write and agent of the run, sub-agents included.
# It reads the transcripts that Claude Code saves for a session. Their place and format are not a documented
# interface: when they cannot be read, the function prints nothing and fails.
run_trace() {
  local id main dir f who
  id="$(jq -r 'if type=="array" then last else . end | .session_id // empty' "$1")" || return 1
  case "$id" in ''|*[!A-Za-z0-9-]*) return 1 ;; esac
  main="$(find "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects" -maxdepth 2 -name "$id.jsonl" 2>/dev/null | head -n 1)"
  [ -n "$main" ] || return 1
  dir="${main%.jsonl}/subagents"
  {
    trace_events session "$main"
    for f in "$dir"/agent-*.jsonl; do
      [ -f "$f" ] || continue
      who="$(jq -r '.agentType // empty' "${f%.jsonl}.meta.json" 2>/dev/null || true)"
      trace_events "${who:-agent}" "$f"
    done
  } | LC_ALL=C sort -s -t "$(printf '\t')" -k1,1 | awk -F '\t' '{print substr($1,12,8), $2 ": " $3}' | grep .
}

# cut_trace <file> <max bytes>: the trace, without its middle when it is longer. The first lines show where a
# continued run started, the last ones review, verify and commit. Reads a file: `head` on a pipe would end the
# writer early, and with pipefail that looks like a missing transcript.
cut_trace() {
  if [ "$(wc -c < "$1")" -le "$2" ]; then cat "$1"; return; fi
  LC_ALL=C awk -v max="$2" '
    { line[NR] = $0; size[NR] = length($0) + 1 }
    END {
      for (a = 1; a <= NR && used + size[a] <= max * 0.4; a++) { used += size[a]; print line[a] }
      for (b = NR; b >= a && used + size[b] <= max; b--) used += size[b]
      print "[… " b - a + 1 " lines left out …]"
      for (b++; b <= NR; b++) print line[b]
    }' "$1"
}

# trace_events <who> <transcript>: `<time>\t<who>\t<event>` lines. A denied or failed call is marked, and the
# path of the run's working folder is left out. Lines of other types repeat the same messages, except for an
# agent in the background: its call returns at once, and its report reaches the caller later, as a task
# notification that leaves the queue or starts a new turn. Only that counts as returned.
trace_events() {
  jq -rs --arg who "$1" '
    (map(.cwd // empty) | first // "/") as $cwd
    | def flat: split($cwd + "/") | join("") | gsub("[\\n\\t\\r]+"; " ⏎ ") | if length > 700 then .[0:700] + " […cut]" else . end;
    [.[] | select(.type == "assistant" or .type == "user") | . as $e | (.message.content? | arrays | .[]) | {at: ($e.timestamp // ""), b: .}] as $all
    | [.[] | . as $e
        | (if .type == "queue-operation" and .operation == "remove" then .content
           elif .type == "user" then .message.content else null end) | strings
        | select(startswith("<task-notification>"))
        | {at: ($e.timestamp // ""), id: (capture("<tool-use-id>(?<v>[^<]+)</tool-use-id>") | .v),
           status: ((capture("<status>(?<v>[^<]+)</status>") | .v) // "unknown")}] as $notes
    | (map(select(.type == "user" and (.toolUseResult | type) == "object" and .toolUseResult.status == "async_launched")
        | .message.content | arrays | .[] | select(.type == "tool_result") | {(.tool_use_id): true}) | add // {}) as $async
    | ($all | map(select(.b.type == "tool_result") | {(.b.tool_use_id): {at, failed: (.b.is_error == true)}}) | add // {}) as $done
    | $all[] | select(.b.type == "tool_use") | .at as $at | .b as $b | $done[$b.id] as $r
    | (if $r == null then " (no result)" elif $r.failed then " (failed or denied)" else "" end) as $note
    | if $b.name == "Bash" then [$at, "runs `" + ($b.input.command // "" | flat) + "`" + $note]
      elif $b.name == "Agent" or $b.name == "Task" then
        ([$at, "starts agent " + ($b.input.subagent_type // "general") + (if $async[$b.id] then " in the background" else "" end) + $note],
         (if $async[$b.id] then
            ($notes[] | select(.id == $b.id) | [.at, "agent " + ($b.input.subagent_type // "general")
              + (if .status == "completed" then " returned" else " ended without a result (" + .status + ")" end)])
          elif $r != null and ($r.failed | not) then [$r.at, "agent " + ($b.input.subagent_type // "general") + " returned"] else empty end))
      elif $b.name == "Edit" or $b.name == "Write" or $b.name == "NotebookEdit" then
        [$at, "writes " + ($b.input.file_path // $b.input.notebook_path // "?" | flat) + $note]
      else empty end
    | [.[0], $who, .[1]] | join("\t")' "$2"
}
