#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/lib/common.sh"
source "$(dirname "$0")/lib/pro-overlay.sh"

RULES_SRC="$ROOT_DIR/cursor-rules"
RULES_DST="$ROOT_DIR/.cursor/rules"
MERGE_DIR="$(mktemp -d)"

cleanup() {
  rm -rf "$MERGE_DIR"
}
trap cleanup EXIT

if [[ ! -d "$RULES_SRC" ]]; then
  die "Missing cursor-rules/ directory"
fi

merge_pro_cursor_sources rules "$RULES_SRC" "$MERGE_DIR"
RULES_SRC="$MERGE_DIR"

mkdir -p "$RULES_DST"

shopt -s nullglob
for f in "$RULES_SRC"/*.md; do
  [[ "$(basename "$f")" == "README.md" ]] && continue
  cp "$f" "$RULES_DST/"
done
shopt -u nullglob

log "Installed Cursor rules:"
log "  $RULES_DST"
ls -1 "$RULES_DST" | while read -r name; do
  log "  - $name"
done
