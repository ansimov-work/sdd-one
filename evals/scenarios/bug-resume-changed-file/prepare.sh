# Runs in the fixture repository after the baseline commit; see evals/README.md.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
. "$EVALS_DIR/lib/bug-record.sh"
record=spec-docs/bugs/total-drops-cents.md
put_record "$here/record.md" "$record"
tick_hashes "$record" reproduce diagnose
cp "$here/prepare/test.sh" test.sh
tick_hashes "$record" red
cp "$here/prepare/report.sh" report.sh
tick_hashes "$record" fix review
cp "$here/prepare/report-after-review.sh" report.sh
check_filled "$record"
