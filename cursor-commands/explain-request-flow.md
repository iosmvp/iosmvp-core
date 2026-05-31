---
description: Trace one API call View → Lambda → DynamoDB (no code changes)
---

# Explain request flow

Teach how **one API call** travels through this starter (no code changes unless asked).

## Read first

- `@docs/STRUCTURE.md`
- `@ios/mvp-ios/ARCHITECTURE.md`
- `@backend/ARCHITECTURE.md`

---

## Instructions

User may name an endpoint (default: `GET /todos` or authenticated `GET /me`).

Trace end-to-end with file paths:

1. **SwiftUI View** → button/`Task`
2. **ViewModel** → `APIService`
3. **Auth** → `AuthTokenProvider` / Amplify session
4. **HTTP** → `Constants.apiBaseURL` + path
5. **API Gateway** → JWT authorizer (if protected)
6. **Lambda** → `main.go` route → handler
7. **DynamoDB** → table + keys
8. **Response** → decode in Swift

Use a simple diagram (mermaid or bullet chain). Call out where **JSON contracts** must match.

Offer: *"Want me to implement a similar flow for your feature? Use `/wire-backend-to-view`."*

Do not modify code in this command.
