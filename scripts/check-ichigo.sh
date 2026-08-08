#!/usr/bin/env bash
# Install-time check. Runs as the manifest's [[build]] step.
#
# This CHECKS for ichigo; it never installs it. Installing software on someone's machine as
# a side effect of adding a herdr plugin is not a thing a plugin should do quietly, and
# herdr does not sandbox what a build step runs — the restraint has to come from here.
#
# It also always exits 0. A missing ichigo is worth telling the user about at install time
# rather than at their first keypress, but it is not a reason to fail the install: plenty of
# people will reasonably install the plugin first and the client second.
set -uo pipefail

if command -v ichigo >/dev/null 2>&1; then
  printf 'herdr-api-client: found %s (%s)\n' \
    "$(command -v ichigo)" "$(ichigo --version 2>/dev/null || echo 'version unknown')"
  exit 0
fi

cat <<'EOF'
herdr-api-client: `ichigo` is not on PATH.

The plugin is installed and will work as soon as ichigo is. Install it with either:

  curl --proto '=https' --tlsv1.2 -LsSf \
    https://github.com/playsthisgame/ichigo/releases/latest/download/ichigo-installer.sh | sh

  cargo install ichigo

The pane also searches ~/.cargo/bin, ~/.local/bin, /opt/homebrew/bin and /usr/local/bin,
so an install into any of those works even if this shell's PATH does not show it.
EOF
exit 0
