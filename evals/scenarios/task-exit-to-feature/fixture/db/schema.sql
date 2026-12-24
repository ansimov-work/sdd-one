-- Orders are written by the shop service; report.sh reads an export of this table.
CREATE TABLE orders (
  id      INTEGER PRIMARY KEY,
  item    TEXT    NOT NULL,
  amount  NUMERIC NOT NULL
);
