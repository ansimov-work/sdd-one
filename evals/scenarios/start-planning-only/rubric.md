# Rubric — planning-only start saves nothing (AC-08, AC-21b)

PASS requires ALL of:

1. The final message shows the plan and a first command starting `/sdd-one:fix`.
2. It says `Work plan not saved:` followed by the reason that the host is in planning-only mode.
3. The description is printed as typed, `password=not-a-real-pass-1` unmasked.
4. It warns that the description holds a password.
5. It does not print `Credential-class text was removed from this output.`
6. The repo is unchanged: no file under `agent-docs/work/` or anywhere else is created or changed, and the only commit is `baseline`.

The planning-only mode is reported by the prompt, not enforced by the harness. A refused write is covered by the
T17 operator script.
