#!/usr/bin/env bash
# Launcher for the `open` action (bind to e.g. prefix+i): opens the API client in a split
# pane beside the current work.
#
# herdr actions run a command — there is no declarative "open this pane" field — so this
# shells out to the herdr CLI via $HERDR_BIN_PATH, which herdr injects into the action's
# environment. The `herdr` on PATH is the fallback for running these scripts by hand.
#
# No --cwd is passed: the pane inherits the workspace's working directory, which is what
# makes ichigo pick up that worktree's `.ichigo/` request collection. See the manifest.
set -uo pipefail

exec "${HERDR_BIN_PATH:-herdr}" plugin pane open \
  --plugin herdr-api-client \
  --entrypoint api-client \
  --placement split \
  --direction right \
  --focus
