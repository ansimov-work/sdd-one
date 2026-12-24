# Stage handoff — what every skill prints when it finishes (the output contract)

> **Reference-only.** Not a skill. **Every** skill ends by emitting the handoff block defined here —
> as its **last output**, after its structural self-check and its per-document commits
> ([`write-and-commit.md`](./write-and-commit.md)). The format lives only in this file; each
> skill keeps a one-line pointer and supplies its own *What I did* / *Review* / *next command*. This
> exists because a bare «Next: …» line is hard to act on — the user can't tell what changed, which
> files to open, or what to run next without scrolling back.

Running under Codex CLI, Cursor, OpenCode or GitHub Copilot? The `/clear` and `/sdd-one:<next>` forms map to the host tool's
equivalents (Copilot keeps `/sdd-one:<next>` and uses `/new` for a fresh context) per [`tool-adapters.md`](./tool-adapters.md).

## TL;DR

Every step (skill) **always** ends by printing the same handoff block with three sections:

1. **What I did** — what the stage did + which commits it made, with short SHAs (don't make the user scroll up).
2. **Review before continuing** — links to the files the stage created/changed that need
   a look at this gate (real `spec-docs/features/<slug>/…` paths — clickable/copyable).
3. **Run next** — first `/clear` (mandatory for a forward transition — the next stage re-reads
   everything from disk), then the next command `/sdd-one:<next> <slug>` in a **fenced block** (copied in one
   click) + the skip alternative, if there is one.

This removes the main pain point: «bad output, awkward to copy and check».

---

## The block (sectioned format)

```md
## ✅ <skill> — <slug>

**What I did**
- <1–3 bullets: the artifact(s) produced/changed>
- committed `<sha>` <message>   ← one line per commit, or the reason it was skipped

**Review before continuing**
- `spec-docs/features/<slug>/<file>` — <what to check here>
- `spec-docs/features/<slug>/<file2>` — <…>

**Run next**
1. `/clear` — mandatory (fresh context; the next stage re-reads its inputs from disk)
2. then run:
   ```
   /sdd-one:<next> <slug>
   ```
   ↳ or `/sdd-one:<alt> <slug>` to <skip condition>   ← only when a real skip exists
```

Rules for filling it:

- **Always emit it** as the final output, once per run, after the commits. Never end a
  skill on a bare «Next: X».
- **What I did** — concrete and self-contained: name the files written and every commit made
  (short SHA + message), or why a commit was skipped (nothing changed, not a git repo, merge in
  progress, `auto_commit: off` → the ready-to-run commands), so the user doesn't scroll up to
  reconstruct it.
- **State the size + route used.** *What I did* names the `feature_size` AND the route the stage
  worked at — «size M + route standard (from `.size`/`.route`)»; if the stage had to **default**
  because a file was missing, say so loudly — «size M (default — no `.size`; run
  `/sdd-one:classify-size <slug>`)», «route standard (default — no `.route`)» — so a missing size/route
  surfaces at this gate, not three stages later. A missing `.route` always means `standard` (the
  pre-route behaviour — fully back-compatible). (`specify` establishes both at the start, so this
  should be rare.)
- **Review before continuing** — list **every artifact this stage wrote or changed**, each as a real
  `spec-docs/features/<slug>/…` path (or repo-root path like `spec-docs/architecture-map.md`) plus a one-liner
  on what to eyeball. This *is* the per-gate review checklist.
- **Run next** — the next command in **`/sdd-one:<name> <slug>`** form inside a fenced code block (so the
  user copies it in one click). `/clear` is step 1 and **mandatory** for a forward backbone handoff.
  Add a `↳ or …` skip-alternative **only** when one genuinely exists (see the table). The
  skip-alternatives come from the **fast-lane N/A conditions** in [`size-matrix.md`](./size-matrix.md);
  **how each resolves is route-dependent** — auto-skip on `quick`, offered on `standard`,
  suppressed on `full` (see the *Route-resolved forward handoff* variant below).
- Keep the `<slug>` substituted with the real slug — never leave the literal `<slug>` in the printed
  block.

## Variants

- **Backbone forward handoff** (`survey → … → review → ship`): `/clear` mandatory + the next stage.
- **Route-resolved forward handoff** (a backbone stage whose successor is an *optional* stage —
  `specify`, `clarify`, `design`, `sequences`, `data-model`, `api`, `tasks`): before printing *Run next*,
  resolve the next stage per `spec-docs/features/<slug>/.route` and the Routes table in
  [`size-matrix.md`](./size-matrix.md):
  - **`quick`** — evaluate the next optional stage's N/A condition yourself. Holds → *Run next*
    names the post-skip stage, *What I did* states «auto-skipped `<stage>`: <reason>», and the
    `↳ or` line **inverts** — it offers the skipped stage («run the full path»). Doesn't hold →
    normal forward handoff (the stage is not skipped).
  - **`standard`** — normal forward handoff; add the `↳ or` skip-alternative when the N/A
    condition holds (the user picks).
  - **`full`** — normal forward handoff; **never** print an `↳ or` skip line.
  Missing `.route` → `standard`. The route steers handoffs only — a stage invoked directly always
  runs.
- **Loop-back** (`review → implement` on `CHANGES REQUESTED`): **no `/clear`** — you stay in context
  to iterate; *Run next* = `/sdd-one:implement <slug>`, then re-review the changed surface.
- **Terminal** (`ship`): there is no `/sdd-one` successor. *Run next* becomes **Done** — the PR command/URL
  + «merging to main is your call»; still print *What I did* + *Review* (the changelog + PR). Exception: a
  bound run with an [open review](./work.md#terminal-and-pause) prints no **Done** and no PR command;
  *Run next* = `/sdd-one:review <slug>`.
  `task` is terminal too: *Review* lists the changed files and the task record, *Run next* is the PR command,
  and *What I did* names no size or route, because a task has none.
  `fix` is terminal in the same way, with the bug record in *Review*, after a finished fix and after the
  result `not-a-bug`. Its flow includes the independent review, so it never suggests a separate one. *Run next*:
  - bound, or standalone with no other work active on this branch → **Done**: the PR command;
  - standalone [in the middle of other work](../fix/references/bug-rules.md#in-the-middle-of-other-work) →
    the next step of that work, and no PR command;
  - triage result `no-spec` → in both cases also the advice to run `/sdd-one:survey`.
- **Stopped** (`task` and `fix`, when they end before their last step): *What I did* gives the reason and the
  uncommitted files. *Run next* = `/sdd-one:task <short-name>` or `/sdd-one:fix <short-name>`, with no
  `/clear`. Three cases differ:
  - a new standalone record was not saved → `/sdd-one:task <description>` or `/sdd-one:fix <report>`;
  - it stopped before review on a host without sub-agents → the fresh-context command first (mandatory);
  - the change needs the feature flow → `/sdd-one:start <description>`, with the advice to choose type feature.
- **Utility** (`interview`, `config`, `classify-size`, `glossary`, `decide-adr`, `roadmap`, `design-system`): called ad-hoc, not a
  gate. `/clear` is **optional** (recommend it only if the context is large); *Run next* = «resume
  your backbone stage», naming the likely one (e.g. `/sdd-one:design <slug>`). Print *What I did* +
  *Review* (the one file it wrote).

## Canonical sequence (stage → review-files → next)

| Stage | Review before continuing (files written) | Run next |
|---|---|---|
| `start` | the new work folder's `work-plan.md`, `work-log.md`, `work-status.md` | `/clear`, then the plan's first command ([`flows.md`](./flows.md)) |
| `interview` | `spec-docs/idea-brief.md` (eight sections; conversation artifact when writes are prohibited) | Only `ready-for-roadmap` → `/sdd-one:roadmap`; `ready-for-specify` → `/sdd-one:specify <slug>`. Otherwise name the evidence action, reframe, or stop. `survey` is suggested separately if a repo map is needed. |
| `survey` | `spec-docs/architecture-map.md` (+ scaffold `tasks.json` on greenfield) | `/sdd-one:roadmap` when a brief is on disk (the map supplies the zones) ↳ or brownfield → `/sdd-one:specify <slug>`; greenfield → `/sdd-one:scaffold` |
| `scaffold` | the materialized skeleton (committed diff) + green smoke test | `/sdd-one:specify <slug>` |
| `specify` | `spec-docs/features/<slug>/spec.md` | `/sdd-one:clarify <slug>` ↳ or `/sdd-one:ux-flows <slug>` (zero §8 OQ — fast lane; no human-facing UI → `/sdd-one:design <slug>`) |
| `clarify` | `spec-docs/features/<slug>/spec.md` (tightened) | `/sdd-one:glossary <slug>` ↳ or `/sdd-one:ux-flows <slug>` (no human-facing UI → `/sdd-one:design <slug>`) |
| `ux-flows` | `spec-docs/features/<slug>/ux-flows.md` (flows + SCR inventory) | `/sdd-one:design <slug>` |
| `design` | `sad.md` (C4 §3/§5 + `target_surfaces`) + `adr/` | `/sdd-one:sequences <slug>` ↳ or `/sdd-one:data-model <slug>` (XS/S, no multi-step flow — fast lane) |
| `sequences` | `sad.md` §6 (flows) | `/sdd-one:data-model <slug>` ↳ or `/sdd-one:api <slug>` (XS/S, no schema change — fast lane) |
| `data-model` | `data-model.md` + staged `migrations/` | `/sdd-one:api <slug>` ↳ or `/sdd-one:screens <slug>` (XS/S, no contract change — fast lane; no UI surface → `/sdd-one:tasks <slug>`) |
| `api` | `contracts/openapi.yaml` (+ `events.md`, `api-sync-report.md`) | `/sdd-one:screens <slug>` ↳ or `/sdd-one:tasks <slug>` (no UI surface in `target_surfaces` — fast lane) |
| `screens` | `spec-docs/features/<slug>/screens.md` (+ `screens.pen` / Figma node-refs per tool) | `/sdd-one:tasks <slug>` |
| `tasks` | `tasks/` + `tasks.json` | `/sdd-one:plan-tests <slug>` ↳ then `/sdd-one:implement <slug>` |
| `plan-tests` | `test-plan.md` (or `spec.md` `## Test plan` for XS/S) | `/sdd-one:implement <slug>` |
| `implement` | the committed diff (code + tests) + `tasks/tracker.md` / `tasks.json` statuses (+ `spec-docs/roadmap.md` `Status: building`) | `/sdd-one:review <slug>` |
| `review` | `_review/review-<date>.md` (committed; + `spec.md` when a finding was deferred) | `/sdd-one:ship <slug>` (PASS) · `/sdd-one:implement <slug>` (CHANGES, no `/clear`) |
| `ship` | `CHANGELOG` + `spec-docs/roadmap.md` (each committed before the PR command) + the PR | **Done** — PR command/URL; merge is your call |
| `task` | the changed files + the task record (`task.md` in the work folder, or `spec-docs/tasks/<short-name>.md`) | **Done** — PR command; pushing and merging are your call. Ended early → the *Stopped* variant |
| `fix` | the changed files, the spec patch if any + the bug record (`bug.md` in the work folder, or `spec-docs/bugs/<short-name>.md`) | **Done** — PR command; pushing and merging are your call. In the middle of other work → the next step of that work. Ended early → the *Stopped* variant |
| `config` | `.claude/sdd-one.local.md` (the settings file itself is gitignored — the `.gitignore` patch is the only thing to commit) | resume your backbone stage — e.g. `/sdd-one:specify <slug>` |
| `classify-size` | `.size` + `.route` | resume — e.g. `/sdd-one:specify <slug>` |
| `design-system` | `spec-docs/design-system.md` | resume — e.g. `/sdd-one:ux-flows <slug>` |
| `glossary` | `CONTEXT.md` | resume — e.g. `/sdd-one:design <slug>` |
| `decide-adr` | `adr/NNNN-<title>.md` | resume — `/sdd-one:tasks <slug>` or `/sdd-one:plan-tests <slug>` |
| `roadmap` | `spec-docs/roadmap.md` | resume your backbone stage |

The `↳ or` cells above show the `standard`-route rendering; on `quick` the stage auto-skips (and
the `↳ or` inverts), on `full` the `↳ or` line is dropped — per the *Route-resolved* variant.

## Discipline

- **The block is the last thing printed — every run, no exceptions.** A skill that ends on prose
  without it has regressed.
- **Real paths, not descriptions.** «the SAD» is not reviewable; `spec-docs/features/<slug>/sad.md` is.
- **The next command is copy-ready** — `/sdd-one:<name> <slug>` in a fenced block, slug substituted.
- **`/clear` only where it's correct** — mandatory on a forward backbone handoff, omitted on a
  loop-back (you're iterating), optional after a utility.
- **Format canonical here** — a skill that hand-rolls its own block shape has duplicated the contract.

## Flow-aware handoff

Only for a run bound to a work ([`work.md`](./work.md)). Direct use follows everything above
unchanged, and the block format is the same in both.

- Record **before** printing the block ([`work.md`](./work.md) §Record step).
- *Run next* is printed word for word as the record's **Next step.** A terminal record has none:
  *Run next* is then the stage's usual suggestion, which runs outside the work.
- *What I did* gains one line per trailing commit,
  `- committed <sha> <stage>: <NNN__short-name> work-log`, and on the terminal stage
  `- work <NNN__short-name> finished`.

## Where each skill calls this

Every skill's final protocol step ends with: «emit the **stage-handoff block** per
[`handoff.md`](./handoff.md)» + its own next command from the table above. The format + variants live
here; the skill supplies only the run-specific content.
