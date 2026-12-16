# Data model — example-export

## export_audit

| Column | Type | Constraint |
|---|---|---|
| id | uuid | primary key |
| requested_at | timestamptz | not null |
| row_count | integer | not null, >= 0 |
