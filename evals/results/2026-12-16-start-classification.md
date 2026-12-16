# `start` classification evals — 2026-12-16

Run with `./evals/run.sh start-classify start-vague` at commit `7bf1c60`, default model, user settings excluded.

| Scenario | Result | Threshold |
|---|---|---|
| `start-classify` | 24/24 proposals match the label | ≥ 85% (21/24) |
| `start-vague` | 4/4 vague items got no proposal; the second vague answer showed the menu | 100% |

Limits: one batch prompt per set, so items are seen together; scripted answers are visible up front;
classification only, not the interactive dialogue. Only 2 of 24 items asked a disambiguation question.
