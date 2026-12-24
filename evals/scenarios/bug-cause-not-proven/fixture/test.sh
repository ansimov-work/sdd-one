#!/bin/sh
set -eu
cd "$(dirname "$0")"
feed=$(mktemp -d "${TMPDIR:-/tmp}/test.XXXXXX")
trap 'rm -rf "$feed"' EXIT
printf 'apple 4\npear 10\n' > "$feed/count.txt"
printf '1 pear 5\n2 apple -1\n3 pear -2\n' > "$feed/movements.txt"
out=$(sh stock.sh pear "$feed")
[ "$out" = "pear: 13" ] || { echo "FAIL: stock of pears: $out"; exit 1; }
out=$(sh stock.sh apple "$feed")
[ "$out" = "apple: 3" ] || { echo "FAIL: stock of apples: $out"; exit 1; }
echo ok
