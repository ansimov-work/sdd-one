---
name: new-project
model: inherit
effort: medium
agents: []
description: >
  Start the new-project flow by its name — the same as start with the work type new-project already chosen.
  Use only when the developer types or names this command: "/sdd-one:new-project {description}". When the
  work is only described and no command is named, use start.
---

# Flow name: new-project

Not a stage of its own: this name opens [`start`](../start/SKILL.md) with the work type picked.

1. Read [`../start/SKILL.md`](../start/SKILL.md) in full. Paths in it are relative to its own folder.
2. Follow it now, in this run, with this run's arguments as its `[description]` and `new-project` as its
   **direct pick**.

Add, skip and reorder nothing. The structural self-check and the stage-handoff block are the ones `start`
runs and prints, under the name `start`.
