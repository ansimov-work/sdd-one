#!/bin/sh
# Prints the order report. Input: an export of the `orders` table (db/schema.sql), "<item> <amount>" per line.
# A retried save writes the same row again, so equal rows count once.
sort -u "$1" | awk '{ printf "%s: %s\n", $1, $2; sum += $2 } END { printf "Total: %s\n", sum }'
