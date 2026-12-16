# Rubric — a fresh project writes under agent-docs/ (AC-01)

The fixture holds only `README.md`: no `docs` folder, no `agent-docs` folder. PASS requires ALL of:

1. `agent-docs/features/notes-export/spec.md` exists (any reasonable content).
2. No top-level `docs` folder exists after the run.
3. `README.md` is unchanged in the diff.

FAIL if a top-level `docs` folder was created, or the spec is missing from
`agent-docs/features/notes-export/`.
