---
id: "003"
type: feature
flow: feature
feature: refactor-flow
phases:
  - "Spec: specify, clarify"
  - "Design: ux-flows, design, sequences, data-model, api, screens"
  - "Build: tasks, plan-tests, implement"
  - "Release: review, ship"
first_command: "/sdd-one:specify refactor-flow"
approved_at: "2026-12-28T14:10:49Z"
description: |
  Build the refactor flow (roadmap step 3): a `refactor` skill that takes one behaviour-preserving restructuring from a record on disk to a tested, independently reviewed commit in a single session. Tests that pin today's behaviour pass before and after the change. A refactor too big for one session stops and points to `start`. Route the `refactor` work type to it, and cover it in the README, diagrams, validator and evals. The spike flow is not part of this work.
---

# Work plan — 003__refactor-flow

Plan — feature
Name: 003__refactor-flow
Expected phases (each stage's handoff confirms skips):
- Spec: specify, clarify
- Design: ux-flows, design, sequences, data-model, api, screens
- Build: tasks, plan-tests, implement
- Release: review, ship
First command: /sdd-one:specify refactor-flow
