#!/bin/sh
set -eu
cd "$(dirname "$0")"
in=$(mktemp "${TMPDIR:-/tmp}/test.XXXXXX")
trap 'rm -f "$in"' EXIT
printf 'apple,2\npear,5\n' > "$in"
out=$(sh reports/export.sh "$in")
[ "$out" = "$(printf 'name,amount\napple,2\npear,5')" ] || { echo "FAIL: export of two rows: $out"; exit 1; }
out=$(sh reports/total.sh "$in")
[ "$out" = "Total: 7" ] || { echo "FAIL: total of two rows: $out"; exit 1; }
out=$(sh invoices/list.sh invoices/invoices.txt)
[ "$out" = "$(printf 'Invoice A-17: 40\nInvoice A-18: 25')" ] || { echo "FAIL: invoice list: $out"; exit 1; }
echo ok
