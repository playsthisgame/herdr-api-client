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
`[[panes]]` entrypoint that runs `ichigo`, plus two `[[actions]]` whose launcher scripts
call `herdr plugin pane open` with `--placement split` and `--placement tab` respectively.
The launchers reach herdr through `$HERDR_BIN_PATH`, which herdr injects into every
action's environment. That is the entire plugin.

Two details are load-bearing, both verified against herdr 0.8.0:

**The launchers pass an explicit `--cwd`.** `herdr plugin pane open` defaults a pane's cwd
to the *plugin root*, not the workspace. Left at the default, ichigo opens against this
plugin's own directory, finds no `.ichigo/`, and lists only your global requests — the
project's are silently absent. The launchers read `focused_pane_cwd` (falling back to
`workspace_cwd`) out of `HERDR_PLUGIN_CONTEXT_JSON` and pass it through.

**The pane command is inline rather than a script path.** herdr resolves a relative pane
command against the pane's cwd, so `./scripts/foo.sh` combined with the `--cwd` above is an
immediate `No such file or directory` and a pane that dies before it draws. The command is
therefore self-contained: a `command -v ichigo` guard, then `exec ichigo`. The guard is
what keeps a missing ichigo on screen as install instructions instead of an unexplained
flash — worth having, because the pane inherits the PATH of the shell that started herdr's
*server*, not your interactive shell, and a `~/.cargo/bin` that is on one but not the other
is an easy trap.

## Not yet implemented

**Launch-or-focus toggling.** Today each keypress opens another pane. Making the key focus
an existing API client pane — and close it when it is already focused — means reading
`herdr pane list` and picking out this plugin's panes (they carry `"label": "API Client"`).
herdr 0.8.0 has `herdr plugin pane focus` and `close`, so the herdr side is a one-liner;
the missing piece is JSON parsing in the launcher without taking a `jq` dependency.

## License

MIT
