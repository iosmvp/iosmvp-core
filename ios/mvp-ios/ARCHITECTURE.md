# iOS architecture (Framework / App)

This project uses an enforced **Framework vs App** split so MVP Stack upgrades stay predictable.

## Layout

| Layer | Folder | Purpose |
|-------|--------|---------|
| Framework | `Framework/Networking/` | `APIClient`, `SessionAPI`, `Constants`, Amplify bootstrap |
| Framework | `Framework/Auth/` | `AuthService` (Cognito session) |
| Framework | `Framework/Storage/` | `AuthStateStore`, `SessionStore` |
| Framework | `Framework/DesignSystem/` | Shared UI tokens, haptics, offline banner |
| App | `App/Navigation/` | Root tabs, presentation anchors |
| App | `App/Features/` | Screens and view models (your product UI) |
| App | `App/Features/Examples/SampleCRUD/` | Reference CRUD flow to copy |
| App | `App/API/` | Feature API clients (`TodoAPI`, your endpoints) |
| App | `App/mvp_iosApp.swift` | `@main` entry |

## Data flow

```text
View → ViewModel → App/API (TodoAPI) or Framework/Networking (SessionAPI)
                 → APIClient → Go Lambda
```

Auth tokens come from `AuthTokenProvider` (Framework). Email/password uses Amplify; Pro adds social token refresh in Framework storage overlays.

## Configuration

- API base URL: `Framework/Networking/Constants.swift` (updated by `./mvp deploy`)
- Amplify: `amplifyconfiguration.json` at project root

## Adding a feature

1. Add backend handler under `backend/app/handlers/` and register in `backend/app/routes.go`.
2. Add Swift models + API client under `App/API/`.
3. Add screen + view model under `App/Features/YourFeature/`.
4. Wire navigation from `App/Navigation/`.

Do **not** edit `Framework/` files for product features — extend `App/` instead.
