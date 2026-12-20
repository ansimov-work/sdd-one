---
status: Draft
feature_size: "M"
target_surfaces: [web-frontend, backend-service]
---

# SAD — example-export

## 4. Solution strategy

A read-only export endpoint streams the visible rows as CSV. ADR-0001.

## 5. Building block view

- **Reports page** (web frontend) — export button.
- **Reports service** (backend) — builds the CSV from the report rows.
- **Report store** (database) — existing report rows, plus one new `export_audit` entity.

## 6. Runtime view

```mermaid
sequenceDiagram
  actor U as User
  participant W as Reports page
  participant S as Reports service
  participant D as Report store
  U->>W: choose export
  W->>S: request export
  S->>D: read visible rows
  S->>D: persist export_audit
  alt no rows
    S-->>W: empty result
  else rows
    S-->>W: CSV file
  end
```
