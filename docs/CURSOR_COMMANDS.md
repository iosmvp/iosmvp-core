# Cursor slash commands — setup & troubleshooting

## How they work

Custom commands are **prompt templates**, not shell scripts.

1. Type **`/`** in **Agent** chat (bottom input).
2. Cursor shows a menu (built-in commands + yours).
3. Pick e.g. **`wire-backend-to-view`**.
4. The command’s Markdown is **inserted into the input** — that text is the prompt. Press **Enter** to run.

So “it only works as text” after you pick one is **correct**: the text *is* the command. You still need to send the message.

## Checklist (commands not in the `/` menu)

### 1. Open the correct folder in Cursor

Commands live in **the template root** (the folder that contains `mvp`, `ios/`, `backend/`).

```text
✅  .../ios-go-lambda-starter/     ← open THIS folder
❌  .../Desktop/MVP/               ← parent repo — no commands here
❌  .../ios/mvp-ios/                ← Xcode subfolder only
```

**File → Open Folder…** → select the unzipped starter root.

### 2. Install (or refresh) commands

```bash
./mvp install-cursor
```

This copies:

- `cursor-commands/` → `.cursor/commands/`
- the same prompts → `.cursor/skills/` (for newer Cursor builds)

Then **reload the window**: Command Palette → `Developer: Reload Window`.

### 3. Use Agent chat

Slash commands appear in **Agent** mode chat/composer, not in every UI surface.

- Prefer **Agent** (or the main chat with Agent selected).
- Type **`/`** in the **message box**, not in the editor alone.

### 4. Cursor version

Custom project commands need a recent Cursor (slash commands shipped in **v1.6+**). Update Cursor if `/` only shows built-ins (`/plan`, `/ask`, …).

### 5. Verify files exist

```bash
ls .cursor/commands/
ls .cursor/skills/
```

You should see `wire-backend-to-view.md` and `wire-backend-to-view/SKILL.md`.

## Built-in vs custom `/` menu

| You see | Meaning |
|---|---|
| `/plan`, `/ask`, `/summarize`, … | Built-in Cursor commands |
| `/wire-backend-to-view`, `/fix-first-run`, … | **This template’s** commands |

Type a few letters after `/` to filter, e.g. `/wire`.

## Global commands (optional)

Personal commands can also live in `~/.cursor/commands/` on your Mac. This template installs **project** commands under `.cursor/` in the starter folder.

## Still stuck?

1. `./mvp install-cursor`
2. Reload window
3. Confirm workspace root has `mvp` at top level
4. Agent chat → `/` → search `fix-first-run`

See also: `cursor-commands/README.md`
