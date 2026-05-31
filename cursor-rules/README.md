# Cursor rules (AI development)

Copy these into your project so Cursor keeps the same architecture boundaries:

```bash
./mvp install-cursor-rules
```

Or manually:

```bash
mkdir -p .cursor/rules
cp cursor-rules/*.md .cursor/rules/
```

## Files

| Rule file | Use when |
|---|---|
| `general.md` | Any change — layout, deploy flow |
| `ios.md` | SwiftUI / MVVM |
| `backend.md` | Go Lambda handlers |
| `cognito-amplify.md` | Auth config — never `amplify push` |
| `add-feature.md` | **Adding a new feature end-to-end** |

In Cursor, reference: *"Follow add-feature.md to add a Notes feature."*

## Slash commands

Install with `./mvp install-cursor-commands` (included in `./mvp install-cursor`).

See `cursor-commands/README.md` — e.g. `/wire-backend-to-view` on an open SwiftUI screen.
