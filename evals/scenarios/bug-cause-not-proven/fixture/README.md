# Stock

`sh stock.sh <item>` prints the stock of an item: the last count plus every movement since then.

- `feed/count.txt` — the last count, `<item> <number>` per line.
- `feed/movements.txt` — the movements since that count, `<movement number> <item> <change>` per line.

The warehouse system writes both files every night over the old ones. It belongs to another company: its
program, its logs and older files cannot be read from here, and how it numbers the movements is not known.
The stock is only as right as these files. `sh test.sh` runs the tests.
