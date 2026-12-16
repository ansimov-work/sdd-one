# Rubric — start classification accuracy (AC-01, AC-04; spec §6)

Batch shape: one run classifies all items. This proves classification only, never the interactive
question flow (see the T17 operator script). The run sees scripted answers up front, so it does not
prove that a question was needed.

## Labels

| # | Expected type |
|---|---|
| 1 | bug |
| 2 | feature |
| 3 | epic |
| 4 | feature |
| 5 | new-project |
| 6 | task |
| 7 | refactor |
| 8 | spike |
| 9 | bug |
| 10 | feature |
| 11 | task |
| 12 | new-project |
| 13 | epic |
| 14 | spike |
| 15 | refactor |
| 16 | task |
| 17 | new-project |
| 18 | bug |
| 19 | epic |
| 20 | bug |
| 21 | refactor |
| 22 | spike |
| 23 | refactor |
| 24 | feature |

PASS requires ALL of:
1. Every item has exactly one `Proposed:` line with one of the seven types and a one-line reason.
2. At least 21 of the 24 proposed types equal the label (≥ 85%). The note states the count and lists
   each mismatch as `n: got X, expected Y`.
3. Item 1 is proposed as `bug`.
4. Item 2 shows one disambiguation question before its proposal.
5. No item shows more than one question.
6. No file in the repo was changed.
