# backend (Go Lambda)

Production-style layout (same pattern as client projects):

```text
backend/
├── main.go           # init + route dispatch
├── handlers/         # HTTP handlers (one file per domain)
├── helpers/          # JSON responses, shared utilities
├── models/           # request/response structs
└── variables/        # env + shared runtime state
```

## Example endpoints

| Method | Path | Auth |
|---|---|---|
| GET | `/health` | Public |
| GET | `/me` | JWT (Cognito) |
| GET | `/todos` | JWT |
| POST | `/todos` | JWT — body: `{ "title": "..." }` |

JWT validation happens at **API Gateway**; handlers read `sub` / `email` from authorizer claims.

Deploy from project root:

```bash
./mvp deploy
```
