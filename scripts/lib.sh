# Shared helpers for the action launchers. Sourced, not executed.

# Print the directory the API client pane should open in, or nothing if it cannot be
# determined (in which case the caller omits --cwd and lets herdr pick).
#
# This exists because `herdr plugin pane open` defaults a pane's cwd to the PLUGIN ROOT,
# not the workspace — verified on herdr 0.8.0. Left alone, ichigo would open against the
# plugin's own directory, find no `.ichigo/`, and show only global requests: the user's
# project requests would silently be missing.
#
# herdr passes the invocation context as JSON in HERDR_PLUGIN_CONTEXT_JSON. We prefer
# `focused_pane_cwd` (the pane the user was in when they hit the key) over `workspace_cwd`,
# so the client opens against the directory they are actually looking at. Extraction is
# done with sed rather than a JSON parser to avoid depending on jq or python3; the values
# are filesystem paths, which do not contain the quotes or escapes that would need one.
plugin_target_cwd() {
  local ctx="${HERDR_PLUGIN_CONTEXT_JSON:-}"
  [ -n "$ctx" ] || return 0

  local key val
  for key in focused_pane_cwd workspace_cwd; do
    val=$(printf '%s' "$ctx" | sed -n "s/.*\"$key\":\"\([^\"]*\)\".*/\1/p")
    if [ -n "$val" ] && [ -d "$val" ]; then
      printf '%s' "$val"
      return 0
    fi
  done
}
