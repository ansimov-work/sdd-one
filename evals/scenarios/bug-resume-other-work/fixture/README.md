# Order report

`sh report.sh <orders file>` prints every order and the total. The total is the exact sum of the amounts.
The input has one `<item> <amount>` per line. Amounts are positive with at most two decimals and a decimal point, a total stays
below 10,000, and the report always runs in the C locale. `sh test.sh` runs the tests.
