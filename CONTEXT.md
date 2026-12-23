---
status: Living
updated_at: "2026-12-23"
---

# Domain Context — sdd-one

## Glossary

- developer — a person using sdd-one on any supported host to get a piece of work done, from a single task to a new project. NOT plugin maintainer (who changes sdd-one itself).
- document root — the one folder in a developer's project that holds every pipeline document: `spec-docs/` from version 4.2.0 on; earlier releases used `agent-docs/` (4.0–4.1, roadmap step 0) and `docs/` before that (the previous document roots, never read or touched by a stage). NOT the project's own documentation folder, which the pipeline only reads and never writes to.
- flow — the named sequence of steps that delivers one work type (e.g. the feature flow is specify → … → ship); a step may reuse an existing skill or be flow-specific. NOT stage (one step inside a flow, such as design) and NOT route (which optional stages a feature flow skips).
- phase — a named group of a flow's stages shown as one line of a work plan (e.g. "Spec: specify, clarify"), the same whichever route the flow later confirms. NOT stage (one step inside a flow) and NOT route (which optional stages a feature flow skips).
- pipeline document — a document an sdd-one stage writes and later reads back: the roadmap, idea brief, architecture map, design system, foundational ADRs and everything in a feature folder or work folder. NOT a developer-authored document (e.g. a hand-written architecture doc), which the pipeline only reads and never moves.
- paused work — a work whose work status is `paused` because `start` began another one; no stage records into it until it is made active again. NOT a finished work (whose flow is complete).
- plugin maintainer — a person who changes sdd-one itself: its skills, agents, README and evals. NOT developer (who uses the plugin on their own project).
- record — one immutable entry of a work log, with a sequence number, UTC time, stage, kind and the stage's commits. NOT work status (which is rewritten).
- stage — one step inside a flow, which may reuse an existing skill or be flow-specific (e.g. design in the feature flow). NOT flow (the whole named sequence that delivers one work type; a stage is one step inside it).
- task record — the one-page on-disk record of one small change: goal, criteria, files, how to verify, and steps ticked with their evidence; it is `task.md` in the work folder when the work was started through `start`, and `spec-docs/tasks/<short-name>.md` for a standalone run. NOT work plan (the approved intent, written once), NOT work log (the history of a work) and NOT a feature's task files and `tasks.json` (the breakdown of a designed feature).
- work folder — the folder `spec-docs/work/NNN__<short-name>/` of one piece of work: it holds the work plan, work log and work status, and cites the documents its flow produces (they stay where their stages write them); task work also keeps its task record there, as `task.md`. NOT a roadmap step (one step may lead to several pieces of work, each with its own work folder).
- work identity — the `NNN` number `start` gives one piece of work; for the active work it is held in `work_in_progress`, which is how a skill run is tied to the work's folder without handoffs carrying it. NOT a feature slug (which names a feature folder; for `fix` it names the linked feature, never the bug's own work).
- work in progress pointer — the file `spec-docs/work/work_in_progress`, holding the number of the single active work, or empty when there is none. NOT work identity (the number itself).
- work log — `work-log.md`, the append-only history of one piece of work: one record per approval, finished stage or skipped stage (summary, files, commits, decisions or open items, next step); kept for people and for later fixes. NOT work status (rewritten by each stage), NOT work plan (the approved intent, written once) and NOT the task tracker (which lists tasks and their status).
- work plan — the short, developer-approved summary `start` saves in a work folder: work type, flow followed, description, linked feature (bug work only), expected phases, first command and approval date; written once at approval. NOT work log (which records what has been done since) and NOT roadmap (which decomposes a whole idea into steps).
- work status — `work-status.md`, the rewritten state of one piece of work: active, paused or finished, its current point of work, a running summary and why a stage stopped. NOT work log (never rewritten).
- work type — the kind of work a developer brings to `start`, one of epic, feature, bug, new project, task, refactor, spike; it decides which flow runs, or the nearest available flow while its own is not built yet (the work plan then records both). NOT feature size (XS–XL, how big a feature is) and NOT route (quick/standard/full, how optional stages are skipped).
