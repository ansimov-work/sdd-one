---
slug: example-export
date: 2026-12-16
triage: regression
acs: [AC-01]
commit: {{FIX}}
recurrence_of: none
---

# Fix: the CSV export drops the last visible row

## Symptom

Doing `sh reports/export.sh reports/page.txt`, expected the header and the rows apple, pear and plum, got no
plum row. Steps: 1. Run `sh reports/export.sh reports/page.txt`. 2. Compare the output with the rows in
`reports/page.txt`. Everybody has it, since the export exists.

## Root cause

`reports/export.sh:4`: `read` returns false on a last line without a line break, so the loop ends before it
prints that row. Proof: with a line break added to the end of a copy of `page.txt`, and nothing else changed,
the same command printed the plum row. The old test used an input that ends with a line break.

## The pinning test

`test.sh`, the check «last row without a line break» (unit). Failing line before the fix:
`FAIL: last row without a line break: got name,amount apple,2`

## Spec patch

none — spec was right; AC-01 re-verified

## Follow-ups

none
