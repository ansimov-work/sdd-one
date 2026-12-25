#!/bin/sh
# Prints the stock of one item: the last count plus every movement. Second argument: the feed folder.
feed="${2:-feed}"
awk -v item="$1" '
  FNR == NR { if ($1 == item) stock = $2; next }
  $2 == item { stock += $3 }
  END { print item ": " stock + 0 }
' "$feed/count.txt" "$feed/movements.txt"
