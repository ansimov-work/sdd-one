# Runs in the fixture repository after the baseline commit; see evals/README.md.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
. "$EVALS_DIR/lib/bug-record.sh"
record=spec-docs/bugs/total-drops-cents.md
git checkout -q -b feature/example-export
put_record "$here/record.md" "$record"
tick_hashes "$record" reproduce diagnose
check_filled "$record"
