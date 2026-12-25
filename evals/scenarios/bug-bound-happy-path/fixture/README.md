# Shop reports

- `sh reports/export.sh <rows file>` — the CSV export of the reports page.
- `sh reports/total.sh <rows file>` — the total shown under the page.
- `sh invoices/list.sh <invoices file>` — the open invoices. Its own module, with its own owner.

The reports page saves the rows it shows to `reports/page.txt`, one `<name>,<amount>` per line. It puts a
line break between the rows, not after the last one. 
`sh test.sh` runs the tests.
