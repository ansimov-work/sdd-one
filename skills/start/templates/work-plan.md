---
id: "<NNN>"
type: <type>
flow: <flow>
feature: <short-name>
phases:
  - "<Phase>: <stage>, <stage>"
first_command: "<first-command>"
approved_at: "<utc>"
description: |
  <confirmed description>
---
<!-- Written once by start, never rewritten. The frontmatter holds every field.
     Conditional keys (keep `id` and `parent` quoted so YAML keeps the leading zeros):
     - feature: <short-name>          only when flow is `feature`
     - linked_feature: <slug> | none  only when type is `bug`, placed where `feature` is; never both
     - parent: "<NNN>"                optional, an existing work of type `epic`; after linked_feature/feature
     The body repeats the plan exactly as it was approved, including these conditional lines:
     `Plan — <type> via the <flow> flow` when type and flow differ, and
     `Linked feature: <slug> | none` under Name for bug work. -->

# Work plan — <NNN>__<short-name>

Plan — <type>
Name: <NNN>__<short-name>
Expected phases (each stage's handoff confirms skips):
- <Phase>: <stage>, <stage>
First command: <first-command>
