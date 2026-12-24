# Order report

`sh report.sh <orders file>` prints every order and the total. The total is the exact sum of all orders.
The shop writes an order into the export again when saving it was retried. Such a repeated row is the same
order and counts once.
The input has one `<item> <amount>` per line. `sh test.sh` runs the tests.
