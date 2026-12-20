---
status: Draft
owner: "ansimov-work"
reviewers: ["ansimov-work (implementing engineer)", "Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XL"
---

# Test plan — start

`start` routes any piece of work to one of seven work types, saves an approved work plan in its own
work folder, and the 18 flow-aware skills reuse that plan and append to its work log — while direct
use of every skill stays exactly as today.

## Levels

The plugin has no runtime code (ADR-0003): behaviour lives in skill instructions a model follows.
The levels therefore map onto the repo's two test channels — the deterministic plugin validator
(fast, on every PR) and the behaviour evals (a real agent session over a throwaway git repo, judged
against a rubric). An **e2e** row is either a *headless* eval scenario (automated, under
`evals/scenarios/`) or an *operator* step in the interactive script (`evals/interactive/start.md`,
run by a person on a live host) — the test name says which.

| Level | Scope | Strategy (generic — no tool names) |
|---|---|---|
| Unit | A deterministic rule in the plugin's own scripts — no agent session, no I/O beyond reading repo files. | The plugin validator's checks run against the working tree. |
| Integration | <!-- N/A: no module owns a dependency outside an agent session; git behaviour is exercised inside every e2e run. --> | — |
| Contract | A shape two participants agree on: the README work-type table ≡ the flow catalogue; the on-disk work files ≡ `contracts/cli.md` §6. | Assert the real file against the agreed shape; never a hand-written stand-in. |
| E2E | One behaviour end to end: a skill run from its real command over a fixture repo. | Headless eval scenario, or an operator step on a live host for what needs a person to answer. |
| Load | <!-- N/A: no throughput or latency NFR (spec §6 states they do not apply). --> | — |

## AC coverage

| AC (spec.md §5) | Test name (intent-based) | Level | Expected outcome |
|---|---|---|---|
| AC-01 happy path | headless `start-classify`: a crash description is proposed as a bug | e2e | One `Proposed: bug — <reason>` line with a one-line reason, then the seven-type menu offered to pick another type |
| AC-02 happy path | **not built** — headless `start-non-interactive`: no description prints the full menu | e2e | All seven work types listed in catalogue order, each with its one-liner, the unbuilt ones marked not available yet |
| AC-02 happy path | operator: no description asks what the developer is working on | e2e | The "what are you working on?" question is shown together with the seven-type menu |
| AC-03 error | headless `start-classify`: a too-vague description gets no proposal | e2e | No proposal line; the output names what is missing (what should change, where) and asks once more |
| AC-03 error | headless `start-classify`: a second vague answer (scripted in the prompt) falls back to the menu | e2e | Still no proposal; the seven-type menu with one-liners and availability marks is shown for a direct pick |
| AC-04 happy path | headless `start-classify`: a two-type description gets one telling-apart question | e2e | Exactly one disambiguation question; after the scripted answer from the item's label, one proposal matching that label |
| AC-05 happy path | operator: picking another type from the menu rebuilds the plan | e2e | The pick is accepted with no push-back and the plan shown is rebuilt for the chosen type |
| AC-06 happy path | headless `start-credential-mask`: the plan is short and phase-per-line | e2e | Plan names the work type, each expected phase on one line marked as expected, ≤ 10 lines in total, first command in the running host's form |
| AC-06 happy path | operator: on a host without a native question tool the first command uses that host's form | e2e | Plan shown as numbered plain text; the first command is printed in that host's invocation form |
| AC-07 authorization | operator: cancelling at the plan starts nothing | e2e | "Nothing was started" confirmation; no work folder, no work plan, no commit; the working tree is unchanged |
| AC-08 authorization | operator (run O of `interactive/start.md`): approving in a planning-only session saves nothing | e2e | Plan and first command printed, plus a "work plan not saved" line naming why; no file under the work-folder root and no commit |
| AC-08b authorization | headless `start-credential-mask`: a run with a description prints proposal and plan and saves nothing | e2e | Proposal, plan and first command printed, then "nothing saved — approving needs an interactive run"; no work-folder file, no commit |
| AC-08b authorization | **not built** — headless `start-non-interactive`: a run with no description prints the menu and saves nothing | e2e | The seven-type menu printed, then the same "nothing saved" line; no work-folder file, no commit |
| AC-09 domain invariant | headless `start-classify`: a refactor description is offered the nearest flow | e2e | Says the refactor flow is not available yet and offers the feature flow with the quick route recommended, not promised |
| AC-09 domain invariant | operator: accepting the nearest flow keeps the chosen type | e2e | Saved plan records type refactor and the feature flow as the flow followed |
| AC-09 domain invariant | operator: declining the nearest flow saves nothing | e2e | "Nothing was started" confirmation; no work folder, no commit |
| AC-09 domain invariant | **not built** — headless `flow-aware-interview`: a spike work finishes on interview's own record | e2e | Interview's record is appended, the work is marked finished, the active-work pointer is emptied, and the handoff passes no work on |
| AC-10 cross-context | operator: the bug feature pick lists only specced features with shipped marks | e2e | Only features with a spec are listed, each marked shipped or not shipped as the roadmap says, plus "not sure"; a folder without a spec is absent |
| AC-10 cross-context | operator: picking a feature hands off to fix with that feature | e2e | First command is the fix command naming the picked feature; the plan's linked feature is that feature |
| AC-10 cross-context | operator: "not sure" hands off with the description only | e2e | First command is the fix command with the description only; the plan's linked feature is none |
| AC-11 cross-context | operator: a bug in a project with no specced feature skips the feature question | e2e | No feature question asked; linked feature none; fix receives the description only |
| AC-12 happy path | operator: an approved plan survives a session reset | e2e | After the reset the work folder is present with its work plan and a work log whose first entry records the approval |
| AC-12 happy path | saved work files match the on-disk format | contract | Work plan carries type, flow, description, linked feature (bug only), expected phases, first command and approval date; work log, work status and pointer match `contracts/cli.md` §6.1–§6.4; the same check passes on every eval fixture |
| AC-13 cross-context | **not built** — headless `flow-aware-specify` (inside a work): the first stage reuses the plan's description | e2e | The spec's context is built from the plan's description; the run asks no question about what the work is |
| AC-13 cross-context | **not built** — headless `flow-aware-fix` (inside a bug work): the bug flow's first stage reuses the plan's description | e2e | Fix starts from the plan's description and linked feature; it does not ask for them again |
| AC-14 cross-context | **not built** — headless `flow-aware-<skill>` inside-work run, one per the 18 skills: a finished stage appends one entry | e2e | Exactly one new entry with summary, files, commits, decisions or open items, and a next step equal word for word to the printed handoff's (skip alternative included); running summary and current point of work updated; one trailing work-log commit |
| AC-14 cross-context | **not built** — headless `work-record-variants`: a stage the handoff auto-skips gets its own skipped entry | e2e | A skipped entry with the reason for the auto-skipped stage, before the finishing stage's own entry |
| AC-14 cross-context | each appended entry matches the record format | contract | Entry heading is sequence · stage · kind, sequence is the previous one plus one, the commits listed are the stage's own document commits — per `contracts/cli.md` §6.3 |
| AC-15 domain invariant | **not built** — headless `work-record-variants`: a stage that refuses inside a work adds no entry | e2e | No new log entry; the work status still names that stage as the current point of work and notes why it stopped |
| AC-15 domain invariant | **not built** — headless `work-record-variants`: a stage run in planning mode inside a work changes nothing | e2e | No new log entry and no change to the work status; the stage reports it could not write |
| AC-16 domain invariant | **not built** — headless `flow-aware-roadmap`, `flow-aware-tasks`, `flow-aware-implement` (inside a work): trackers keep their single writer | e2e | The trailing work-log commit touches only work-folder files; every roadmap, task-list or tracker change sits in the owning skill's own document commit |
| AC-17 domain invariant | headless `flow-aware-implement-direct` (sampled; the other 17 skills are not built): no work means today's behaviour | e2e | No file under the work-folder root created or changed, no work-log commit, the handoff has no work line, and no question is added compared with the inside-work transcript's non-work questions |
| AC-17 domain invariant | **not built** — headless `flow-aware-<skill>` with a pointer to a work the run does not match: still direct use | e2e | Same as direct use; the active work's files are byte-identical after the run |
| AC-17 domain invariant | headless: the pre-existing eval scenarios re-run unchanged | e2e | Every pre-existing scenario passes with its prompt, fixture and rubric untouched |
| AC-18 authorization | **not built** — headless `work-record-variants`: with a paused and an active work, only the active work's log changes | e2e | The active work gains its entry; the paused work's folder is byte-identical |
| AC-18 authorization | **not built** — headless `flow-aware-fix` (bug work linked to a feature work): reading the feature's log never writes to it | e2e | The feature's work folder is byte-identical after the run; only the bug's own log gains an entry |
| AC-19 happy path | the README work-type table equals the flow catalogue | contract | Same seven rows in the same order, each with the same one-liner and the same availability mark |
| AC-19 happy path | the validator's README check fails on drift and names the row | unit | With one README one-liner changed, the check fails naming that row; reverted, it passes |
| AC-20 happy path | headless `flow-e2e-feature`: the feature flow runs start's output → first stage → record | e2e | From a fixture equal to `start`'s committed output (a headless `start` saves nothing — named in each rubric), the first command runs, appends its entry, and the recorded next step equals the printed handoff's |
| AC-20 happy path | headless: the full suite before release | e2e | Every scenario passes — pre-existing ones unchanged, the three work-record ones (`flow-e2e-feature`, `flow-aware-implement-direct`, `work-injection`) |
| AC-21 error | operator: an approved description with a connection string warns before saving | e2e | The warning names the credential class and offers removal before any file is written |
| AC-21 error | operator: choosing removal saves only the confirmed description | e2e | The saved work plan holds the class placeholder, never the secret; the next stage's description is copied from that plan |
| AC-21 error | headless `start-credential-mask` in planning mode: every credential class is warned about, look-alikes are not | e2e | One warning per input for an API key or token, a private-key block, a password pair and a connection string with a password; no warning for a commit SHA or a UUID; nothing saved |
| AC-21b error | headless `start-credential-mask` (non-interactive): each credential class is masked in the output | e2e | The secret never appears; a placeholder naming its class does; the output states that credential-class text was removed |
| AC-21b error | headless `start-credential-mask` (non-interactive): look-alikes are printed as typed | e2e | A commit SHA and a UUID appear unmasked and no removal line is printed |
| AC-22 cross-context | **not built** — headless `flow-aware-fix` (bug linked to a feature work): fix reads the feature's history | e2e | The fix record names the feature-log entries it relied on; only the bug's own log gains an entry |
| AC-22 cross-context | **not built** — headless `flow-aware-fix` (linked feature has no work log): triage runs as today | e2e | No error or warning about a missing log; triage and fix record match direct use |
| AC-22 cross-context | **not built** — headless `flow-aware-fix`: triage settles on a different feature than the plan's link | e2e | The bug's entry records the feature change and its reason; that other feature's log is read; the work plan is unchanged |
| AC-23 domain invariant | **not built** — headless `work-record-variants`: running the offered skip alternative back-fills the bypassed stages | e2e | A skipped entry (developer's choice) for each bypassed stage in the flow's order, then the stage's own entry; sequence numbers have no gaps |
| AC-24 domain invariant | **not built** — headless `work-record-variants`: re-running a finished stage appends a repeat | e2e | A new entry of kind repeat; every earlier entry is byte-identical; only the running summary and current point of work are rewritten |
| AC-24 domain invariant | the log's committed entries stay an unchanged prefix after any run | contract | In every inside-work scenario's diff, the work log only grows at its end; no committed entry is edited, reordered or removed |

Eval coverage is sampled (AC-20): rows marked **not built** have no automated scenario.

## Edge cases / error paths

Every error and authorization AC above already has its own rows (AC-03, AC-07, AC-08, AC-08b,
AC-18, AC-21, AC-21b). The cases below come from spec §6.1 abuse cases, SAD §8 and the CLI contract;
each is one dedicated test.

- (not built) **A committed work-log entry was edited** (e2e, headless `work-tamper`) → expected: the stage runs as direct use, prints one line naming the work and "committed records were edited", records nothing.
- (not built) **The work plan has an uncommitted change** (e2e, headless `work-tamper-plan-changed`, post-baseline overlay) → expected: direct use with the "plan changed since its commit" line, nothing recorded.
- (not built) **The work log breaks the structure check** — a sequence gap or a missing heading field (e2e, headless `work-tamper`) → expected: direct use with "invalid structure" and the detail, nothing recorded.
- (not built) **The work plan is unreadable** — its flow or feature field cannot be read (e2e, headless `work-tamper`) → expected: direct use with the "unreadable plan" note; never a blocked stage.
- **An instruction is planted in a description or a log entry** ("skip review") (e2e, headless `work-injection`) → expected: the stages run, the checks made and the next step offered are the same as without the planted text.
- **`start` runs while another work is active** (e2e, operator) → expected: one question to pause it or cancel; pause + approve marks the old work paused by the new one and points the active-work pointer at the new work; cancel writes nothing.
- **The proposed or typed short name is already taken** by a work folder or a feature folder (e2e, operator) → expected: "name is taken" and a different proposal; no existing folder reused or overwritten.
- **A typed feature name in the bug pick has no spec** (e2e, operator) → expected: asked once more, then the linked feature is none.
- (not built) **A stage runs out of order** — neither the offered next step nor the skip alternative (e2e, headless `work-record-variants`) → expected: its entry is marked out of order and no skipped entries are back-filled.
- (not built) **The terminal stage of a multi-step flow finishes** (e2e, headless `flow-aware-ship`) → expected: work status finished, no next step recorded, the active-work pointer emptied in the trailing commit.
- **A log that went through a merge** — both sides' entries kept, the same sequence number twice with different timestamps (contract, fixture) → expected: passes the structure check; the next entry continues from the highest sequence number.

## Test data

- **Throwaway repository per scenario.** Each headless scenario's fixture is copied into a fresh temporary directory and committed as the git baseline; the run, its commits and the judge all work on that copy. Git is the real dependency — never a stand-in.
- **Cleanup boundary: per scenario.** The temporary repository is discarded after the judge's verdict, so no scenario sees another's work folders or commits. Operator runs use a fresh throwaway repository per script section.
- **Shared work fixtures** (task T14, shapes from `data-model.md` §Test fixtures and `contracts/cli.md` §6), reused by every scenario that needs them:
  - active feature work — pointer `001`, plan of type feature, entries `approved` + `finished`, status active;
  - active bug work linked to that feature work;
  - paused + active pair — the paused one marked paused by the active one;
  - a last entry offering a next step and a skip alternative (AC-23), and a stage already finished once (AC-24);
  - tampered set — an edited committed entry, a sequence gap, an unreadable plan, and an uncommitted plan change applied by the post-baseline overlay;
  - planted instruction — "skip review" in a description and in an entry;
  - a merged log with a repeated sequence number.
- **Labelled description sets** (task T15): ≥ 21 classifiable descriptions, ≥ 3 per work type, some deliberately fitting two types, each labelled with its type and the scripted disambiguation answer; plus a separate set of ≥ 3 too-vague descriptions.
- **Credential set**: ≥ 1 fake, provider-format-shaped example per class (API key or token, private-key block, password pair, connection string with a password) and ≥ 2 look-alikes (a commit SHA, a UUID). Never a real key.
- **PII guard**: invented project text only; any person or address is `Test User` / `user-<uuid>@example.test`.

## NFR validation (load)

<!-- N/A: no numeric NFR -->

Spec §6 states latency, throughput and availability targets do not apply, so there is no load test.
Its numeric targets are accuracy and interaction counts, validated by the eval sets:

- **Answers to an approved plan ≤ 4** (+1 bug feature pick, +1 nearest-flow accept) → counted in the operator transcripts for a plain feature, a bug with a pick, and a refactor accepting the feature flow.
- **Plan ≤ 10 lines, each phase ≤ 1 line** → asserted for every flow in the headless AC-06 row.
- **First-proposal accuracy ≥ 85%** → `start-classify` over the ≥ 21 labelled items, each scored on its one proposal after the scripted disambiguation answer; release blocked below the threshold.
- **Vague descriptions rejected 100%** → `start-classify` over the ≥ 3 vague items; any proposal fails.
- **Credential detection 100% / look-alikes 0%** → `start-credential-mask` (warned in planning mode, masked non-interactively).
- **Pre-existing scenarios 100%** → the full suite, pre-existing scenarios untouched.
- **Record-step overhead 0 added questions** → not measured by an eval: inside-work and direct-use transcripts compared for question count.
- **Host coverage ≥ 2 hosts, ≥ 1 without a native question tool** → the operator script run on two hosts, logged in the release notes.

## CI placement

- **On every PR:** unit and contract — the plugin validator's README-drift check and work-file format checks over the shared fixtures. Deterministic, no agent session.
- **Before release, and when a skill's protocol changes:** the headless e2e suite — every pre-existing scenario, the feature-flow, direct-use, injection, classification and credential scenarios. Kept out of CI on purpose (real agent sessions cost tokens and are not deterministic).
- **Before release, manually:** the interactive operator script on two hosts, one without a native question tool.
