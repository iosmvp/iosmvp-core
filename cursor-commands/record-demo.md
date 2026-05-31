---
description: Record a ~90s landing video from DEMO_VIDEO_SCRIPT.md
---

# Record product demo

Help the buyer record a **~90s landing-page video** using the shipped script. No code changes unless they ask.

## Read first

- `@docs/DEMO_VIDEO_SCRIPT.md`
- `@START_HERE.md` (quick start)

---

## Instructions

1. Confirm they have a **working** stack (`./mvp doctor` green, simulator CRUD done).
2. Walk through the script **shot by shot** (hook → deploy → Xcode → app → Cursor → close).
3. For the **Cursor segment**, show:
   - `./mvp install-cursor` (if needed)
   - Open `App/Features/Examples/SampleCRUD/TodosView.swift`
   - Type `/wire-backend-to-view` and show Phase 1 questions (don't need to finish implementation on camera)
4. Suggest B-roll: `./mvp doctor`, folder tree with `cursor-commands/`, optional 2s AWS console.
5. Thumbnail text from script: **SwiftUI + Go Lambda** / **Deploy in minutes**

Offer to adjust script timing if they're over 90 seconds.

Do not modify product code during this command.
