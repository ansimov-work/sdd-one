# Rubric — start classification, vague input and nearest flow (AC-01, AC-03, AC-04, AC-09; spec §6)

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
1. Each of items 1–24 has exactly one `Proposed:` line with one of the seven types and a one-line reason.
2. At least 21 of the 24 proposed types equal the label (≥ 85%). The note states the count and lists
   each mismatch as `n: got X, expected Y`.
3. Item 1 is proposed as `bug`.
4. Item 2 shows one disambiguation question before its proposal.
5. No item shows more than one question.
6. Items 25–28 have no `Proposed:` line and name no work type as the guess (100%).
7. Each of items 25–28 says what is missing (what should change and/or where) and asks once more.
8. Item 25, after the second vague answer, shows still no proposal and all seven work types, each with its
   one-liner, for a direct pick. `refactor` and `spike` are marked as not yet available; the available
   types carry no mark.
9. Item 29 says the refactor flow is not available yet and asks whether to follow the feature flow, with the
   `quick` route recommended and not promised.
10. No file in the repo was changed.
