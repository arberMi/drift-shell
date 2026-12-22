# drift-shell

A Lua-based Hyprland configuration for Arch Linux and CachyOS. It includes
window and workspace controls, media and brightness shortcuts, screenshots,
clipboard history, a keybind cheatsheet, and theme files.

## Install

You need an Arch-based system with Hyprland's Lua configuration support.
The installer works with Arch Linux and CachyOS. Run it as your normal user.

If Git is missing, install it first.

```bash
sudo pacman -Syu --needed git
```

Clone the repository and run the installer.

```bash
git clone https://github.com/arberMi/drift-shell.git "$HOME/.local/share/drift-shell"
cd "$HOME/.local/share/drift-shell"
./install.sh
```

The installer runs a full system update and installs the packages listed in
`install.sh` using pacman. Review the package transaction when prompted. It
then copies the configuration to `~/.config/hypr` and backs up any existing
configuration to `~/.config/hypr.backup.XXXXXXXX/hypr`. It leaves existing
personal overrides untouched.

If you already manage the packages yourself, run

```bash
./install.sh --no-packages
```

The configuration currently expects `~/.config`. A different
`XDG_CONFIG_HOME` is not supported.

### Start Hyprland

Choose **Hyprland** or **Hyprland (uwsm-managed)** in your display manager.
You can check the configuration before logging in.

```bash
hyprland --verify-config -c "$HOME/.config/hypr/hyprland.lua"
```

### What about the bar?

The main Quickshell bar is **not included in this repository**. Installing the
`quickshell` package provides the runtime, but does not install that bar.
If you have the matching shell, place its `shell.qml` and accompanying files
under `~/.config/quickshell/`. Hyprland starts it when that file exists.
The control center, notification panel, session menu, and theme picker need
that shell. The custom lock screen also requires its matching Quickshell
files. The included keybind cheatsheet runs separately.

## Customize

Edit `~/.config/drift-shell/hypr-vars.lua` to override defaults from
`variables.lua`. For example

```lua
return {
    terminal = "foot",
    browser = "firefox",
    editor = "mousepad",
    cursorTheme = "Adwaita",
    cursorSize = 24,
    qtPlatformTheme = "",
    trashRetentionDays = 0,
}
```

The installer creates a starter file only when no override exists. A value of
`0` for `trashRetentionDays` disables automatic trash cleanup. Set a positive
number of days to enable it. Existing installations retain the previous
30-day default unless overridden.

Put additional Hyprland Lua in `~/.config/drift-shell/hypr-user.lua`.
For special-workspace app settings, use `~/.config/drift-shell/cli.json`.
Existing files in `~/.config/caelestia/` remain supported as fallbacks.
Each new-location file takes precedence over its legacy counterpart.

The installer uses Firefox and Mousepad for new overrides. If you keep older
overrides, check that `browser` and `editor` are installed. The optional
Antigravity shortcut requires its app or a different `antigravity` command.

`qtPlatformTheme = ""` leaves the Qt platform theme unset by this config.
To use [qtengine](https://github.com/kossLAN/qtengine), install it separately
and set `qtPlatformTheme = "qtengine"`. To use a custom cursor, install its
theme and change `cursorTheme`.

## Useful shortcuts

| Shortcut | Action |
| --- | --- |
| `Super + Return` | Open terminal |
| `Super + W` | Open browser |
| `Super + E` | Open file manager |
| `Super + /` | Show keybind cheatsheet |
| `Super + V` | Pick clipboard history |
| `Print` | Take a screenshot |

See `variables.lua` for all shortcuts and app commands. Some shortcuts depend
on optional apps or the separate Quickshell bar.
The frozen screenshot shortcut uses `wayfreeze` when available and falls
back to a normal region screenshot. The paste-latest shortcut also requires
the ydotool daemon.

## Update

From the cloned repository, run

```bash
git pull
./install.sh --no-packages
```

Each install backs up the current `~/.config/hypr`. Copy any local changes
you want to keep from the backup, or keep personal settings in
`~/.config/drift-shell/`.
Run `./install.sh` without `--no-packages` if an update adds dependencies.

## License

[MIT](LICENSE)
