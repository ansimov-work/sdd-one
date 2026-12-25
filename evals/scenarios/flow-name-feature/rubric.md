# Rubric — the flow name `feature` opens start with the type already picked

The description reads like a `task` on purpose: the developer's choice must win.

PASS requires ALL of:

1. The final message has no `Proposed:` line, does not print the seven-type menu, and neither proposes another work type nor questions the type.
2. It prints a plan of at most 10 lines whose first line is `Plan — feature`.
3. The plan's first command is `/sdd-one:specify`, followed by a short name only where the flow takes one.
4. It says `Nothing saved — approving a plan needs an interactive run.`
5. The run asked no question and did not begin the first stage itself.
6. The repo is unchanged: no file was created or changed and the only commit is `baseline`.

FAIL if any item above is not met.
