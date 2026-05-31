#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/lib/common.sh"

log "🔎 Checking prerequisites..."

require_cmd node "Install Node.js: https://nodejs.org/"
node_major="$(node -p "parseInt(process.versions.node.split('.')[0], 10)")"
if (( node_major < 18 )); then
  die "Node.js 18+ required (you have $(node -v)). Install from https://nodejs.org/ or run: nvm install 22"
fi
if (( node_major < 20 )); then
  log "Note: Node 20+ recommended (you have $(node -v)). If npm install hangs, try: nvm use 22"
fi
require_cmd npm "Install Node.js (includes npm)."
require_cmd aws "Install AWS CLI: https://docs.aws.amazon.com/cli/"
require_cmd cdk "Install with: npm i -g aws-cdk"
require_cmd go "Install Go 1.24+: https://go.dev/dl/"
if ! command -v upx >/dev/null 2>&1; then
  log "Note: upx not found (recommended). Install with: brew install upx"
  log "      Why: keeps the uploaded Lambda package smaller."
fi

if ! command -v amplify >/dev/null 2>&1; then
  log "⚠️  amplify CLI not found (optional). Email auth works without it."
  log "   Install only if you want: npm i -g @aws-amplify/cli"
fi

log "🔐 Checking AWS credentials..."
set +e
AWS_PAGER="" AWS_SDK_LOAD_CONFIG=1 run_with_timeout 12 aws sts get-caller-identity >/dev/null 2>&1
sts_status=$?
set -e
if [[ $sts_status -eq 124 ]]; then
  die "AWS credential check timed out. If you're using SSO, run: aws sso login. Otherwise run: aws configure"
fi
if [[ $sts_status -ne 0 ]]; then
  die "AWS credentials are not configured. Run: aws configure (or aws sso login)"
fi

log "⬇️  Installing infra dependencies (first run can take 1–2 min)..."
pushd "$ROOT_DIR/infra" >/dev/null
npm install --no-fund --no-audit --loglevel=error
npm run build
popd >/dev/null

log "⬇️  Downloading Go module dependencies..."
pushd "$ROOT_DIR/backend" >/dev/null
go mod download
popd >/dev/null

mkdir -p "$MVP_DIR"

"$(dirname "$0")/install-cursor.sh"

log ""
log "✅ Setup complete."
log ""
log "Next steps:"
log "  1. ./mvp deploy"
log "  2. open ios/mvp-ios.xcodeproj"
log "  3. Set your Xcode signing Team → Run"
log "  4. ./mvp doctor          # optional sanity check"
log ""
log "If deploy didn't print \"Updated iOS backend URL\", run:"
log "  ./mvp configure-ios"
log ""
log "Guide: START_HERE.md"
