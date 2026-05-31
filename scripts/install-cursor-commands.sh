#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/lib/common.sh"
source "$(dirname "$0")/lib/pro-overlay.sh"

CMDS_SRC="$ROOT_DIR/cursor-commands"
CMDS_DST="$ROOT_DIR/.cursor/commands"
SKILLS_DST="$ROOT_DIR/.cursor/skills"
MERGE_DIR="$(mktemp -d)"

cleanup() {
  rm -rf "$MERGE_DIR"
}
trap cleanup EXIT

if [[ ! -d "$CMDS_SRC" ]]; then
  die "Missing cursor-commands/ directory"
fi

merge_pro_cursor_sources commands "$CMDS_SRC" "$MERGE_DIR"
CMDS_SRC="$MERGE_DIR"

mkdir -p "$CMDS_DST" "$SKILLS_DST"

cmd_description() {
  case "$1" in
    wire-backend-to-view) echo "Wire Go + CDK + ViewModel to an existing SwiftUI screen" ;;
    add-feature) echo "Add a new domain end-to-end (plan → confirm → build)" ;;
    connect-view-to-api) echo "Hook APIService + ViewModel when backend already exists" ;;
    fix-first-run) echo "Fix setup, deploy, Xcode, or simulator first-run issues" ;;
    fix-auth-cognito) echo "Fix login, register, or 401 on protected routes" ;;
    sync-api-models) echo "Align Go JSON models with Swift Codable types" ;;
    add-backend-route) echo "Add Go handler + CDK route only (no iOS)" ;;
    post-deploy-checklist) echo "Verify deploy, doctor, health, and simulator CRUD" ;;
    add-ios-screen) echo "Scaffold a new SwiftUI feature folder + tab" ;;
    scaffold-crud-like-todos) echo "Clone the Todos CRUD pattern for a new resource" ;;
    destroy-aws-stack) echo "Guided AWS stack teardown (destructive)" ;;
    xcode-first-open) echo "Xcode signing, SPM packages, first Run" ;;
    explain-request-flow) echo "Trace one API call through the stack (teaching)" ;;
    record-demo) echo "Record a landing-page demo from DEMO_VIDEO_SCRIPT.md" ;;
    architecture-map) echo "Pro: Refresh live system architecture visual (iOS ↔ AWS)" ;;
    sign-in-with-apple-cognito) echo "Pro: Verify or finish Sign in with Apple + Cognito" ;;
    sign-in-with-google-cognito) echo "Pro: Enable Sign in with Google + Cognito" ;;
    *) echo "MVP starter workflow" ;;
  esac
}

install_skill() {
  local name="$1"
  local src="$2"
  local desc
  desc="$(cmd_description "$name")"
  local skill_dir="$SKILLS_DST/$name"

  mkdir -p "$skill_dir"
  {
    echo "---"
    echo "name: $name"
    echo "description: $desc"
    echo "disable-model-invocation: true"
    echo "---"
    echo ""
    awk 'BEGIN{fm=0} /^---$/ { if(fm==0){fm=1; next} else {fm=2; next} } fm==1 {next} {print}' "$src"
  } >"$skill_dir/SKILL.md"
}

shopt -s nullglob
for f in "$CMDS_SRC"/*.md; do
  base="$(basename "$f")"
  [[ "$base" == "README.md" ]] && continue
  name="${base%.md}"
  cp "$f" "$CMDS_DST/"
  install_skill "$name" "$f"
done
shopt -u nullglob

if pro_overlay_dir >/dev/null; then
  log "Installed core + Pro Cursor commands."
else
  log "Installed open-source Cursor commands (Pro overlay not present)."
  log "  Pro adds /wire-backend-to-view, /add-feature, … — https://mvpstack.dev/#pricing"
fi
log "  $CMDS_DST"
log "  $SKILLS_DST"
log ""
log "Commands:"
ls -1 "$CMDS_DST" | while read -r name; do
  base="${name%.md}"
  log "  /$base"
done
log ""
log "Important:"
log "  1. Open THIS folder in Cursor (contains ./mvp)"
log "  2. Use Agent chat → type /"
log "  3. Reload window if menu is empty (Cmd+Shift+P → Reload Window)"
log "  See docs/CURSOR_COMMANDS.md"
