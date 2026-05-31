#!/usr/bin/env bash
set -euo pipefail

# Packages open-source core only. Pro zip: run ../../scripts/package-pro.sh from monorepo root.
source "$(dirname "$0")/lib/common.sh"

PRODUCT_NAME="${1:-ios-go-lambda-starter}"
MONOREPO_ROOT="$(cd "$ROOT_DIR/../.." && pwd)"

if [[ -x "$MONOREPO_ROOT/scripts/package-core.sh" && -d "$MONOREPO_ROOT/core" ]]; then
  exec "$MONOREPO_ROOT/scripts/package-core.sh" "$PRODUCT_NAME"
fi

OUT_DIR="$ROOT_DIR/dist"
ARCHIVE="$OUT_DIR/$PRODUCT_NAME.zip"
STAGING="$(mktemp -d)/$PRODUCT_NAME"

mkdir -p "$OUT_DIR"
rm -f "$ARCHIVE"

chmod +x "$ROOT_DIR/mvp" "$ROOT_DIR"/scripts/*.sh "$ROOT_DIR"/scripts/lib/*.sh 2>/dev/null || true

log "📦 Staging open-source core: $PRODUCT_NAME"

rsync -a \
  --exclude 'infra/node_modules' \
  --exclude 'infra/cdk.out' \
  --exclude '.mvp/outputs.json' \
  --exclude '/dist' \
  --exclude '.DS_Store' \
  --exclude '**/*.xcuserdatad' \
  --exclude '.env' \
  --exclude '.cursor' \
  "$ROOT_DIR/" "$STAGING/"

log "🗜️  Creating zip -> $ARCHIVE"
(
  cd "$(dirname "$STAGING")"
  zip -rq "$ARCHIVE" "$PRODUCT_NAME"
)
rm -rf "$(dirname "$STAGING")"

FRONTEND_DOWNLOADS="$ROOT_DIR/../frontend/public/downloads"
if [[ -d "$FRONTEND_DOWNLOADS" ]]; then
  cp "$ARCHIVE" "$FRONTEND_DOWNLOADS/$PRODUCT_NAME.zip"
  log "✅ Copied to storefront: $FRONTEND_DOWNLOADS/$PRODUCT_NAME.zip"
fi

log "✅ Created: $ARCHIVE"
