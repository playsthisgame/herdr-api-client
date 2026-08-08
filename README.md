# herdr-api-client

Open an HTTP client in a [herdr](https://herdr.dev) split pane or tab, without leaving the
terminal. `prefix+i` puts it beside your work; `prefix+shift+i` gives it a full tab.

The client is [ichigo](https://github.com/playsthisgame/ichigo) — a TUI HTTP client that
stores named request configs as YAML, either per-project in `.ichigo/` or globally in
`~/.config/ichigo/`. Because ichigo resolves configs local-first, the pane opens in the
workspace's working directory and picks up *that* project's (or that worktree's) requests
automatically.

## Requirements

- herdr 0.7.0+
- ichigo on your `PATH` — this plugin opens it, it does not bundle it:

  ```sh
  brew install playsthisgame/tap/ichigo
  # or: cargo install ichigo
  # or: https://github.com/playsthisgame/ichigo/releases
  ```

## Install

```sh
herdr plugin install playsthisgame/herdr-api-client
```

Then add the keybindings to `~/.config/herdr/config.toml`:

```toml
[[keys.command]]
key = "prefix+i"
type = "plugin_action"
command = "herdr-api-client.open"
description = "open API client in split"

[[keys.command]]
key = "prefix+shift+i"
type = "plugin_action"
command = "herdr-api-client.open-tab"
description = "open API client in tab"
```

and reload:

```sh
herdr server reload-config
```

The keybindings are yours to choose — the plugin only exposes the two action ids
(`herdr-api-client.open` and `herdr-api-client.open-tab`). Pick different keys if `i` is
already taken in your config.

## Usage

Press `prefix+i` and ichigo opens in a split to the right, focused, in the current
workspace's directory. Everything from there is ichigo's own TUI — `?` shows its keymap.

Each invocation opens a new pane; close it as you would any other (`prefix+x` by default).
Launch-or-focus toggling is not implemented yet — see below.

## How it works

There is no compiled component and no `[[build]]` step. The manifest declares one
`[[panes]]` entrypoint whose command is `scripts/api-client-pane.sh` (which resolves
`ichigo` on `PATH` and execs it), plus two `[[actions]]` whose launcher scripts call
`herdr plugin pane open` with `--placement split` and `--placement tab` respectively.
That is the entire plugin.

The launchers reach herdr through `$HERDR_BIN_PATH`, which herdr injects into every action's
environment. No `--cwd` is passed anywhere, deliberately: the pane inherits the workspace's
directory, and that inheritance is what makes per-project request collections work.

If `ichigo` is missing, the pane opens and prints install instructions rather than closing
instantly. A common cause of "installed but not found" is PATH: a plugin pane inherits the
environment of the shell that started herdr's server, not your interactive shell.

## Not yet implemented

**Launch-or-focus toggling.** Today each keypress opens another pane. Making the key
focus an existing API client pane (and close it when it is already focused) means reading
`herdr pane list` and identifying this plugin's panes in the JSON — worth doing, but it
needs `jq` or an equivalent in the launcher.

## License

MIT
