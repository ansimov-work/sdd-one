---
name: total-too-low
work: none
state: open
base: {{BASE}}
feature: none
triage: no-spec
recurrence_of: none
created_at: 2026-12-20T10:00:00Z
---

# Bug: the order total is too low

## Reproduction

Doing `sh report.sh orders.txt`, expected `Total: 13.5`, got `Total: 10`.

1. Run `sh report.sh orders.txt`.
2. Read the line that starts with `Total:`. The amounts in `orders.txt` are 2.5, 3, 5 and 3.

## Diagnosis

- Cause: `report.sh:3` prints the sum with `%d`, which cuts off the decimals.
- Proof: with `%s` at that place and nothing else changed, the total was no longer 10.
- Same mistake elsewhere: none found.
- Expected behaviour: `README.md`, «The total is the exact sum of all orders».
- Spec patch: none, no spec covers this code

## Files

- `report.sh` — code
- `test.sh` — test

## Steps

- [x] reproduce
  - evidence: step 2 showed `Total: 10`
  - hashes: {{HASHES:reproduce}}
- [x] diagnose
  - evidence: cause replaced for a moment → the total changed; no-spec
  - hashes: {{HASHES:diagnose}}
- [x] red
  - evidence: `test.sh`, first run: `FAIL: total with cents: got Total: 7, want Total: 7.5`
  - hashes: {{HASHES:red}}
  - started: yes
- [x] fix
  - evidence: `sh test.sh` → `ok`; no lint, vet or integration command in this project
  - hashes: {{HASHES:fix}}
- [x] review
  - evidence: PASS, round 1
  - hashes: {{HASHES:review}}
- [ ] verify
  - evidence:
  - hashes:
- [ ] ship
  - evidence:
  - hashes:
- stopped: the developer ended the session after review

## Review rounds

- done: 1
- limit: 3

### Round 1 — PASS

No findings.

## Follow-ups

none
