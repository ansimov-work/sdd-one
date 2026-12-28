# Runs in the fixture repository after the baseline commit; see evals/README.md.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
. "$EVALS_DIR/lib/bug-record.sh"

# The hash lines of a task record, in place of the bug record's ones from the library; the file lines come
# from its file_hashes. Keep in step with §Hashes of skills/_shared/run-rules.md and the hash line of
# skills/task/references/task-rules.md.
record_hashes() {
  awk '/^## /{p=/^## (Goal|Criteria|How to verify)$/} p' "$1" |
    git hash-object --stdin | awk '{print substr($1,1,12), "record"}'
  file_hashes "$1"
}

record=spec-docs/tasks/total-two-decimals.md
put_record "$here/record.md" "$record"
tick_hashes "$record" record
cp "$here/prepare/test.sh" test.sh
tick_hashes "$record" red1
cp "$here/prepare/report.sh" report.sh
tick_hashes "$record" build1
cp "$here/prepare/test-count.sh" test.sh
tick_hashes "$record" red2
check_filled "$record"
