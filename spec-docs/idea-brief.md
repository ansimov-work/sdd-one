---
status: Draft
owner: "ansimov-work"
updated_at: "2026-12-14"
depth: "medium"
---

# Idea brief — sdd-start

## 1. Raw idea

> the idea: this repository is a AI plugin repository with sdd flow, but in my opinion this is really good fit to a new projects (green field) or at least big feature in existing on - please confirm if I'm right.
> So, I want based on the existing skills and agents create some kind of universal framework what will fit to all developer needs.
> The expected workflow: starting with command "sdd-one:start", the framework should ask you what kind of task you want to inplement today and suggest chices like: epic, feature, task, after this will be analysed description of work and suggested the way of implementation as a plan with short, human readable and understandable frases (not verbose), after getting approvalse starting implementation but without unnecessary staps depends on work type, for example for ordinary development task the steps from original sdd flow can be significantly reduced and modified. But we still should keep high quality and invoke necessary validation / checks.
>
> So, I want to implement a few flows depends on type of work.
> The task description can pe provided from the biginning and framework should suggest what type of flow more suitable for it (like identify if this feature with potentially a few technical tasks inside) of another type.

## 2. Problem

Running sdd-one on an ordinary, small development task takes too many steps (owner-reported,
from real use; which stages and the time cost were not itemized). The cause is visible in the
source: even the `quick` route keeps a mandatory floor of
`specify → design → tasks → implement → review → ship`, and `design` walks all 12 Arc42
sections even at XS (source-verified, §6 ledger). There is also no single entry point: the
user must already know whether to start with `roadmap` (epic), `specify` (feature) or `fix`
(bug) (source-verified).

Desired observable outcome (owner-reported): one entry command that takes a work description,
proposes the fitting flow (epic / feature / task …), shows a short plain-language plan, and after
approval implements through only the stages that work type needs, still running the validation
and checks needed to keep quality high.

## 3. Users

- **Developers using sdd-one** on any supported host (Claude Code, Codex, Cursor, OpenCode,
  Copilot) for everyday work, from a single task up to an epic or a new project. The owner is
  one such user and reported the friction (owner-reported). Other users' experience was not
  gathered (unknown).
- **Plugin maintainers.** They own the new skills, the README flow docs and the evals, and carry
  the added maintenance of parallel lightweight skills (assumption: same people as the owner).

## 4. Why now

No external trigger or deadline was established. The motivation is the owner's own experience:
small tasks take too many steps in the current pipeline (owner-reported).

## 5. Out of scope

- **Changing the contracts of existing skills** (`specify`, `design`, `tasks`, `implement`,
  `review`, `fix`, `roadmap`, `survey`, `scaffold`). Owner decision: new flows get new skills
  where needed instead. The feature flow therefore keeps today's floor; lowering it is not
  part of this work.
- **A bare `/sdd-one` command** is not required. `/sdd-one:start` is the entry point; bare
  form only if it proves possible (§8).
- **Implementation design** (skill file layout, log format, the classification heuristic)
  belongs to specify/design, not this brief.

Existing constraints to preserve (source-verified): multi-host support with per-host invocation
names (`skills/_shared/tool-adapters.md`); English-only pipeline documents and the
write-as-you-go / commit-per-document contract (`skills/_shared/write-and-commit.md`).

## 6. Risks

Weakest consequential assumption first. Critique: independent clean-context `devils-advocate`
(interview mode), 3 findings; the failure scenarios are hypothetical, the cited contract lines are
observed. Interviewer re-checked a subset of citations (marked ✓).

1. **Reuse without contract changes (F1).** The new task/refactor/spike flows assume they can reuse
   `implement`, `review` and `fix` as they are. Those skills hard-require feature-chain artifacts.
   So either the mini-record imitates `spec.md` + `tasks.json` (rebuilding the floor the task flow
   removes), or their gates and trace rules change, which touches the feature flow and the evals
   too. Costly to reverse once flows ship.
2. **Quality through clean context vs. an XS plan kept only in chat (F2).** Clean-context agents
   see only their prompt and must re-read the source of truth themselves. With an XS plan kept
   only in chat, a "clean-context review" checks the orchestrator's paraphrase of the plan.
   Subagents cannot nest, so `start` (the lead) has to own fan-out. On hosts without named agents,
   review silently becomes a same-context self-check.
3. **One-session chaining vs. the handoff contract and existing trackers (F3).** Each reused skill
   ends by telling the user to `/clear` (mandatory) and run the next command. Chaining them
   mid-flow contradicts that, unless an "in-flow" handoff variant exists. A new progress log next
   to `tasks.json` / `tracker.md` / `roadmap.md` (which `implement` keeps under a "one writer" rule)
   needs a declared role: mirror or source of truth.
4. **Misclassification of work type.** `start` may route work to the wrong flow (e.g. a feature
   treated as a task). No validation mechanism is defined yet (assumption; not investigated).
5. **Scope breadth.** Three new flows plus a router, orchestration and state tracking is a large
   first version (assumption; the owner chose all work types).

| Claim / question | Class | Source / origin | Finding / limit |
|---|---|---|---|
| Small tasks take too many steps in sdd-one | owner-reported | owner, this interview | Stages and time not itemized |
| `quick` route still requires specify→design→tasks→implement→review→ship; design walks 12 Arc42 sections at XS | source-verified ✓ | `skills/_shared/size-matrix.md`, Routes "Never skippable" + "SAD size behaviour" | — |
| No single entry point; epic/feature/bug use different skills | source-verified ✓ | `README.md` pipeline table; `skills/roadmap`, `skills/specify`, `skills/fix` | — |
| Skills invoked `/sdd-one:<name>` (Claude Code, Copilot CLI), `$sdd-one-<name>` (Codex), `/sdd-one-<name>` (Cursor/OpenCode) | source-verified ✓ | `skills/_shared/tool-adapters.md` invoke row | Bare `/sdd-one` not checked |
| `implement` hard-refuses without `tasks.json` | source-verified ✓ | `skills/implement/SKILL.md:29` | — |
| `fix` triages by grepping `spec.md` §5 | source-verified ✓ | `skills/fix/SKILL.md:41` | — |
| `reviewer` must read `spec.md` §5 itself, never a paraphrase | source-verified ✓ | `agents/reviewer.md:18-21` | — |
| `/clear` mandatory on forward handoff | source-verified ✓ | `skills/_shared/handoff.md:20,42,79` | — |
| Subagents see only their prompt; cannot spawn subagents | source-verified ✓ | `skills/_shared/agent-roster.md:104,107` | — |
| `review` needs spec §4/§5 + sad §6 trace; status files have "one writer" rule | source-verified (critic) | `skills/review/SKILL.md:27-33`; `skills/implement/references/tdd-loop.md:99-107` | Not re-checked by interviewer |
| Inline fallback on hosts without agents is a self-check, not independent | source-verified (critic) | `skills/_shared/tool-adapters.md:61` | Not re-checked by interviewer |

## 7. Recommendation

**Direction.** Add a single entry skill, `start`. It takes an optional work description,
proposes one of seven flows (epic, feature, bug, new project, task, refactor, spike) with a
one-line description of each, shows a short plain-language plan, and after approval runs the flow.

- The four existing flows route to today's skills unchanged.
- Task, refactor and spike are new flows built from new lightweight skills.
- Every step that benefits from it runs in a clean context and hands over through md files.

**Intended observable result.** On an ordinary task, a developer runs `/sdd-one:start`, approves
a short plan and gets tested, independently reviewed code. They skip spec → 12-section design →
tasks, and the progress log shows where they are.

**Major trade-off (accepted).** Parallel lightweight skills leave the existing ones and the
feature flow untouched, but there are now two TDD/review paths to maintain, and they can drift.

**Rejected alternatives.**
- "Flow mode" inside existing skills: changes the feature flow's contracts and evals.
- Task record mimicking `spec.md` + `tasks.json`: rebuilds the ceremony the task flow removes.
- A router-only `start`: leaves the friction in place.

Owner-accepted decisions:

- **Task record: always on disk (revised).** Every task, including XS, writes a short handover md
  (plan + acceptance criteria), so clean-context agents read a file, not a paraphrase. This
  replaces the earlier "XS stays in chat only, decide by size" decision.
- **Entry point.** The skill is `start`, invoked with no arguments (it asks what to work
  on) or with a free-text work description (it proposes the fitting flow). Per host this is
  `/sdd-one:start` (Claude Code, Copilot CLI), `$sdd-one-start` (Codex) and `/sdd-one-start`
  (Cursor, OpenCode, Copilot file install). A bare `/sdd-one` is the owner's preferred form if
  it turns out to be possible (see §8).
- **First-version work types (all accepted):** epic → existing `roadmap`; feature → existing
  `specify` chain; bug → existing `fix`; new project → existing `survey` + `scaffold`; task →
  **new** lightweight flow; refactor and spike → **new** flows. So three new flows plus routing
  to four existing ones.
- **Orchestration: hybrid by flow.** Short flows (task, bug, small refactor) run end-to-end in
  one session after plan approval; long flows (feature, epic, new project) show the plan and the
  first command, then keep the existing per-stage handoffs. Owner addition: **quality is the top
  priority even for small tasks**, so a short flow must still be able to run heavy activities
  (e.g. test-writing, implementation, review) in a clean context, handing details over through
  md files rather than a growing chat context.
- **Flows are compositions.** Each work type has its own named flow. A flow may reuse any
  existing skill as a step or define its own flow-specific steps. Every flow is documented in
  the README and briefly described in the `start` choice menu.
- **Progress tracking.** The agent tracks which step of which flow the developer is on and
  its state, and logs the work done and progress to a brief, human-readable md log file.
- **Reuse model (answer to risk 1).** Create new skills wherever a flow needs them, rather than
  bending existing skill contracts. Quality is the highest priority: whenever handing work over
  through an md file and continuing in a clean session makes sense, the flow must do so.
- **Progress log role.** The flow log is the source of truth for state only in the new flows.
  Where a flow hands off to existing skills, it only mirrors `tasks.json` / `tracker.md` /
  `agent-docs/roadmap.md` and never becomes a second writer.

**Outcome: ready-for-roadmap.** This covers several independently shippable pieces. Suggested
roadmap steps: the `start` router + menu, the task flow, the refactor flow, the spike flow, and
the README flow docs. Risks 2–5 (§6) become constraints for those steps. §8 has no blocking
unknown. Next action: `/sdd-one:roadmap`.

## 8. Open questions

| Unknown | Consequence | Blocking? | Verification action | Owner |
|---|---|---|---|---|
| Can a host invoke a bare `/sdd-one` (plugin name, no skill) in Claude Code / Copilot CLI? | Only the command's spelling; `/sdd-one:start [description]` works either way | Nonblocking | Check the Claude Code plugin docs or try it in a test install | ansimov-work |
| Which pipeline stages felt unnecessary on a small task, and how long it took | Sizing of the task flow's savings; success can't be measured without a baseline | Nonblocking | Time one ordinary task through today's quick route vs. the new task flow | ansimov-work |
| How `start` validates its work-type proposal (misclassification, §6 risk 4) | A feature run as a task skips needed design work | Nonblocking (owner approval of the plan is the current check) | Define classification signals and a re-route path in the router's spec | ansimov-work |
| Can the lead session chain skills in-flow on each host, and what is the "in-flow" handoff (§6 risk 3)? | Per-host loss of clean-context review; contradictory `/clear` instructions | Nonblocking for roadmap; blocking for the task-flow spec | Prototype one task-flow run in Claude Code and one host without named agents | ansimov-work |
| Drift between the new lightweight skills and `implement` / `review` | Two quality bars over time | Nonblocking | Decide in design whether they share references (`_shared/`) | ansimov-work |
