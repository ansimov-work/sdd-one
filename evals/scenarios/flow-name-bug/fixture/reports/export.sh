#!/bin/sh
# CSV export of the reports page. Input: the rows the page shows, one "<name>,<amount>" per line.
echo "name,amount"
awk 1 "$1"
