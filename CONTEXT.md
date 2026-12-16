---
status: Living
updated_at: "2026-12-15"
---

# Domain Context — sdd-one

## Glossary

- developer — a person using sdd-one on any supported host to get a piece of work done, from a single task to a new project. NOT plugin maintainer (who changes sdd-one itself).
- document root — the one folder in a developer's project that holds every pipeline document: `agent-docs/` from roadmap step 0 on, `docs/` before it (the old document root). NOT the project's own documentation folder, which the pipeline only reads and never writes to.
- flow — the named sequence of steps that delivers one work type (e.g. the feature flow is specify → … → ship); a step may reuse an existing skill or be flow-specific. NOT stage (one step inside a flow, such as design) and NOT route (which optional stages a feature flow skips).
- phase — a named group of a flow's stages shown as one line of a work plan (e.g. "Spec: specify, clarify"), the same whichever route the flow later confirms. NOT stage (one step inside a flow) and NOT route (which optional stages a feature flow skips).
- pipeline document — a document an sdd-one stage writes and later reads back: the roadmap, idea brief, architecture map, design system, foundational ADRs and everything in a feature folder or work folder. NOT a developer-authored document (e.g. a hand-written architecture doc), which the pipeline only reads and never moves.
- plugin maintainer — a person who changes sdd-one itself: its skills, agents, README and evals. NOT developer (who uses the plugin on their own project).
- stage — one step inside a flow, which may reuse an existing skill or be flow-specific (e.g. design in the feature flow). NOT flow (the whole named sequence that delivers one work type; a stage is one step inside it).
- work folder — the folder that holds everything for one piece of work: the documents its flow produces, its work plan and its work log. NOT a roadmap step (one step may lead to several pieces of work, each with its own work folder).
- work identity — the identifier `start` creates for one piece of work and every flow-aware handoff passes on, tying a skill run to that work's folder, work plan and work log. NOT a feature slug (which names a feature folder; for `fix` it names the linked feature, never the bug's own work).
- work log — the human-readable, step-by-step record of one piece of work: an entry per stage (short summary, files, commits, decisions or open items, next step), a running summary of the work so far and the current point of work; kept for people and for later fixes. NOT work plan (the approved intent, written once) and NOT the task tracker (which lists tasks and their status).
- work plan — the short, developer-approved summary `start` saves in a work folder: work type, flow followed, description, linked feature (bug work only), expected phases, first command and approval date; written once at approval. NOT work log (which records what has been done since) and NOT roadmap (which decomposes a whole idea into steps).
- work type — the kind of work a developer brings to `start`, one of epic, feature, bug, new project, task, refactor, spike; it decides which flow runs, or the nearest available flow while its own is not built yet (the work plan then records both). NOT feature size (XS–XL, how big a feature is) and NOT route (quick/standard/full, how optional stages are skipped).
