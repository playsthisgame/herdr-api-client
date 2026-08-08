#!/usr/bin/env bash
# The command herdr runs inside the API client pane. Resolves ichigo, then execs it.
#
# The manifest reaches this file through "$HERDR_PLUGIN_ROOT" rather than a relative path:
# herdr resolves a relative pane command against the pane's cwd, and the launchers set that
# cwd to the user's project, so `./scripts/...` would not exist there. HERDR_PLUGIN_ROOT is
# exported into the pane environment (verified on herdr 0.8.0).
#
# Why resolution is more than `exec ichigo`: a pane inherits the PATH of the shell that
# started herdr's *server*, not your interactive shell. A user whose ichigo came from
# `cargo install` or cargo-dist's installer has it in a directory their profile adds to
# PATH — which a server started from a launcher, a login shell, or a different terminal may
# never have seen. Falling back to the well-known install locations turns "installed but
# invisible" from a dead pane into a working one.
set -uo pipefail

CONFIG_FILE="${HERDR_PLUGIN_CONFIG_DIR:-}/config.toml"

# Print the path to an ichigo binary, or nothing. Checked in order of authority: an explicit
# user override, then PATH, then the locations ichigo's documented installers use.
resolve_ichigo() {
  local candidate

  # 1. Explicit override — the escape hatch for a non-standard install. Read with sed rather
  #    than a TOML parser to avoid depending on jq/python3 for one scalar.
  if [ -n "${HERDR_PLUGIN_CONFIG_DIR:-}" ] && [ -r "$CONFIG_FILE" ]; then
    candidate=$(sed -n 's/^[[:space:]]*ichigo_path[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' \
      "$CONFIG_FILE" | tail -n 1)
    # Expand a leading ~ so the config can be written the way a user would type it.
    case "$candidate" in "~/"*) candidate="$HOME/${candidate#\~/}" ;; esac
    if [ -n "$candidate" ] && [ -x "$candidate" ]; then
      printf '%s' "$candidate"
      return 0
    fi
  fi

  # 2. PATH — the normal case.
  if candidate=$(command -v ichigo 2>/dev/null) && [ -n "$candidate" ]; then
    printf '%s' "$candidate"
    return 0
  fi

  # 3. Where ichigo's installers actually put it: `cargo install` uses $CARGO_HOME/bin, and
  #    cargo-dist's shell installer uses ~/.local/bin (or CARGO_HOME when it finds one).
  #    Homebrew prefixes are included for the day a tap exists.
  for candidate in \
    "${CARGO_HOME:-$HOME/.cargo}/bin/ichigo" \
    "$HOME/.local/bin/ichigo" \
    "/opt/homebrew/bin/ichigo" \
    "/usr/local/bin/ichigo"; do
    if [ -x "$candidate" ]; then
      printf '%s' "$candidate"
      return 0
    fi
  done
}

ichigo_bin="$(resolve_ichigo)"

if [ -z "$ichigo_bin" ]; then
  cat <<EOF

herdr-api-client: could not find the \`ichigo\` binary.

This plugin opens ichigo; it does not bundle it. Install it with either:

  curl --proto '=https' --tlsv1.2 -LsSf \\
    https://github.com/playsthisgame/ichigo/releases/latest/download/ichigo-installer.sh | sh

  cargo install ichigo

Already installed? This pane inherits the PATH of the shell that started herdr's
server, not your interactive shell, so an install under a directory your profile
adds to PATH can be invisible here. Point at it directly instead:

  mkdir -p "${HERDR_PLUGIN_CONFIG_DIR:-~/.config/herdr/plugins/config/herdr-api-client}"
  echo 'ichigo_path = "'"\$(command -v ichigo || echo /path/to/ichigo)"'"' \\
    >> "${HERDR_PLUGIN_CONFIG_DIR:-~/.config/herdr/plugins/config/herdr-api-client}/config.toml"

Press any key to close.
EOF
  # Hold the pane open so the message is readable. Without a tty there is nothing to wait
  # on, so pause instead of vanishing.
  read -r -n 1 -s || sleep 30
  exit 127
fi

exec "$ichigo_bin"
