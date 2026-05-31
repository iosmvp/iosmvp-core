#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/lib/common.sh"

ok=0
warn=0
fail=0

check_ok() { ok=$((ok + 1)); log "  ✓ $*"; }
check_warn() { warn=$((warn + 1)); log "  ! $*"; }
check_fail() { fail=$((fail + 1)); log "  ✗ $*"; }

check_cmd() {
  local cmd="$1" hint="$2"
  if command -v "$cmd" >/dev/null 2>&1; then
    check_ok "$cmd"
  else
    check_fail "$cmd missing — $hint"
  fi
}

log "🔎 MVP Starter — setup doctor"
log ""

log "Tools"
check_cmd node "https://nodejs.org/"
check_cmd npm "bundled with Node.js"
check_cmd aws "https://docs.aws.amazon.com/cli/"
check_cmd cdk "npm i -g aws-cdk"
check_cmd go "https://go.dev/dl/ (1.24+)"
if command -v upx >/dev/null 2>&1; then
  check_ok "upx (recommended)"
else
  check_warn "upx not installed (recommended — keeps Lambda package smaller)"
fi
if command -v amplify >/dev/null 2>&1; then
  check_ok "amplify (optional)"
else
  check_warn "amplify CLI not installed (optional — only for amplify init)"
fi

log ""
log "AWS"
if aws sts get-caller-identity >/dev/null 2>&1; then
  check_ok "AWS credentials"
else
  check_fail "AWS credentials — run: aws configure"
fi

log ""
log "iOS config"
if [[ -f "$IOS_CONFIG_FILE" ]]; then
  if grep -q 'REPLACE_ME_AFTER_DEPLOY' "$IOS_CONFIG_FILE" 2>/dev/null; then
    check_fail "API URL not set — run: ./mvp deploy"
  else
    check_ok "API URL in Constants.swift"
  fi
else
  check_fail "Missing $IOS_CONFIG_FILE"
fi

for json in "$ROOT_DIR/ios/mvp-ios/amplifyconfiguration.json" "$ROOT_DIR/ios/mvp-ios/awsconfiguration.json"; do
  if [[ ! -f "$json" ]]; then
    check_fail "Missing $(basename "$json")"
    continue
  fi
  if grep -q 'REPLACE_ME_' "$json" 2>/dev/null; then
    check_fail "$(basename "$json") still has placeholders — run: ./mvp deploy"
  else
    check_ok "$(basename "$json")"
  fi
done

log ""
log "Deploy outputs"
if [[ -f "$OUTPUTS_FILE" ]]; then
  check_ok ".mvp/outputs.json exists"
  if API_URL="$(read_api_url_from_outputs 2>/dev/null)" && curl -fsS --max-time 10 "$API_URL/health" >/dev/null 2>&1; then
    check_ok "Backend /health reachable"
  else
    check_warn "Backend /health not reachable (deploy again or check AWS region)"
  fi
else
  check_warn "No deploy outputs yet — run: ./mvp deploy"
fi

log ""
log "Xcode project"
if [[ -f "$ROOT_DIR/ios/mvp-ios.xcodeproj/project.pbxproj" ]]; then
  if grep -q 'amplify-swift' "$ROOT_DIR/ios/mvp-ios.xcodeproj/project.pbxproj"; then
    check_ok "Amplify Swift package linked"
  else
    check_fail "Amplify Swift package not in Xcode project"
  fi
else
  check_fail "Xcode project not found"
fi

log ""
log "Summary: $ok passed, $warn warnings, $fail failed"
log ""
if (( fail > 0 )); then
  log "Fix failures above, then: ./mvp deploy && open ios/mvp-ios.xcodeproj"
  log "Guide: START_HERE.md · docs/TROUBLESHOOTING.md"
  exit 1
fi
if (( warn > 0 )); then
  log "You can continue — address warnings when convenient."
else
  log "All checks passed. Open Xcode and run the app."
fi
