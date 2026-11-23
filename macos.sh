#!/bin/bash
# Applies macOS defaults from config.yaml. Idempotent: safe to re-run.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
YAML="$SCRIPT_DIR/config/macos.yaml"

log() { printf '==> %s\n' "$*"; }

if ! command -v yq >/dev/null 2>&1; then
  printf 'yq is required — brew install yq\n' >&2
  exit 1
fi

log "Applying macOS preferences..."

count=$(yq '.macos | length' "$YAML")
i=0
while [ "$i" -lt "$count" ]; do
  domain=$(yq ".macos[$i].domain" "$YAML")
  key=$(yq ".macos[$i].key" "$YAML")
  type=$(yq ".macos[$i].type" "$YAML")
  value=$(yq ".macos[$i].value" "$YAML")
  defaults write "$domain" "$key" "-$type" "$value"
  i=$((i + 1))
done

killall Finder Dock 2>/dev/null || true

log "Done. Some changes may need a logout/restart to take effect."
