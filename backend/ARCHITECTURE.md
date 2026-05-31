# Backend architecture

This mirrors the production Go Lambda structure used in real client apps.

## Folder definitions

| Folder | Responsibility |
|---|---|
| `main.go` | Bootstraps logger/env and routes requests |
| `handlers/` | Business logic per endpoint group |
| `helpers/` | JSON helpers, decoding, shared HTTP utilities |
| `models/` | API contracts (structs used by iOS + Lambda) |
| `variables/` | Runtime config and shared state |

## Request flow

```text
API Gateway -> main.go (router) -> handlers -> helpers -> JSON response
```

## Adding a new endpoint

1. Add model(s) in `models/`
2. Add handler in `handlers/`
3. Register route in `main.go`
4. Mirror API in iOS `Services/APIService.swift`
5. Deploy with `./mvp deploy`

## Upgrade path

Replace in-memory todo storage in `variables/` with DynamoDB (same pattern as production apps).
