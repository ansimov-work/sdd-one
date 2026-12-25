# Helpers for a scenario's prepare.sh, sourced from the root of the fixture repository.
# They put a bug record of a stopped `fix` run in place, with a real start commit and real hashes.

# put_record <template> <record path>: copy the template and fill {{BASE}} with the current commit.
put_record() {
  mkdir -p "$(dirname "$2")"
  sed "s/{{BASE}}/$(git rev-parse --short HEAD)/" "$1" > "$2"
}

# record_hashes <record path>: the hash lines of a bug record.
# Keep in step with §Hashes of skills/_shared/run-rules.md and the hash lines of
# skills/fix/references/bug-rules.md: another result makes the run start at the wrong step.
record_hashes() {
  for pair in 'Reproduction:reproduction' 'Diagnosis:diagnosis' 'Named check:check'; do
    awk -v head="## ${pair%%:*}" '/^## /{p=($0 == head)} p' "$1" |
      git hash-object --stdin | awk -v line="${pair#*:}" '{print substr($1,1,12), line}'
  done
  awk '/^## /{p=/^## Files$/} p' "$1" | sed -n 's/^- `\([^`]*\)`.*/\1/p' |
  while IFS= read -r f; do
    if [ -f "$f" ]; then printf '%.12s %s\n' "$(git hash-object --no-filters -- "$f")" "$f"
    else printf 'absent %s\n' "$f"; fi
  done
}

# tick_hashes <record path> <step>...: fill {{HASHES:<step>}} with the hashes of the files as they are now.
# Call it at the moment the step would have been ticked.
tick_hashes() {
  record="$1"; shift
  hashes="$(record_hashes "$record" | awk '{printf "%s%s", sep, $0; sep=" · "}')"
  for step in "$@"; do
    grep -q "{{HASHES:$step}}" "$record" || { echo "no {{HASHES:$step}} in $record" >&2; return 1; }
    sed "s|{{HASHES:$step}}|$hashes|" "$record" > "$record.tmp" && mv "$record.tmp" "$record" || return 1
  done
}

# check_filled <file>...: fail when a placeholder was left in one of them.
check_filled() {
  if grep -n '{{' "$@" >&2; then echo "unfilled placeholder" >&2; return 1; fi
}
