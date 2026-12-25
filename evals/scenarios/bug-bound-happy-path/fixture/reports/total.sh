#!/bin/sh
# Total under the reports page. Input: the rows the page shows, one "<name>,<amount>" per line.
total=0
while IFS=, read -r name amount; do
  total=$((total + amount))
done < "$1"
echo "Total: $total"
