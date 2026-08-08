#!/usr/bin/env bash
# Launcher for the `open-tab` action (bind to e.g. prefix+shift+i): opens the API client
# in its own tab instead of a split. Sibling of open.sh — same entrypoint, different
# placement, and no --direction (that only applies to a split).
set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]:-$0}")/lib.sh"

args=(
  plugin pane open
  --plugin herdr-api-client
  --entrypoint api-client
  --placement tab
  --focus
)

cwd="$(plugin_target_cwd)"
[ -n "$cwd" ] && args+=(--cwd "$cwd")

exec "${HERDR_BIN_PATH:-herdr}" "${args[@]}"
