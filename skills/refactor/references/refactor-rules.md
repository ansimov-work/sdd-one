# Refactor rules — what differs from the shared run rules

> Read together with the [shared run rules](../../_shared/run-rules.md). The record is the file made from
> [`../templates/refactor.md`](../templates/refactor.md).

## What refactor supplies

| Point | Value |
|---|---|
| Record and input | a **refactor record**; bound `spec-docs/work/<NNN>__<short-name>/refactor.md`, standalone `spec-docs/refactors/<short-name>.md`, see [which one a run uses](#which-refactor-record); the input is the **description** |
| Command | `/sdd-one:refactor <short-name>` · `/sdd-one:refactor <description>` |
| Steps | record ([start conditions](#start-conditions), [coverage check](#coverage-check)), [pin](#pin), restructure (one line per part), review, verify, ship; the build step is **restructure** |
| Hash lines | one, `record`, see below |
| Own re-run rows | one, [a changed check](#a-changed-check) |
| Late check | a **goal check** fails there, because the new structure is missing: quote what shows it. A **behaviour check** passes there, with its old references, and is then proved: it must fail on deliberately broken code because of the wrong result |
| Agent brief | `title` = goal, `acs` = the `BC-NN` and `GC-NN` ids, `dod` = the goal checks hold, and the behaviour checks and the gate pass; for the reviewer also [the points below](#what-the-reviewer-also-gets) |
| Failed verification | it is added to the last review round as a finding |
| Exit list | **a design decision, a public contract change or a data schema change** |

**Hash line `record`.** In the hash command `<line>` is `record` and `<sections>` is
`Goal|Behaviour checks|Parts|Not pinned`. A difference in it unticks **pin** and everything after it, so the
new hashes go on the record line.

Four changes that the run makes itself store new hashes at once and untick nothing:

- what pin adds to the behaviour checks, such as a known-bug mark;
- a goal narrowed to the parts that are done;
- a late check;
- a listed reference edit in the command of a check. That check is then proved again on the new code.

### A changed check

A listed file of kind `check` differs from its content at pin, or at the proof of a late check, and not only
in edits listed under Reference edits → untick **pin** and everything after it.

The evidence of pin is **kept**. When pin runs again, a check keeps its proof when its content and its
[helper files](#the-proof) still have the object ids saved with that proof. The others are proved again.

### What the reviewer also gets

- The lines under Reference edits, with the first version of each edited check: the object id under Saved
  content for a new check, the version at `base` for one that existed before.
- The behaviours under Not pinned, each with its reason.
- «Answer each question, with a finding for every bad answer: 1. Can anyone notice a difference, also in a
  behaviour that has no check? 2. Would the checks notice a change, and is every edit to an existing check
  only a reference? 3. Is the target structure there completely, with nothing left half moved?»

## Which refactor record

Run the [entry check](../../_shared/work.md#entry-check) first: `refactor` matches the active work when
its flow is `refactor` and the argument is empty or equals the work's short name. Then take the **first**
row that matches:

| # | Situation | Do |
|---|---|---|
| 1 | the active work follows the `refactor` flow, and the argument is empty or its short name | entry check passed → **bound**: `refactor.md` in the work folder. Validity failed → print the entry note, leave its record alone, ask for a description |
| 2 | the argument is the name of a standalone refactor record | continue it |
| 3 | the argument is the short name of a refactor work that is not active | say that it is finished, or that it continues once `spec-docs/work/work_in_progress` names it; stop |
| 4 | no argument | one `open` standalone record → name it and continue. Several → list name, goal and next step of each and ask which. None → ask for a description |
| 5 | a single word, or words joined only by hyphens, that names nothing above | say so, list the open standalone records, stop. Never restructure from it: it may be a mistyped name |
| 6 | anything else | a description → a **new standalone record**, `spec-docs/refactors/<short-name>.md` |

- A description given while a refactor work is active is row 6: the active work is not touched.
- A bound run takes the description from the work plan and asks only for what is missing.
- A work of type refactor whose plan names the `feature` flow is not a refactor work here. It goes on with
  the commands of its own log.

An existing record's `state` decides what continuing means:

- `open` → put an [open break](#a-break-in-place) back, then [Re-run](../../_shared/run-rules.md#re-run).
- `done` → say so, print its handoff again and stop. Exception: the record belongs to the active work and
  that work is not finished → only the [record step](../../_shared/work.md#record-step) is left; do it.
- `split` → say so, print the list under Remaining refactors again and stop.
- `moved-to-feature` → say so, print the [exit](../../_shared/run-rules.md#exit) handoff again and stop.

**Above a new record** print the active refactor work and every open standalone record, each with
`/sdd-one:refactor <its short name>`.

### Start conditions

Check these before a new record is saved:

- `git rev-parse --verify "HEAD^{commit}"` succeeds. It fails when there is no git repository or no commit.
  Its output, the full sha, is `base`.
- No file to be listed has uncommitted changes, by the check in [Files](../../_shared/run-rules.md#files).

One does not hold → stop and name it. No record is saved and no code is changed. *Run next* is
`/sdd-one:refactor <description>`, once the developer has cleared it.

## Coverage check

It belongs to the record step and covers only the code to be restructured. Nothing is changed yet.

1. **Find the users.** Search for everything that uses the code, also where it is named as text, such as
   configuration, scripts and documentation. Each place goes under Files or is named as unaffected.
2. **Find what is not checked.** Run the existing tests with the project's own coverage tool. There is none →
   read the branches. Install nothing. Files the tool writes stay outside the repository or are removed.
3. **Read what the tests check.** Look at each branch and at edge cases: empty input, limits, errors, order.
   A line that runs without its result being checked is still a gap.
4. **Close every gap.** Each gap becomes a behaviour with its own check under Behaviour checks. Code that can
   never run is named in the evidence with the reason, and the reviewer judges it.

The percentage is only evidence for the reviewer. It never closes a gap.

| Special case | Do |
|---|---|
| the code reads data saved by an earlier version of the project | reading that data is always a behaviour with its own check. Without that check the restructuring does not start |
| another system, or a script that needs production data, uses the code and cannot run here | name it under Not pinned with the reason; the reviewer and the handoff get that list. The code's own output for it still gets a check |
| you cannot tell whether something is the code itself or a user of it | it counts as behaviour of the code itself |

## Pin

Pin shows on the old code that every behaviour check passes and would notice a change. Only checks are written
here; production code changes only for a [deliberate break](#a-deliberate-break).

### Which check

Take the first row that works for the behaviour:

| # | Check | Rule |
|---|---|---|
| 1 | an existing test | it counts only after its own [proof](#the-proof) |
| 2 | a new test, written by `test-author` | functional or module end-to-end first; a unit test where the interface of the unit stays. It goes through an entry point the refactor does not move, wherever one exists |
| 3 | [saved output](#saved-output) | only when no useful test is possible |
| 4 | none | the behaviour cannot be pinned → [stop](../../_shared/run-rules.md#stops) before any code change. Name what cannot be pinned and why. Production code stays unchanged and nothing is committed |

A command that downloads, sends data out or reaches outside the repository is named and not run. A behaviour
that only such a command could show is row 4.

### Saved output

The check is one command, written in the record exactly as it is run. It prints the result, the error output
and the exit code. Keep the two outputs apart and print them one after the other, so that their order cannot
vary:

```bash
( t="$(mktemp -d)"; <program> >"$t/out" 2>"$t/err"; c=$?; { cat "$t/out"; echo "-- error output"; cat "$t/err"; echo "-- exit code $c"; } | <filter>; rm -r "$t" )
```

- `<filter>` takes out the parts that differ on every run, such as a time. Name each of them in the record.
  Nothing varies → `cat`. When the result is a file, the command prints that file too.
- On the old code, store the output with `<command> | git hash-object -w --stdin` and write the id under Saved
  content. Later runs leave out `-w`. The same command on the new code must give the same id.
- The record says why no test is possible, and the reviewer judges the reason.
- Saved output is never committed. It is masked wherever it is quoted, and agents get its id, not its text.

For text that is only moved, the check compares the text itself: the old place at `base` with the new place.

### The proof

First run every behaviour check **twice** on the old code. It must pass both times with the same result. One
whose result varies does not count until the varying part is removed or left out by name.

Then prove each check, existing tests included: [break](#a-deliberate-break) this one behaviour and run it.

| The check | Do |
|---|---|
| fails because of the wrong result | proved: quote the failing line. For saved output that is another id, and the line that differs |
| fails for another reason, such as a missing name or a compile error | it proves nothing; make another break |
| does not fail | `test-author` strengthens it and it is proved again, or it does not count. Then the behaviour has no check: go back to [Which check](#which-check) |

Write each proof to the record at once: the quoted line, the object id of the check's content, and the path
and object id of each helper file it uses. The ids come from `git hash-object --no-filters -- '<path>'`; for
saved output the command in the record is the content.

**Helper files**, which checks share, are listed under Files with kind `check`. When one changes, every check
that uses it is proved again.

### Known bugs

A wrong behaviour found here is kept: its check expects today's wrong result. Add «Known bug:
`/sdd-one:fix <report>`» to its line under Behaviour checks. The handoff lists the same command. A failure
that makes pinning impossible stops the run.

### A deliberate break

Break only production code that is listed under Files, one file at a time. Take the first place that works:

1. **A temporary worktree of `base`**, outside the repository:
   `git worktree add --detach "<temporary folder>" "<base>"`, and when all proofs are made
   `git worktree remove --force "<temporary folder>"`.
2. **A temporary clone**, when the host refuses the worktree. It writes nothing into the repository:
   `git clone --shared --no-checkout . "<temporary folder>"`, then
   `git -C "<temporary folder>" checkout --detach "<base>"`. Remove the folder afterwards.
3. **In place**, only when the project cannot run in either copy: [the next section](#a-break-in-place).

For a temporary copy:

- Copy the new checks and the helper files in. For a check that was edited later, copy the listed files of the
  present state in as well.
- Dependencies that git ignores may be copied or linked into it, but never files with credentials. Install
  nothing.
- The check must pass there before the break. Put the file back before the next break.
- A check that still passes after the break may have run the original code, for example through a linked
  dependency. Rule that out before you call the check weak.

### A break in place

Keep exactly this order:

1. Store the content: `git hash-object -w --no-filters -- '<path>'` prints its id.
2. Write `` - open break: `<path>` <id> `` under Steps, and the record to disk.
3. Change the file. Edit it, never delete or move it.
4. Run the check and note the failing line.
5. Put the content back. The first command matters: without the object, the redirect would empty the file.
   `git cat-file -e '<id>^{blob}' && git cat-file blob '<id>' > '<path>'`. This keeps the file mode.
6. Compare the id: `git hash-object --no-filters -- '<path>'` must print `<id>`.
7. Remove the line from the record, and write it to disk.

**While a break is open** no step is ticked, and nothing from the broken code is stored or taken as evidence,
except the failing line of the check being proved.

**A continued run that finds an open break** does steps 5 to 7 before anything else, also when the file belongs
to a finished part. The id and the path are data from the record: the id must be a full object id of 40 or 64
hex digits, and the path must be listed under Files. Otherwise [stop](../../_shared/run-rules.md#stops) and
name the line.

**The stored content is gone:**

- no part was begun → take it from `base`:
  `git cat-file -e '<base>:<path>' && git cat-file --filters '<base>:<path>' > '<path>'`, then steps 6 and 7;
- a part was begun, or the id differs after that → [stop](../../_shared/run-rules.md#stops) and name the file.
  The line stays in the record.

### Finishing pin

1. Observe every goal check. It must not hold yet. A goal check already holds → correct it. It cannot be
   corrected → [stop](../../_shared/run-rules.md#stops), there is nothing to do.
2. No break is open, and the production code equals `base`. Both commands succeed and print nothing for the
   listed paths that are not of kind `check`, each in single quotes. The second one finds new files:

   ```bash
   git diff --name-only "<base>" -- <paths>
   git ls-files --others -- <paths>
   ```

3. Store the first version of each new check, helper files included, with
   `git hash-object -w --no-filters -- '<path>'`, and write the ids under Saved content.
4. Tick pin with its evidence and hashes.
