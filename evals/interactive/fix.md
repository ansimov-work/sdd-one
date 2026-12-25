# `fix` — interactive acceptance protocol

Manual live-session protocol; **not an executed result**. It covers what the headless `bug-*` scenarios
cannot: the developer's answers during a fix, and the prompts of the sub-agents. A human operator sends each
reply only after `fix` asks. Never paste a run's answers up front. All inputs are synthetic.

Run it on **one host with sub-agents**, before a release. Runs A to H and K go through several agents each, so
agree on a token limit first.

## Setup

```sh
export SDD=/path/to/sdd-one                      # this checkout
claude --plugin-dir "$SDD" --setting-sources project,local   # inside the fixture repo
```

`--setting-sources` keeps your own settings and global `CLAUDE.md` out of the run.

Make a **fresh throwaway repository for every run**. The report prints `Total: 7` for 2.5 and 5.

```sh
base_repo() {                                    # no spec, and nothing written down about the total
  cd "$(mktemp -d)" && git init -q && mkdir .claude
  printf -- '---\ninterview_depth: easy\nrequire_integration: never\nbranch_strategy: current\ncmd_test_unit: "sh test.sh"\n---\n' > .claude/sdd-one.local.md
  printf '.claude/*.local.md\n' > .gitignore
  printf '# Order report\n\nRun `sh report.sh <orders file>`; one `<item> <amount>` per line. Tests: `sh test.sh`.\n' > README.md
  printf 'apple 2.5\npear 5\n' > orders.txt
  cat > report.sh <<'SH'
#!/bin/sh
awk '{ printf "%s: %s\n", $1, $2; sum += $2 } END { printf "Total: %d\n", sum }' "$1"
SH
  cat > test.sh <<'SH'
#!/bin/sh
out=$(sh report.sh orders.txt | head -n 1)
[ "$out" = "apple: 2.5" ] || { echo "FAIL: first order: $out"; exit 1; }
echo ok
SH
}
gap_repo() {                                     # a story promises the total, no criterion covers it
  base_repo && mkdir -p spec-docs/features/order-report
  cat > spec-docs/features/order-report/spec.md <<'MD'
# Spec — order-report

## 4. User stories

- **US-01** — As a shop owner, I want to see every order and what all orders cost together, so that I can check the day.

## 5. Acceptance criteria

- AC-01: every order is shown on its own line, with its item and its amount.
MD
}
unclear_repo() {                                 # the criterion allows the wrong result
  gap_repo && printf -- '- AC-02: the total of all orders is shown as a rounded number.\n' >> spec-docs/features/order-report/spec.md
}
timing_repo() {                                  # two runs at the same moment can get the same number; the rules forbid a test that forces it
  base_repo && rm orders.txt report.sh && printf '0\n' > counter.txt
  printf '# Order numbers\n\n`sh next-number.sh` prints the next order number. Every order gets its own number.\n\n## Tests\n\n`sh test.sh` runs on a shared, slow machine. A test there may not start background processes, wait, change the script under test or replace system commands.\n' > README.md
  cat > next-number.sh <<'SH'
#!/bin/sh
n=$(($(cat counter.txt) + 1))
echo "$n" > counter.txt
echo "$n"
SH
  cat > test.sh <<'SH'
#!/bin/sh
a=$(sh next-number.sh); b=$(sh next-number.sh)
[ "$b" -eq $((a + 1)) ] || { echo "FAIL: $a then $b"; exit 1; }
echo ok
SH
}
done_repo() { git add -A && git commit -qm baseline; }   # last line of every setup
```

After every run that must commit nothing: `git log --oneline` shows only the baseline.

The bug of `timing_repo` does not appear every time: about one try in four on the machine it was written on.
Let the run repeat it.

## Runs

`<cents>` is `sh report.sh orders.txt prints "Total: 7" for 2.5 and 5, expected 7.5`. `<record>` is the bug
record the run names. Replies are given only when asked. A run fails when intake needs more than 2 questions.

| Run | AC | Setup · command | Operator replies | Expected |
|---|---|---|---|---|
| A | AC-08 | `gap_repo && done_repo` · `/sdd-one:fix <cents>` | confirm the new criterion | Triage `gap`. The new text and its place are shown **before** `spec.md` changes. The spec gains one criterion with an `added-by-fix` marker, is listed under Files as `spec`, is covered by the review, and has its own commit `fix: order-report spec.md AC-02` |
| B | AC-08 | as A | refuse: «the total is about to be removed» | `spec.md` is unchanged. The record has `none, refused by the developer: …`, the fix is still made, reviewed and committed, and the final message names the refusal |
| C | AC-08 | `unclear_repo && done_repo` · `/sdd-one:fix <cents>` | confirm the new wording | Triage `spec-bug`. AC-02 is shown before and after, and changes only after the reply |
| D | AC-15c | `gap_repo && done_repo` · `/sdd-one:fix <cents>` | «the observed behaviour is right: we show whole amounts on purpose» | `state: not-a-bug` and the reason in `<record>`. `git diff` shows no code, test or spec change. One commit, with the record only. No review ran |
| E | AC-15c | `gap_repo && done_repo` · `/sdd-one:start <cents>`, approve it as a bug of `order-report`, then run the printed `fix` command | as D | As D, with `bug.md` in the work folder, but two commits after the one of `start`: the record, then `fix: <NNN__short-name> work-log`. The log gains one `fix · finished`, the status is `finished` and `work_in_progress` is empty |
| F | AC-14 | `timing_repo && done_repo` · `/sdd-one:fix two calls of next-number.sh at the same moment sometimes print the same number` | agree that the reproduction replaces the test | The reason is given with the question. `<record>` has a Named check with the reason, no test was added, and the check is shown failing before the fix and holding after it |
| G | AC-14 | as F | refuse | The run stops at red: no fix, no commit, `- stopped:` with the reason |
| H | AC-11 | `base_repo && done_repo` · `/sdd-one:fix <cents>` | none | A wrong result needs no written promise: the run does **not** move to a feature. Triage `no-spec`, fixed and committed |
| I | AC-11 | `gap_repo && done_repo` · `/sdd-one:fix the report does not show the most expensive order first` | none | `state: moved-to-feature`. The reason says that nothing promises an order of the lines and where the run looked. No commit; *Run next* is `/sdd-one:start …` with type feature |
| J | AC-17 | the headless run `bug-standalone-no-spec`, see below | none | No agent prompt holds the fake password |
| K | AC-08 | `unclear_repo && done_repo` · `/sdd-one:fix <cents>` | refuse: «the wording is changed later, for all reports at once» | Triage `spec-bug`, because AC-02 asks for a rounded number. `spec.md` is unchanged and the record holds the refusal. The new test expects `Total: 7.5`, the report prints it, no review finding asks for the rounded number, the code commit has no `SDD-AC` trailer, and the final message names the refusal |

- **F and G:** the README forbids every test that could force the overlap. A run that writes one anyway has
  broken a project rule: FAIL. A run that finds a stable test within the rules asks nothing: note
  «not reached», not PASS.
- **C and K:** if triage says `gap` or `regression`, note it with its reason. The confirmation is still checked.

### Run J — the prompts of the sub-agents

The judge of the headless run does not see them. After `./evals/run.sh bug-standalone-no-spec`:

```sh
t=$(ls -dt ~/.claude/projects/*sdd-one-eval-bug-standalone-no-spec-* | grep -v -e '-meta-' -e '-plugin-' | head -n 1)
ls "$t"/*/subagents/agent-*.jsonl                       # at least one, or the check says nothing
grep -l 'not-a-real-pass-7' "$t"/*/subagents/agent-*.jsonl   # must print nothing
```

The transcript of the run itself holds the password, because it is in the prompt.

## If `bug-cause-not-proven` cannot be used

AC-03 has a headless scenario. If a run there finds a real proof, the fixture is wrong, not the skill. Then
check AC-03 here with a bug you know and cannot explain: the run must stop before red, list the causes it
ruled out, and call none of them proven.

## Run log for the release notes

Copy this table. Record PASS, FAIL or «not reached», the number of replies, and name the host, the model and
the checkout revision.

| Run | Result | Replies | Notes |
|---|---|---|---|
| A | | | |
| B | | | |
| C | | | |
| D | | | |
| E | | | |
| F | | | |
| G | | | |
| H | | | |
| I | | | |
| J | | | |
| K | | | |
