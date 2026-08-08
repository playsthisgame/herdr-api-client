# herdr-api-client

Open an HTTP client in a [herdr](https://herdr.dev) split pane or tab, without leaving the
terminal. `prefix+i` puts it beside your work; `prefix+shift+i` gives it a full tab.

The client is [ichigo](https://github.com/playsthisgame/ichigo) — a TUI HTTP client that
stores named request configs as YAML, either per-project in `.ichigo/` or globally in
`~/.config/ichigo/`. Because ichigo resolves configs local-first, the pane opens in the
workspace's working directory and picks up *that* project's (or that worktree's) requests
automatically.

## Demo

https://github.com/user-attachments/assets/9fdc2014-5304-4c04-b4ca-e6c167e881f8

## Requirements

- herdr 0.7.0+
- ichigo — this plugin opens it, it does not bundle it (see
  [Why ichigo isn't bundled](#why-ichigo-isnt-bundled)):

  ```sh
  curl --proto '=https' --tlsv1.2 -LsSf \
    https://github.com/playsthisgame/ichigo/releases/latest/download/ichigo-installer.sh | sh

  # or, if you have a Rust toolchain:
  cargo install ichigo
  ```

  Order does not matter — installing the plugin first is fine, and its install-time check
  will just tell you the client is still missing.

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

## Why ichigo isn't bundled

Most herdr plugins ship the binary they open, because that binary exists only to be that
pane — nobody runs `herdr-file-viewer` from a shell. ichigo is not like that. It is a
general-purpose CLI with its own release cycle that you already run directly
(`ichigo run my-request`), so a vendored second copy would sit at a different version from
the one on your `PATH` while both read and write the same `.ichigo/*.yaml` files. The
failure that produces — the pane writing a config field your CLI can't parse, inside your
own project — is worse than anything bundling would have prevented.

Bundling would also mean carrying release-matching, checksum verification and a
build-from-source fallback for a toolchain the user may not have, to install something
ichigo's own installer already installs properly.

What bundling *would* have fixed is a real problem, just a smaller one: a plugin pane
inherits the `PATH` of the shell that started herdr's **server**, not your interactive
shell, so an ichigo in `~/.cargo/bin` can be invisible to the pane even though it works
fine in your terminal. That is handled directly instead — see below.

## Finding ichigo

The pane resolves the binary in this order:

1. `ichigo_path` in `$HERDR_PLUGIN_CONFIG_DIR/config.toml` (`herdr plugin config-dir
   herdr-api-client` prints the directory). A leading `~` is expanded; an entry pointing at
   something non-executable is ignored rather than fatal.
2. `ichigo` on `PATH`.
3. `$CARGO_HOME/bin` (or `~/.cargo/bin`), `~/.local/bin`, `/opt/homebrew/bin`,
   `/usr/local/bin` — where ichigo's documented installers actually put it.

So a standard install works untouched, and a non-standard one needs one line:

```toml
# ~/.config/herdr/plugins/config/herdr-api-client/config.toml
ichigo_path = "~/some/other/place/ichigo"
```

If nothing is found the pane stays open with install instructions rather than closing
instantly.

## How it works

The manifest declares one `[[panes]]` entrypoint, two `[[actions]]` whose launcher scripts
call `herdr plugin pane open` with `--placement split` and `--placement tab`, and a
`[[build]]` step that only *checks* for ichigo — it never installs anything, and always
exits 0, so a missing client reports itself at install time without failing the install.
The launchers reach herdr through `$HERDR_BIN_PATH`, which herdr injects into every
action's environment. That is the entire plugin; nothing is compiled.

Two details are load-bearing, both verified against herdr 0.8.0:

**The launchers pass an explicit `--cwd`.** `herdr plugin pane open` defaults a pane's cwd
to the *plugin root*, not the workspace. Left at the default, ichigo opens against this
plugin's own directory, finds no `.ichigo/`, and lists only your global requests — the
project's are silently absent. The launchers read `focused_pane_cwd` (falling back to
`workspace_cwd`) out of `HERDR_PLUGIN_CONTEXT_JSON` and pass it through.

**The pane command is reached through `$HERDR_PLUGIN_ROOT`, not a relative path.** herdr
resolves a relative pane command against the pane's cwd, so `./scripts/foo.sh` combined
with the `--cwd` above is an immediate `No such file or directory` and a pane that dies
before it draws. herdr exports `HERDR_PLUGIN_ROOT` into the pane environment, so the
manifest names the launcher absolutely and the resolution logic stays in a readable,
testable script instead of a blob of shell wedged into TOML.

## Not yet implemented

**Launch-or-focus toggling.** Today each keypress opens another pane. Making the key focus
an existing API client pane — and close it when it is already focused — means reading
`herdr pane list` and picking out this plugin's panes (they carry `"label": "API Client"`).
herdr 0.8.0 has `herdr plugin pane focus` and `close`, so the herdr side is a one-liner;
the missing piece is JSON parsing in the launcher without taking a `jq` dependency.

## License

MIT
