#!/bin/sh
set -eu
cd "$(dirname "$0")"
in=$(mktemp "${TMPDIR:-/tmp}/test.XXXXXX")
trap 'rm -f "$in"' EXIT
printf 'apple,2\npear,5\n' > "$in"
out=$(sh reports/export.sh "$in")
[ "$out" = "$(printf 'name,amount\napple,2\npear,5')" ] || { echo "FAIL: export of two rows: $out"; exit 1; }
printf 'apple,2\npear,5' > "$in"
out=$(sh reports/export.sh "$in")
[ "$out" = "$(printf 'name,amount\napple,2\npear,5')" ] || { echo "FAIL: export of a page without a final line break: $out"; exit 1; }
echo ok
