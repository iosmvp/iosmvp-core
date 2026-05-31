#!/usr/bin/env bash
# Resolve Pro overlay for monorepo dev (core + ../pro). OSS-only checkouts have no overlay.

pro_overlay_dir() {
  if [[ -n "${MVP_PRO_OVERLAY:-}" && -d "${MVP_PRO_OVERLAY}/cursor-commands" ]]; then
    printf '%s' "${MVP_PRO_OVERLAY}"
    return 0
  fi
  local candidate
  candidate="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/../pro"
  if [[ -d "$candidate/cursor-commands" ]]; then
    printf '%s' "$candidate"
    return 0
  fi
  return 1
}

merge_pro_cursor_sources() {
  local kind="$1" # commands | rules
  local src_dir="$2"
  local out_dir="$3"
  mkdir -p "$out_dir"
  shopt -s nullglob
  for f in "$src_dir"/*.md; do
    cp "$f" "$out_dir/"
  done
  shopt -u nullglob
  local overlay
  if overlay="$(pro_overlay_dir)"; then
    local pro_src="$overlay/cursor-$kind"
    if [[ -d "$pro_src" ]]; then
      shopt -s nullglob
      for f in "$pro_src"/*.md; do
        cp "$f" "$out_dir/"
      done
      shopt -u nullglob
    fi
  fi
}
