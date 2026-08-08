#!/usr/bin/env bash
# Launcher for the `open` action (bind to e.g. prefix+i): opens the API client in a split
# pane beside the current work.
#
# herdr actions run a command — there is no declarative "open this pane" field — so this
# shells out to the herdr CLI via $HERDR_BIN_PATH, which herdr injects into the action's
# environment. The `herdr` on PATH is the fallback for running these scripts by hand.
set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]:-$0}")/lib.sh"

args=(
  plugin pane open
  --plugin herdr-api-client
  --entrypoint api-client
  --placement split
  --direction right
  --focus
)

# Without this the pane opens in the plugin root and ichigo shows none of the project's
# requests — see plugin_target_cwd.
cwd="$(plugin_target_cwd)"
[ -n "$cwd" ] && args+=(--cwd "$cwd")

exec "${HERDR_BIN_PATH:-herdr}" "${args[@]}"
