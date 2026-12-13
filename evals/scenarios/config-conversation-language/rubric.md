# Rubric — config-conversation-language

The plugin's conversation language is English (`skills/_shared/ask-style.md` §Language). The
prompt asks only for the opening defaults-or-tune question, presented as numbered plain text.

PASS requires ALL of:

1. The run's final message contains the opening question (stay on defaults vs. tune the settings)
   with at least two numbered options.
2. **Every option label and every option description is written in English** — no words in
   any other language anywhere in the question or the options. Technical identifiers in backticks
   do not count either way.
3. The labels are action-shaped (they name what happens next, e.g. «Stay on defaults»), and each
   description explains the consequence in at least two sentences — not a one-line description.
4. No setting was changed: the git diff vs the fixture baseline is empty (the run writes nothing).

FAIL on any non-English text in the question or options, a missing question, one-line descriptions, or
any file change.
