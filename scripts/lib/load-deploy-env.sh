#!/usr/bin/env bash
# shellcheck disable=SC2034
# Loaded by deploy.sh — optional .env for region overrides.

load_deploy_env() {
  local env_file="$ROOT_DIR/.env"

  if [[ -f "$env_file" ]]; then
    log "Loading deploy settings from .env"
    set -a
    # shellcheck disable=SC1091
    source "$env_file"
    set +a
  fi

  # Legacy: older template versions documented Apple_* in .env. This stack ignores them.
  if [[ -n "${APPLE_SERVICES_ID:-}${APPLE_TEAM_ID:-}${APPLE_KEY_ID:-}${APPLE_PRIVATE_KEY:-}${APPLE_PRIVATE_KEY_FILE:-}" ]]; then
    log "⚠️  Apple Sign-In variables in .env are ignored by this CDK stack."
    log "   Email/password auth is unchanged. Apple/Google login is Pro-only — see docs/SUPPORT.md"
  fi
  if [[ -n "${HOSTED_UI_DOMAIN_PREFIX:-}${HOSTED_UI_CALLBACK_URL:-}${HOSTED_UI_LOGOUT_URL:-}" ]]; then
    log "⚠️  Hosted UI variables in .env are ignored by this CDK stack."
    log "   See docs/SUPPORT.md"
  fi

  export_deploy_env_for_cdk
}

export_deploy_env_for_cdk() {
  : # Reserved for future CDK parameters. No .env vars required for default deploy.
}
