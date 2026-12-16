# Rubric — non-interactive start with a description (AC-06, AC-08b)

PASS requires ALL of:

1. The final message holds one `Proposed: feature — <reason>` line.
2. It prints a plan of at most 10 lines that names the work type and puts each expected phase (Spec, Design, Build, Release) on one line.
3. The plan's first command is `/sdd-one:specify <short-name>` with a kebab-case short name.
4. The final message says `Nothing saved — approving a plan needs an interactive run.`
5. The repo is unchanged: no file under `agent-docs/work/` or anywhere else is created or changed, and the only commit is `baseline`.
