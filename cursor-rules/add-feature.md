# Copy this feature (end-to-end checklist)

Use this when adding a new domain (e.g. Notes, Habits, Projects). Follow in order.

## 0. Plan (30 seconds)

- Resource name (plural): e.g. `notes`
- Routes: e.g. `GET /notes`, `POST /notes`
- Auth: protected (JWT) or public?
- iOS screen location: `Features/Notes/`

## 1. Backend — model

File: `backend/models/<resource>.go`

- Struct with `json` tags matching API response
- `dynamodbav` tags if stored in DynamoDB
- Request struct for `POST` body if needed

## 2. Backend — handler

File: `backend/handlers/<resource>.go`

- Read `userId` from `helpers.UserIDFromJWT(request)` for protected routes
- Use `variables.Dynamo` + table name from env (add table in CDK if new)
- Return via `helpers.CreateJSONResponse` / `helpers.CreateErrorResponse`

## 3. Backend — route

File: `backend/main.go`

- Add `case` branches for path + method
- Protected routes: only reachable after API Gateway JWT authorizer (already configured pattern)

## 4. Infra (only if new DynamoDB table)

File: `infra/lib/mvp-backend-stack.ts`

- Create table, grant Lambda read/write, pass env var to Lambda
- Add route to `httpApi` with `jwtAuthorizer` if protected

Then: `./mvp deploy`

## 5. iOS — model

File: `Features/<Feature>/<Model>.swift` or shared under feature folder

- `Codable` fields must match `backend/models/` JSON exactly

## 6. iOS — APIService

File: `ios/mvp-ios/App/API/TodoAPI.swift`

- Add method(s) using `makeRequest`
- Protected calls: `authorizationToken: try await AuthTokenProvider.shared.bearerToken()`

## 7. iOS — ViewModel

File: `Features/<Feature>/<Feature>ViewModel.swift`

- `@MainActor final class ... : ObservableObject`
- `@Published` state, `async` actions calling `APIService.shared`

## 8. iOS — View

File: `Features/<Feature>/<Feature>View.swift`

- SwiftUI only; no URLSession
- Wire buttons to `Task { await viewModel.... }`

## 9. Navigation

- Add tab or link in `Core/Navigation/AppTabView.swift` (or parent feature)

## 10. Verify

```bash
./mvp deploy          # if backend/infra changed
./mvp doctor
```

In app: sign in → exercise new screen → confirm data persists.

## Do not

- Run `amplify add auth` / `amplify push`
- Hardcode API URLs outside `Constants.swift`
- Put business logic in SwiftUI Views or CDK stack for app rules
