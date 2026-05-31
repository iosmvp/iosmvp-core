# Cursor Rules — iOS (SwiftUI / Core + Features)

## Architecture

- `Framework/Networking/` — APIService + API errors + base URL
- `Framework/Storage/` — session/token storage
- `Core/Navigation/` — root + tab navigation
- `Features/*` — feature folders with models/viewmodels/views

## Do

- Follow MVVM: View → ViewModel → APIService
- Keep field names aligned with `backend/models/`
- Use `@MainActor` on ViewModels

## Don't

- Call URLSession from Views
- Hardcode API Gateway URLs outside `Framework/Networking/Constants.swift`
- Put AWS/CDK logic in iOS code

## Adding a feature

1. Backend model + handler
2. iOS model + APIService method
3. ViewModel state/actions
4. View/Component UI

See `ios/mvp-ios/ARCHITECTURE.md`.
