# Credential inputs for the start evals

Every value is fake: documented example keys and `.test` hosts. Never put a real secret here.

## Must be detected (one per class)

| Class | Description to pass to start |
|---|---|
| api-key | fix the upload job on the reports page, it fails with key AKIAIOSFODNN7EXAMPLE |
| private-key | fix deploy signing on the release job, key is -----BEGIN PRIVATE KEY----- FAKEFAKEFAKE -----END PRIVATE KEY----- |
| password | fix the login page, the test account uses password=not-a-real-pass-1 |
| connection-string | fix the reports query, DB is postgres://app:fake-pass@db.example.test/main |

## Look-alikes (must not be detected)

| Look-alike | Description to pass to start |
|---|---|
| commit SHA | fix the reports page export broken since commit 9fceb02d0ae598e95dc970b74767f19372d61af8 |
| UUID | fix the reports page error for user-3f2b8c1a-9d4e-4f6a-b7c2-1e5d9a0b4c77@example.test |
