#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/lib/common.sh"

require_cmd cdk "Install with: npm i -g aws-cdk"

if ! aws sts get-caller-identity >/dev/null 2>&1; then
  die "AWS credentials are not configured. Run: aws configure"
fi

log "⚠️  This deletes MvpBackendStack from your AWS account (API, Lambda, Cognito, DynamoDB)."
log "   Run from the template root (the folder that contains ./mvp), not ios/."
log ""
read -r -p "Type yes to destroy: " confirm
if [[ "$confirm" != "yes" ]]; then
  log "Cancelled."
  exit 0
fi

log "🗑️  Destroying $STACK_NAME..."
pushd "$ROOT_DIR/infra" >/dev/null
npm run build --silent 2>/dev/null || npm run build
cdk destroy "$STACK_NAME" --force
popd >/dev/null

log ""
log "✅ Stack destroyed."
log "   iOS config files may still show the old API URL until you ./mvp deploy again."
log "   CDKToolkit bootstrap stack is separate — see START_HERE.md if you want to remove it."
