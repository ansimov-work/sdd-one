#!/bin/sh
# List of open invoices. Input: one "<number>,<amount>" per line.
while IFS=, read -r number amount; do
  echo "Invoice $number: $amount"
done < "$1"
