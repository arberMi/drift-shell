# vayrex-shell

Hyprland Lua config for CachyOS and Arch. Hyprland loads `~/.config/hypr/hyprland.lua` on startup.

The bar, on-screen display, session menu, notifications, and theme picker are not in this repo. Those binds call `~/.config/quickshell/shell.qml`.

## Packages

Install the session and the tools this config launches:

```bash
sudo pacman -S \
  hyprland xdg-desktop-portal-hyprland uwsm \
  gnome-keyring polkit-gnome geoclue gammastep bluez-utils \
  wl-clipboard cliphist trash-cli \
  fuzzel foot grim slurp swappy hyprpicker \
  brightnessctl playerctl wireplumber libnotify \
  awww gpu-screen-recorder ydotool \
  quickshell fish btop
```

`qtengine` supplies the Qt platform theme set in `hyprland/env.lua`. It is not in the official repositories: https://github.com/kossLAN/qtengine

`wayfreeze` is optional. The frozen-screen screenshot bind uses it when it is installed and falls back to a normal region shot otherwise.

The default cursor is `ZhuYuan-White` at size 24. Install that theme, or change `cursorTheme` and `cursorSize` in `variables.lua`.

Enable the ydotool daemon so the “paste latest clipboard” bind can type:

```bash
systemctl --user enable --now ydotool.service
```

## Install the config

Back up an existing Hyprland config, then clone this repo into its place:

```bash
[ -d ~/.config/hypr ] && mv ~/.config/hypr ~/.config/hypr.bak
git clone https://github.com/arberMi/vayrex-shell.git ~/.config/hypr
```

On first start, Hyprland creates two empty override files if they are missing:

- `~/.config/caelestia/hypr-vars.lua` replaces keys from `variables.lua`. It must `return` a table.
- `~/.config/caelestia/hypr-user.lua` is loaded after the rest of the config for extra Hyprland setup.

Example `hypr-vars.lua`:

```lua
return {
    terminal = "foot",
    browser = "brave",
    cursorTheme = "ZhuYuan-White",
    cursorSize = 24,
}
```

Default app commands live in `variables.lua`: `foot`, `brave`, `codium`, `nautilus`, and `pwvucontrol`. Special-workspace toggles also expect `fish`, `btop`, and whatever apps you enable in `~/.config/caelestia/cli.json`.

## Quickshell

Login runs `quickshell -d`. Volume, brightness, logout, notifications, the control center, and the theme picker run:

```bash
quickshell ipc -p "$HOME/.config/quickshell/shell.qml" --any-display call <target> <action>
```

Install your shell at `~/.config/quickshell/shell.qml` before using those binds. Hyprland itself still starts without it.

## Log in

From the display manager, choose **Hyprland** or **Hyprland (uwsm-managed)**.

From a TTY:

```bash
uwsm start -e -D Hyprland hyprland.desktop
```

Check the config without starting a session:

```bash
hyprland --verify-config
```
