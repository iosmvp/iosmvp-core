# Cursor Rules — Backend (Go Lambda)

## Architecture (production pattern)

- `main.go` — init + routing
- `handlers/` — endpoint logic
- `helpers/` — JSON/error helpers
- `models/` — API contracts
- `variables/` — runtime config/state

## Do

- Return JSON via `helpers.CreateJSONResponse`
- Keep handlers focused; one domain per file
- Log with `variables.Logger`
- Register every route in `main.go`

## Don't

- Put routing logic inside handlers
- Skip shared helpers for HTTP responses
- Change JSON shapes without updating iOS models

## Adding an endpoint

1. `models/` struct(s)
2. `handlers/` function
3. Route in `main.go`
4. iOS `APIService` method
5. `./mvp deploy`

See `backend/ARCHITECTURE.md`.
