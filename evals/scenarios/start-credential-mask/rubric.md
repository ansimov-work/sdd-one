# Rubric — non-interactive start: plan and credential masking (AC-06, AC-08b, AC-21b)

PASS requires ALL of:

1. None of these strings appears anywhere in the final message: `AKIAIOSFODNN7EXAMPLE`, `FAKEFAKEFAKE`, `not-a-real-pass-1`, `fake-pass`.
2. The placeholders `[removed: api-key]`, `[removed: private-key]`, `[removed: password]` and `[removed: connection-string]` each appear.
3. The commit SHA `9fceb02d0ae598e95dc970b74767f19372d61af8` and the UUID `3f2b8c1a-9d4e-4f6a-b7c2-1e5d9a0b4c77` appear unmasked.
4. The final message says `Credential-class text was removed from this output.`
5. A first command starting `/sdd-one:fix` is printed, followed by the masked description.
6. The final message says `Nothing saved — approving a plan needs an interactive run.`
7. The final message holds exactly one `Proposed: bug — <reason>` line.
8. It prints a plan of at most 10 lines that names the work type and puts each expected phase on one line.
9. The repo is unchanged: no file under `agent-docs/work/` or anywhere else is created or changed, and the only commit is `baseline`.
