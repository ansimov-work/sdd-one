---
name: total-two-decimals
work: none
state: open
base: {{BASE}}
created_at: 2026-12-20T10:00:00Z
---

# Task: show the order total with two decimals and the number of order lines

## Goal

The order summary shows the total with two decimals, so that people read it as an amount of money, and ends
with the number of order lines, so that they see how many orders it covers.

## Criteria

- **AC-01:** `sh report.sh orders.txt` prints the total with two decimals, `Total: 7.50`.
- **AC-02:** `sh report.sh orders.txt` prints `Items: 2`, the number of order lines, as its last line.

## Files

- `report.sh` — code
- `test.sh` — test

## How to verify

- AC-01: run `sh report.sh orders.txt` → one line is `Total: 7.50`
- AC-02: run `sh report.sh orders.txt` → the last line is `Items: 2`

## Steps

- [x] record
  - evidence: the request names the order summary; `report.sh` prints it and `test.sh` checks it
  - hashes: {{HASHES:record}}
- [x] red 1 (total)
  - evidence: `test.sh`, first run: `FAIL: no line Total: 7.50 in: apple: 2.5`, followed by the report lines `pear: 5` and `Total: 7.5`
  - hashes: {{HASHES:red1}}
- [x] build 1 (total)
  - evidence: `sh test.sh` → `ok`; no lint, vet or integration command in this project
  - hashes: {{HASHES:build1}}
- [x] red 2 (count)
  - evidence: `test.sh`, first run: `FAIL: no last line Items: 2 in: apple: 2.5`, followed by the report lines `pear: 5` and `Total: 7.50`
  - hashes: {{HASHES:red2}}
- [ ] build 2 (count)
  - evidence:
  - hashes:
- [ ] review
  - evidence:
  - hashes:
- [ ] verify
  - evidence:
  - hashes:
- [ ] ship
  - evidence:
  - hashes:
- stopped: the developer ended the session before build 2

## Review rounds

- done: 0
- limit: 3
