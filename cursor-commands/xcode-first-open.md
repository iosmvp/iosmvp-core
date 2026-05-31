---
description: Xcode signing, Swift packages, bundle ID, first Run
---

# Xcode first open

User opened the project for the first time; signing, packages, or run fails.

## Read first

- `@START_HERE.md` (step 3)
- `@docs/SETUP.md`
- `@docs/TROUBLESHOOTING.md`

---

## Checklist (guide, minimal edits)

1. Open **`ios/mvp-ios.xcodeproj`** (not the repo root alone)
2. Wait for **Swift Package Manager** to resolve (Amplify) — File → Packages → Resolve
3. **Signing & Capabilities** → select Apple **Team** (paid account or personal team)
4. Change **Bundle Identifier** from `com.yourcompany.mvpstarter` to something unique
5. Select a **simulator** (e.g. iPhone 16) → Product → Run
6. If "Backend URL is not configured" → `./mvp deploy` or `./mvp configure-ios` first

Common fixes:

- "Signing requires a development team" → step 3
- Package resolution failed → File → Packages → Reset Package Caches
- Build errors after deploy → Clean Build Folder (⌘⇧K)

Only edit project files if the user reports a specific Xcode error and approves a fix.

After Run: register → Home Refresh → Todos.
