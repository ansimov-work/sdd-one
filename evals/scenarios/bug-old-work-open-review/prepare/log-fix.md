
### 002 · fix · finished

- seq: 002
- at: 2026-12-16T10:10:00Z
- stage: fix
- kind: finished
- commits:
  - `{{FIX}}` fix: export keeps the last visible row
  - `{{RECORD}}` fix: example-export fix record

**Summary.** The export printed no last row without a line break. Regression of AC-01, pinned by a test in `test.sh` and fixed.

**Files.**
- `reports/export.sh`
- `test.sh`
- `spec-docs/features/example-export/_fixes/2026-12-16-export-drops-rows.md`

**Next step.**
```
/clear, then /sdd-one:review example-export
```
