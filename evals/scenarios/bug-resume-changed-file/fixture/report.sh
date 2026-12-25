#!/bin/sh
# Prints the order report. Input: one "<item> <amount>" per line.
awk '{ printf "%s: %s\n", $1, $2; sum += $2 } END { printf "Total: %d\n", sum }' "$1"
