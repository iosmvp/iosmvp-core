#!/usr/bin/env bash
# Pro: run architecture map generator when Pro package or monorepo overlay is present.

run_architecture_map_if_available() {
  local root="${1:-$ROOT_DIR}"
  local script=""

  if [[ -f "$root/scripts/generate-architecture-map.sh" ]] && {
    [[ -f "$root/PRO_START_HERE.md" ]] || [[ -f "$root/PRO_LICENSE.txt" ]]
  }; then
    script="$root/scripts/generate-architecture-map.sh"
  else
    # shellcheck source=pro-overlay.sh
    source "$(dirname "${BASH_SOURCE[0]}")/pro-overlay.sh"
    local overlay
    if overlay="$(pro_overlay_dir)" && [[ -f "$overlay/scripts/generate-architecture-map.sh" ]]; then
      script="$overlay/scripts/generate-architecture-map.sh"
    fi
  fi

  if [[ -z "$script" ]]; then
    return 0
  fi

  log ""
  log "🗺️  Generating system architecture map (Pro)..."
  MVP_ROOT="$root" bash "$script" || log "⚠️  Architecture map generation failed (non-fatal)."
}
