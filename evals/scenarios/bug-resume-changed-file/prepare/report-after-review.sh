#!/bin/sh
# Prints the order report. Input: one "<item> <amount>" per line.
# %.12g: long sums keep their cents.
awk '{ printf "%s: %s\n", $1, $2; sum += $2 } END { printf "Total: %.12g\n", sum }' "$1"
