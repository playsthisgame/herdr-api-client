#!/usr/bin/env bash
# The command herdr runs inside the API client pane (the [[panes]] entrypoint).
#
# This exists instead of naming `ichigo` directly in the manifest for two reasons: bash
# resolves it through PATH here rather than leaving program lookup to however herdr spawns
# a manifest command, and a missing ichigo becomes a readable message in the pane the user
# is already looking at instead of a pane that opens and immediately closes.
set -uo pipefail

if ! command -v ichigo >/dev/null 2>&1; then
  cat <<'EOF'
herdr-api-client: `ichigo` was not found on PATH.

This plugin opens ichigo; it does not bundle it. Install it with one of:

  brew install playsthisgame/tap/ichigo
  cargo install ichigo

  # or grab a release binary:
  # https://github.com/playsthisgame/ichigo/releases

Then reopen this pane. If ichigo is installed but not found, check that its install
directory is on the PATH of the shell herdr's server was started from — a plugin pane
inherits the server's environment, not your interactive shell's.

Press any key to close.
EOF
  # Hold the pane open so the message is readable. Without a tty (no interactive read),
  # fall back to a timed pause rather than exiting instantly.
  read -r -n 1 -s || sleep 30
  exit 1
fi

exec ichigo
