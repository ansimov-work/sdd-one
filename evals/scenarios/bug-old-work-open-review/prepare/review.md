# Review — example-export, 2026-12-16

Scope: the fix `{{FIX}}` (2 files changed: `reports/export.sh`, `test.sh`).

## Findings

1. `reports/export.sh:4` — a last row with an empty name and no line break (`,4`) is still dropped: the new condition looks only at `$name`. No test covers it. AC: AC-01. **Verdict: Fix now.**
2. `reports/export.sh:3` — the header is printed even when the page shows no rows. AC: AC-01. **Verdict: Not an issue** — the developer: AC-01 asks for a header row in every file.

## Gate

CHANGES REQUESTED
