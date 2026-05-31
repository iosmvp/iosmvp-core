---
description: Add Go handler + CDK route only (no iOS changes)
---

# Add backend route (Go + CDK only)

Add or change an API route **without** iOS changes unless the user asks later.

## Read first

- `@cursor-rules/backend.md`
- `@cursor-rules/add-feature.md` (steps 1–4 only)
- `@backend/main.go`
- `@backend/app/handlers/todos.go` (reference)
- `@infra/lib/mvp-backend-stack.ts` (routes + `jwtAuthorizer`)

---

## Phase 1 — Plan (no code)

Confirm with user:

1. **Method + path** (e.g. `GET /notes`, `POST /notes/{id}`)
2. **Auth:** JWT (default for app data) or public (like `/health`)
3. **New DynamoDB table?** If yes, partition/sort keys
4. **Request/response JSON** shape

List files to touch:

- `backend/models/…`
- `backend/handlers/…`
- `backend/main.go`
- `infra/lib/mvp-backend-stack.ts` (route + table if needed)

**STOP** until approved.

---

## Phase 2 — Implement (after approval)

1. Model + handler following Todos patterns (`helpers.CreateJSONResponse`, `UserIDFromJWT` for protected routes).
2. Register path in `main.go` (watch `/resource` vs `/resource/{id}` prefix matching).
3. CDK: `httpApi.addRoutes` with `authorizer: jwtAuthorizer` when protected; grant table access; pass env var to Lambda.
4. Do **not** edit iOS unless asked.

Tell user:

```bash
./mvp deploy
curl "$(node -p "JSON.parse(require('fs').readFileSync('.mvp/outputs.json','utf8')).MvpBackendStack.ApiBaseUrl.replace(/\\/$/,'')")/health"
```

Suggest `/connect-view-to-api` or `/wire-backend-to-view` for iOS next.
