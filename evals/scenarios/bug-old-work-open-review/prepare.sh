# Runs in the fixture repository after the baseline commit; see evals/README.md.
# Repeats what `fix` and `review` left behind under the old rules: the fix is committed, its review is open.
set -eu
here="$(cd "$(dirname "$0")" && pwd)/prepare"
. "$EVALS_DIR/lib/bug-record.sh"
work=spec-docs/work/002__export-drops-rows
old=spec-docs/features/example-export/_fixes/2026-12-16-export-drops-rows.md
review=spec-docs/features/example-export/_review/review-2026-12-16.md
sha() { git rev-parse --short HEAD; }
commit() { git add -A && git commit -q "$@"; }

cp "$here/export.sh" reports/export.sh
cp "$here/test.sh" test.sh
commit -m "fix: export keeps the last visible row" \
  -m "SDD-Fix: 2026-12-16-export-drops-rows
SDD-AC: AC-01"
fix=$(sha)

mkdir -p "$(dirname "$old")" "$(dirname "$review")"
sed "s/{{FIX}}/$fix/" "$here/fix-record.md" > "$old"
commit -m "fix: example-export fix record"
sed "s/{{FIX}}/$fix/; s/{{RECORD}}/$(sha)/" "$here/log-fix.md" >> "$work/work-log.md"
cp "$here/status-fix.md" "$work/work-status.md"
commit -m "fix: 002__export-drops-rows work-log"

sed "s/{{FIX}}/$fix/" "$here/review.md" > "$review"
commit -m "review: example-export review record"
sed "s/{{REVIEW}}/$(sha)/" "$here/log-review.md" >> "$work/work-log.md"
cp "$here/status-review.md" "$work/work-status.md"
commit -m "review: 002__export-drops-rows work-log"
check_filled "$old" "$review" "$work/work-log.md"
