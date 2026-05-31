# Project Structure

Production-style layout (based on real client apps in `BASE-SAMPLE`).

```text
ios-go-lambda-starter/
├── mvp
├── ios/mvp-ios/
│   ├── Core/
│   │   ├── Navigation/
│   │   ├── Networking/
│   │   └── Storage/
│   └── Features/
│       ├── Auth/
│       ├── Dashboard/
│       ├── Profile/
│       ├── SampleCRUD/
│       └── Splash/
├── backend/
│   ├── handlers/
│   ├── helpers/
│   ├── models/
│   ├── variables/
│   └── main.go
├── infra/
├── scripts/
├── docs/
└── cursor-rules/
```

## iOS (Core + Features)

| Layer | Example |
|---|---|
| Root navigation | `Core/Navigation/AppRootView.swift` |
| Networking | `Framework/Networking/APIService.swift` |
| Storage | `Framework/Storage/SessionStore.swift` |
| Feature screen | `Features/Dashboard/DashboardView.swift` |

## Backend (Go Lambda)

| Layer | Example |
|---|---|
| Handler | `handlers/todos.go` |
| Helper | `helpers/helpers.go` |
| Model | `models/user.go`, `models/todo.go` |
| Variables | `variables/variables.go` |

## Request flow

```text
DashboardView -> DashboardViewModel -> APIService -> API Gateway -> main.go -> handlers
```

## Auth flow (production)

```text
SwiftUI (Amplify Auth / Cognito) -> Bearer JWT -> API Gateway JWT authorizer -> Lambda
```

Read layer-specific docs:

- `ios/mvp-ios/ARCHITECTURE.md`
- `backend/ARCHITECTURE.md`
