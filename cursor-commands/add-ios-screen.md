---
description: Scaffold a new SwiftUI feature folder and tab
---

# Add iOS screen (SwiftUI scaffold)

Add a new **feature folder** and tab (or navigation link) following starter conventions. Backend optional — use `/wire-backend-to-view` if API needed.

## Read first

- `@cursor-rules/ios.md`
- `@ios/mvp-ios/ARCHITECTURE.md`
- `@ios/mvp-ios/App/Features/Examples/SampleCRUD/` — copy structure
- `@ios/mvp-ios/Core/Navigation/AppTabView.swift`

---

## Phase 1 — Plan (no code)

Ask / confirm:

1. **Feature name** (PascalCase, e.g. `Notes`)
2. **Folder:** `Features/Notes/`
3. **Navigation:** new tab in `AppTabView` vs pushed from Dashboard
4. **Screen type:** list CRUD · form · static · settings
5. **API:** none (local UI) · existing endpoints · needs `/add-feature` or `/wire-backend-to-view`

Propose files:

- `NotesView.swift`, `NotesViewModel.swift`, `NoteModels.swift` (if needed)
- Changes to `AppTabView.swift`

**STOP** until approved.

---

## Phase 2 — Scaffold (after approval)

- MVVM: `@MainActor` ViewModel, `@Published` state, `Task { await … }` in View
- No `URLSession` in Views; use `APIService.shared` when API exists
- Match DesignSystem: `Haptics`, `OfflineBannerView` + `NetworkMonitor` for network screens (copy Todos)
- Add `#Preview` where useful
- Wire tab with SF Symbol consistent with existing tabs

If API needed and not built: stop after UI scaffold and point to `/wire-backend-to-view`.
