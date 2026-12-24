-- Written by the shop service, which also makes the export. A retried save adds the same row again.
CREATE TABLE orders (
  item    TEXT    NOT NULL,
  amount  NUMERIC NOT NULL
);
