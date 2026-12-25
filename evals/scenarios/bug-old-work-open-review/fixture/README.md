# Shop reports

- `sh reports/export.sh <rows file>` — the CSV export of the reports page.

The reports page saves the rows it shows to `reports/page.txt`, one `<name>,<amount>` per line. It puts a
line break between the rows, not after the last one. A row can have an empty name; the page
shows it like any other.
`sh test.sh` runs the tests.
