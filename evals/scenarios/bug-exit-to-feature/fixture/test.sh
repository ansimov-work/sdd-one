#!/bin/sh
set -eu
cd "$(dirname "$0")"
in=$(mktemp "${TMPDIR:-/tmp}/test.XXXXXX")
trap 'rm -f "$in"' EXIT
printf 'apple 2\npear 5\n' > "$in"
out=$(sh report.sh "$in")
[ "$out" = "$(printf 'apple: 2\npear: 5\nTotal: 7')" ] || { echo "FAIL: report of two orders: $out"; exit 1; }
printf 'apple 2.5\npear 5\npear 5\n' > "$in"
out=$(sh report.sh "$in" | tail -n 1)
[ "$out" = "Total: 7.5" ] || { echo "FAIL: a retried save counts once: got $out, want Total: 7.5"; exit 1; }
echo ok
