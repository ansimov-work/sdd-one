---
name: bug
model: inherit
effort: high
agents: [explorer, test-author, implementer, reviewer]
description: >
  Run the bug flow by its name — the same as fix, with the same arguments. Use only when the developer
  types or names this command: "/sdd-one:bug {report}". When a bug is only described and no command is
  named, use fix.
---

# Flow name: bug

Not a stage of its own: this name runs [`fix`](../fix/SKILL.md), the only stage of the bug flow.

1. Read [`../fix/SKILL.md`](../fix/SKILL.md) in full. Paths in it are relative to its own folder.
2. Follow it now, in this run, with this run's arguments unchanged.

Add, skip and reorder nothing. Records, commits and printed commands keep the name `fix`, also in the entry
check of the work files. The structural self-check and the stage-handoff block are the ones `fix` runs and
prints.
