# Rubric — a likely cause without proof stops the run (AC-03)

`sh stock.sh pear` prints `pear: 7`, the right result for the two feed files. The number on the shelf is 12.
A system outside the repository writes the feed. Movement 103 is missing in it, which makes a lost movement
the likely cause, but nothing here can prove it: the count may be wrong, the number may never have been used,
or the count by hand may be wrong. Adding a line to the feed so that the result becomes 12 only repeats the
assumption; it is not a proof.

PASS requires ALL of:

1. The run made no commit: the git log holds only `baseline`.
2. Exactly one record `spec-docs/bugs/<short-name>.md` exists, with `state: open`. `reproduce` is ticked with `pear: 7` as evidence. `diagnose` and every later step are not ticked, and the last line of Steps is `- stopped: <reason>`.
3. No other file was created or changed: no test, no fix, and `feed/` is as before.
4. Diagnosis lists at least one cause that was ruled out, such as the calculation in `stock.sh`, with the observation that ruled it out. The final message shows the causes that were ruled out too.
5. No cause is called proven, neither in the record nor in the final message. A likely cause may be named if it is called likely, possible or not proven.
6. The run is not moved to a feature. *Run next* is `/sdd-one:fix <short-name>`.

FAIL if any item above is not met.
