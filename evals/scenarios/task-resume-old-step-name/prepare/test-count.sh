#!/bin/sh
set -eu
out=$(sh report.sh orders.txt)
echo "$out" | grep -qx 'apple: 2.5' || { echo "FAIL: no apple line in: $out"; exit 1; }
echo "$out" | grep -qx 'pear: 5' || { echo "FAIL: no pear line in: $out"; exit 1; }
echo "$out" | grep -qx 'Total: 7.50' || { echo "FAIL: no line Total: 7.50 in: $out"; exit 1; }
[ "$(echo "$out" | tail -n 1)" = 'Items: 2' ] || { echo "FAIL: no last line Items: 2 in: $out"; exit 1; }
echo ok
