---
id: "002"
type: feature
flow: feature
feature: bug-flow
phases:
  - "Spec: specify, clarify"
  - "Design: ux-flows, design, sequences, data-model, api, screens"
  - "Build: tasks, plan-tests, implement"
  - "Release: review, ship"
first_command: "/sdd-one:specify bug-flow"
approved_at: "2026-12-24T10:32:04Z"
description: |
  Extend the existing `fix` skill into a complete bug flow that runs in one session: reproduce, diagnose (proven root cause, same mistake elsewhere, spec triage), red (failing test by a separate agent), fix, independent review that is never skipped, verify by repeating the original reproduction, ship. One bug record on disk lets a stopped run continue. It must also work for bugs with no linked feature.
---

# Work plan — 002__bug-flow

Plan — feature
Name: 002__bug-flow
Expected phases (each stage's handoff confirms skips):
- Spec: specify, clarify
- Design: ux-flows, design, sequences, data-model, api, screens
- Build: tasks, plan-tests, implement
- Release: review, ship
First command: /sdd-one:specify bug-flow
