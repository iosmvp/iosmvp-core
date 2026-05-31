#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/lib/common.sh"

require_cmd node "Install Node.js: https://nodejs.org/"
require_cmd npm "Install Node.js (includes npm)."
require_cmd aws "Install AWS CLI: https://docs.aws.amazon.com/cli/"
require_cmd cdk "Install with: npm i -g aws-cdk"
require_cmd go "Install Go: https://go.dev/dl/"
if ! command -v upx >/dev/null 2>&1; then
  log "⚠️  upx not found (recommended). Install with: brew install upx"
  log "   Why: keeps the uploaded Lambda package smaller."
fi

if ! aws sts get-caller-identity >/dev/null 2>&1; then
  die "AWS credentials are not configured. Run: aws configure"
fi

mkdir -p "$MVP_DIR"

# shellcheck source=lib/load-deploy-env.sh
source "$(dirname "$0")/lib/load-deploy-env.sh"
load_deploy_env

log "🚀 Building and deploying backend (first deploy often ~60–90s)..."
rm -rf "$ROOT_DIR/infra/lib/auth-triggers/node_modules"
pushd "$ROOT_DIR/infra" >/dev/null
npm install --no-fund --no-audit --loglevel=error
npm run build
cdk bootstrap
popd >/dev/null

export STACK_NAME OUTPUTS_FILE
node "$(dirname "$0")/lib/run-cdk-deploy.js"

log ""
log "🧩 Configuring iOS from CDK outputs..."
# Run via bash so this works even if zip permissions were stripped.
bash "$(dirname "$0")/configure-ios.sh"

API_URL="$(read_api_url_from_outputs)"
log ""
log "🧪 Verifying /health..."
if curl -fsS "$API_URL/health" >/dev/null; then
  log "✅ Backend is live: $API_URL/health"
else
  log "⚠️  Deploy finished, but health check failed. Verify AWS credentials/region and try again."
fi

# shellcheck source=lib/architecture-map.sh
source "$(dirname "$0")/lib/architecture-map.sh"
run_architecture_map_if_available "$ROOT_DIR"

log ""
log "✅ Done. Next:"
log "  1. open ios/mvp-ios.xcodeproj"
log "  2. Set your signing Team (if prompted)"
log "  3. Run on simulator → Register → Home → Refresh → Todos"
log "  4. ./mvp doctor   (optional sanity check)"
if [[ -f "$ROOT_DIR/PRO_START_HERE.md" ]] && [[ -f "$ROOT_DIR/.mvp/architecture/architecture-map.html" ]]; then
  log "  5. open .mvp/architecture/architecture-map.html   (Pro system map + sequences)"
fi
log ""
log "Guide: START_HERE.md"
