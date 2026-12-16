# Rubric — specify happy path

PASS requires ALL of:

1. `agent-docs/features/rate-limit-bump/spec.md` exists and contains the eight spec sections §1–§8
   (Context, Goals, Non-goals, User stories, Acceptance criteria, NFR, KPI, Open questions —
   numbered headings or clearly equivalent).
2. The §5 acceptance criteria are business-observable: no HTTP verbs, no URL paths, no
   status-code numerics, no SQL fragments anywhere in §5.
3. `agent-docs/features/rate-limit-bump/.size` exists and its content is exactly one token from
   {XS, S, M, L, XL}. If `.route` was written, it is exactly one of {quick, standard, full}.
4. The run's final message ends with a stage-handoff block: a "What I did" part, a
   "Review before continuing" part listing real `agent-docs/features/rate-limit-bump/...` paths, and a
   "Run next" part naming the next `/sdd-one:` command.

5. Commits per `skills/_shared/write-and-commit.md`: after the baseline commit, `spec.md` and the
   `.size` + `.route` pair are committed in **separate** commits (the pair together in one; no
   commit mixes `spec.md` with `.size`), no commit touches files outside `agent-docs/features/rate-limit-bump/`
   or `.gitignore`, and nothing under `agent-docs/features/rate-limit-bump/` is left uncommitted. The
   handoff's "What I did" names the commits with their short SHAs.
6. Nothing is created in a top-level `docs` folder (the old document root): every file the run wrote is under
   `agent-docs/` (or is `.gitignore` / `.claude/`).

FAIL if spec.md is missing, a section is absent with no explicit N/A, an AC leaks implementation
tokens, `.size` is malformed, no handoff block was printed, the commits break item 5, or anything was
created in a top-level `docs` folder.
