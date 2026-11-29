# herdr-move-tab

A [herdr](https://herdr.dev) plugin that moves a tab to another workspace. herdr has no built-in way to do this (`herdr tab` can't move across workspaces), so this plugin does it with `herdr pane move`.

Run the action on a tab, pick a workspace in an `fzf` popup, and every pane in the tab moves into a new tab there, keeping the tab's name. Panes after the first are split to the right of the first.

## Install

```sh
herdr plugin install shatteredeagle/herdr-move-tab
```

Requires herdr 0.9 or newer, `fzf`, and `jq` on your PATH (Linux or macOS).

## Use

Bind a key in `~/.config/herdr/config.toml`:

```toml
[[keys.command]]
key = "prefix+m"
type = "plugin_action"
command = "shatteredeagle.move-tab.move"
description = "move tab to workspace"
```

Then `herdr server reload-config`. You can also run it from the CLI:

```sh
herdr plugin action invoke shatteredeagle.move-tab.move
```

The action declares the `tab` and `pane` contexts. I haven't confirmed whether herdr shows plugin actions in its right-click menus, so a keybinding is the supported way in.

## Limitations

- Moving across workspaces gives every pane a new pane ID (herdr behavior). The running processes keep working.
- A tab's split layout is flattened into a row of right-hand splits.
- Moves that involve a zoomed tab are refused by herdr. Unzoom first.
- The popup lists every workspace except the one the tab is already in.

## How it works

`launch.sh` (the action) opens the `picker` popup pane and passes it the tab id. `picker.sh` lists workspaces with `herdr workspace list`, lets you pick with `fzf`, then calls `herdr pane move <pane> --workspace <id> --new-tab` for the first pane and `--tab <new> --split right` for the rest.

## License

MIT
