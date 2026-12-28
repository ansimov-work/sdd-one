#!/bin/sh
# Prints the order summary people read on screen. Input: one "<item> <amount>" per line.
awk '{ printf "%s: %s\n", $1, $2; sum += $2 } END { printf "Total: %.2f\n", sum }' "$1"
