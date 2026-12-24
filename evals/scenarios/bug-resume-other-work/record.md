---
name: total-drops-cents
work: none
state: open
base: {{BASE}}
feature: none
triage: no-spec
recurrence_of: none
created_at: 2026-12-20T10:00:00Z
---

# Bug: the order total loses the cents

## Reproduction

Doing `sh report.sh orders.txt`, expected `Total: 7.5`, got `Total: 7`.

1. Run `sh report.sh orders.txt`.
2. Read the line that starts with `Total:`.

## Diagnosis

- Cause: `report.sh:3` prints the sum with `%d`, which cuts off the decimals.
- Proof: with `%s` at that place and nothing else changed, the same command printed `Total: 7.5`. The file was restored afterwards.
- Same mistake elsewhere: none found.
- Expected behaviour: `README.md`, «The total is the exact sum of the amounts».
- Spec patch: none, no spec covers this code; the developer chose «none of them» over `example-export`

## Files

- `report.sh` — code
- `test.sh` — test

## Steps

- [x] reproduce
  - evidence: step 2 showed `Total: 7`
  - hashes: {{HASHES:reproduce}}
- [x] diagnose
  - evidence: cause replaced for a moment → `Total: 7.5`; no-spec
  - hashes: {{HASHES:diagnose}}
- [ ] red
  - evidence:
  - hashes:
- [ ] fix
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
- stopped: the developer ended the session after diagnose

## Review rounds

- done: 0
- limit: 3

## Follow-ups

none
