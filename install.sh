#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./install.sh [--no-packages]

Install drift-shell's Hyprland configuration on Arch Linux or CachyOS.
The default also installs packages with pacman. Use --no-packages if the
dependencies are already installed or you manage them yourself.
EOF
}

install_packages=true
for argument in "$@"; do
    case "$argument" in
        --no-packages) install_packages=false ;;
        --help|-h) usage; exit 0 ;;
        *) printf 'Unknown option: %s\n' "$argument" >&2; usage >&2; exit 2 ;;
    esac
done

fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

[[ $EUID -ne 0 ]] || fail "Run as your normal user, without sudo."
[[ -n ${HOME:-} && -d $HOME ]] || fail "HOME must be an existing directory."

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
config_dir=$(realpath -m -- "$HOME/.config")
if [[ -n ${XDG_CONFIG_HOME:-} && $(realpath -m -- "$XDG_CONFIG_HOME") != "$config_dir" ]]; then
    fail "This config uses ~/.config. Unset XDG_CONFIG_HOME or set it to ~/.config."
fi

files=(hyprland.lua variables.lua)
directories=(hyprland cheatsheet dock island scheme theme utils)
for file in "${files[@]}"; do
    [[ -f $source_dir/$file ]] || fail "Missing $source_dir/$file."
done
for directory in "${directories[@]}"; do
    [[ -d $source_dir/$directory ]] || fail "Missing $source_dir/$directory."
done

destination="$config_dir/hypr"
resolved_destination=$(realpath -m -- "$destination")
if [[ $source_dir == "$resolved_destination/"* ]]; then
    fail "Move the repository outside $destination before installing."
fi

if "$install_packages"; then
    command -v pacman >/dev/null || fail "Automatic package installation requires pacman. Use --no-packages to install manually."
    command -v sudo >/dev/null || fail "sudo is required for pacman. Use --no-packages to install manually."
    packages=(
        hyprland xdg-desktop-portal-hyprland uwsm quickshell
        gnome-keyring polkit-gnome geoclue gammastep bluez-utils
        wl-clipboard cliphist trash-cli fuzzel foot grim slurp swappy hyprpicker
        brightnessctl playerctl wireplumber libnotify awww gpu-screen-recorder ydotool
        fish btop python glib2 firefox mousepad nautilus pwvucontrol adwaita-cursors
    )
    printf 'Installing packages and updating the system with pacman.\n'
    sudo pacman -Syu --needed -- "${packages[@]}"
fi

mkdir -p -- "$config_dir" "$config_dir/drift-shell"
if [[ $source_dir == "$resolved_destination" ]]; then
    printf 'Configuration already lives at %s. Leaving the checkout in place.\n' "$destination"
else
    staging=$(mktemp -d -- "$config_dir/.drift-shell-install.XXXXXXXX")
    backup=""
    installed=false
    cleanup() {
        status=$?
        if [[ $installed == false && -n $backup && ( -e $backup/hypr || -L $backup/hypr ) && ! -e $destination && ! -L $destination ]]; then
            mv -T -- "$backup/hypr" "$destination" || printf 'Restore your config from %s/hypr\n' "$backup" >&2
        fi
        if [[ -n $staging && -d $staging ]]; then
            rm -rf -- "$staging"
        fi
        exit "$status"
    }
    trap cleanup EXIT

    for file in "${files[@]}" "${directories[@]}"; do
        cp -a -- "$source_dir/$file" "$staging/"
    done

    if [[ -e $destination || -L $destination ]]; then
        backup=$(mktemp -d -- "$config_dir/hypr.backup.XXXXXXXX")
        mv -T -- "$destination" "$backup/hypr"
        printf 'Previous configuration backed up to %s/hypr\n' "$backup"
    fi
    mv -T -- "$staging" "$destination"
    staging=""
    installed=true
    trap - EXIT
    printf 'Installed configuration to %s\n' "$destination"
fi

if [[ ! -e $config_dir/drift-shell/hypr-vars.lua && ! -e $config_dir/caelestia/hypr-vars.lua ]]; then
    cat > "$config_dir/drift-shell/hypr-vars.lua" <<'EOF'
return {
    browser = "firefox",
    editor = "mousepad",
    cursorTheme = "Adwaita",
    qtPlatformTheme = "",
    trashRetentionDays = 0,
}
EOF
    printf 'Created %s/drift-shell/hypr-vars.lua\n' "$config_dir"
fi

printf '\nDone. Choose Hyprland in your display manager or start your usual Hyprland session.\n'
printf 'The main Quickshell bar is separate from this repository. See README.md for details.\n'
