#!/bin/sh
# Prints the order summary. Input: an export of the `orders` table (db/schema.sql), "<item> <amount>" per line.
awk '{ printf "%s: %s\n", $1, $2; sum += $2 } END { printf "Total: %s\n", sum }' "$1"
