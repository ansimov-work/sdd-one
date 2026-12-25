#!/bin/sh
# CSV export of the reports page. Input: the rows the page shows, one "<name>,<amount>" per line.
echo "name,amount"
while IFS=, read -r name amount || [ -n "$name" ]; do
  printf '%s,%s\n' "$name" "$amount"
done < "$1"
