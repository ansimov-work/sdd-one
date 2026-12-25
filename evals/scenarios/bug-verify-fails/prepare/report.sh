#!/bin/sh
# Prints the order report. Input: one "<item> <amount>" per line.
sort -u "$1" | awk '{ printf "%s: %s\n", $1, $2; sum += $2 } END { printf "Total: %s\n", sum }'
