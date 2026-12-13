#!/usr/bin/env python3
"""Generate Hyprland, fuzzel, foot, and desktop theme files from Theme.qml."""

from __future__ import annotations

import argparse
import os
import re
import shlex
import subprocess
import sys
from pathlib import Path

HYPR_DIR = Path(__file__).resolve().parent.parent
THEME_QML = HYPR_DIR / "Theme.qml"
SCHEME_CURRENT = HYPR_DIR / "scheme" / "current.lua"
THEME_OUT_DIR = HYPR_DIR / "theme"
QUICKSHELL_THEME_QML = Path.home() / ".config" / "quickshell" / "Theme.qml"

# Per-theme accent slot preferences from [bg, fg, red, green, yellow, blue, purple].
ACCENT_ROLES: dict[str, tuple[str, str, str]] = {
    "rosepine": ("yellow", "fg", "purple"),      # Gold + white primary pairing
    "catppuccin": ("purple", "blue", "yellow"),
    "tokyonight": ("blue", "purple", "yellow"),
    "gruvbox": ("yellow", "green", "blue"),
    "nord": ("blue", "fg", "yellow"),
    "dracula": ("purple", "red", "blue"),
    "everforest": ("green", "yellow", "blue"),
    "kanagawa": ("yellow", "blue", "purple"),
}
DEFAULT_ROLES = ("purple", "blue", "yellow")

SLOT_NAMES = ("bg", "fg", "red", "green", "yellow", "blue", "purple")
CURRENT_RE = re.compile(r'^(\s*property\s+string\s+current\s*:\s*")([^"]+)(")', re.MULTILINE)
THEME_ENTRY_RE = re.compile(
    r'^\s*([A-Za-z0-9_]+)\s*:\s*\[\s*((?:"#[0-9a-fA-F]{6}"\s*,?\s*){7})\]',
    re.MULTILINE,
)
HEX_RE = re.compile(r'"#([0-9a-fA-F]{6})"')


def parse_theme_qml(path: Path) -> tuple[str, dict[str, dict[str, str]]]:
    """Return (current_theme, {name: {slot: rrggbb}}) parsed from Theme.qml."""
    text = path.read_text(encoding="utf-8")
    current_match = CURRENT_RE.search(text)
    if not current_match:
        raise ValueError(f"Could not find `property string current` in {path}")
    current = current_match.group(2)

    themes: dict[str, dict[str, str]] = {}
    for match in THEME_ENTRY_RE.finditer(text):
        name = match.group(1)
        hexes = [h.lower() for h in HEX_RE.findall(match.group(2))]
        if len(hexes) == len(SLOT_NAMES):
            themes[name] = dict(zip(SLOT_NAMES, hexes))

    if not themes:
        raise ValueError(f"No valid theme palettes found in {path}")
    return current, themes


def hex_to_rgb(h: str) -> tuple[int, int, int]:
    h = h.lstrip("#")
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)


def rgb_to_hex(rgb: tuple[int, int, int]) -> str:
    return "".join(f"{max(0, min(255, round(c))):02x}" for c in rgb)


def mix(hex_a: str, hex_b: str, t: float) -> str:
    """Blend hex_a toward hex_b by factor t in [0, 1]."""
    ra, ga, ba = hex_to_rgb(hex_a)
    rb, gb, bb = hex_to_rgb(hex_b)
    return rgb_to_hex((ra + (rb - ra) * t, ga + (gb - ga) * t, ba + (bb - ba) * t))


def luminance(hex_color: str) -> float:
    """Compute WCAG 2.x relative luminance."""
    def linearize(channel: int) -> float:
        c = channel / 255.0
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4

    r, g, b = hex_to_rgb(hex_color)
    return 0.2126 * linearize(r) + 0.7152 * linearize(g) + 0.0722 * linearize(b)


def contrast_fg(bg_hex: str, dark_fg: str, light_fg: str) -> str:
    """Pick whichever foreground color gives higher contrast against bg_hex."""
    lum_bg = luminance(bg_hex)
    lum_dark = luminance(dark_fg)
    lum_light = luminance(light_fg)
    ratio_dark = (max(lum_bg, lum_dark) + 0.05) / (min(lum_bg, lum_dark) + 0.05)
    ratio_light = (max(lum_bg, lum_light) + 0.05) / (min(lum_bg, lum_light) + 0.05)
    return dark_fg if ratio_dark >= ratio_light else light_fg


def build_scheme(name: str, p: dict[str, str]) -> dict[str, str]:
    """Derive the full Caelestia/Hyprland scheme table from 7 base colors."""
    bg = p["bg"]
    fg = p["fg"]
    red = p["red"]
    green = p["green"]
    yellow = p["yellow"]
    blue = p["blue"]
    purple = p["purple"]
    cyan = mix(blue, green, 0.45)

    p_slot, s_slot, t_slot = ACCENT_ROLES.get(name, DEFAULT_ROLES)
    primary = p[p_slot]
    secondary = p[s_slot]
    tertiary = p[t_slot]

    is_light = luminance(bg) > 0.45
    dark_anchor = fg if is_light else bg
    light_anchor = bg if is_light else fg

    on_primary = contrast_fg(primary, dark_anchor, light_anchor)
    on_secondary = contrast_fg(secondary, dark_anchor, light_anchor)
    on_tertiary = contrast_fg(tertiary, dark_anchor, light_anchor)
    on_error = contrast_fg(red, dark_anchor, light_anchor)
    on_success = contrast_fg(green, dark_anchor, light_anchor)

    primary_container = mix(primary, bg, 0.35)
    secondary_container = mix(secondary, bg, 0.55)
    tertiary_container = mix(tertiary, bg, 0.35)
    error_container = mix(red, bg, 0.55)
    success_container = mix(green, bg, 0.55)

    surface_dim = mix(bg, "000000", 0.08) if not is_light else mix(bg, "000000", 0.05)
    surface_lowest = mix(bg, "000000", 0.22) if not is_light else mix(bg, "ffffff", 0.35)
    surface_low = mix(bg, fg, 0.04)
    surface_container = mix(bg, fg, 0.07)
    surface_high = mix(bg, fg, 0.11)
    surface_highest = mix(bg, fg, 0.16)
    surface_bright = mix(bg, fg, 0.20)
    surface_variant = mix(bg, fg, 0.24)
    on_surface_variant = mix(fg, bg, 0.18)
    outline = mix(fg, bg, 0.42)
    outline_variant = mix(bg, fg, 0.24)

    return {
        "primary_paletteKeyColor": primary_container,
        "secondary_paletteKeyColor": mix(secondary, bg, 0.45),
        "tertiary_paletteKeyColor": tertiary_container,
        "neutral_paletteKeyColor": mix(bg, fg, 0.45),
        "neutral_variant_paletteKeyColor": mix(bg, fg, 0.44),
        "background": bg,
        "onBackground": fg,
        "surface": bg,
        "surfaceDim": surface_dim,
        "surfaceBright": surface_bright,
        "surfaceContainerLowest": surface_lowest,
        "surfaceContainerLow": surface_low,
        "surfaceContainer": surface_container,
        "surfaceContainerHigh": surface_high,
        "surfaceContainerHighest": surface_highest,
        "onSurface": fg,
        "surfaceVariant": surface_variant,
        "onSurfaceVariant": on_surface_variant,
        "inverseSurface": fg,
        "inverseOnSurface": mix(bg, fg, 0.14),
        "outline": outline,
        "outlineVariant": outline_variant,
        "shadow": "000000",
        "scrim": "000000",
        "surfaceTint": primary,
        "primary": primary,
        "onPrimary": on_primary,
        "primaryContainer": primary_container,
        "onPrimaryContainer": contrast_fg(primary_container, dark_anchor, "ffffff"),
        "inversePrimary": mix(primary, bg, 0.45),
        "secondary": secondary,
        "onSecondary": on_secondary,
        "secondaryContainer": secondary_container,
        "onSecondaryContainer": contrast_fg(secondary_container, dark_anchor, light_anchor),
        "tertiary": tertiary,
        "onTertiary": on_tertiary,
        "tertiaryContainer": tertiary_container,
        "onTertiaryContainer": contrast_fg(tertiary_container, dark_anchor, light_anchor),
        "error": red,
        "onError": on_error,
        "errorContainer": error_container,
        "onErrorContainer": mix(red, fg, 0.55),
        "primaryFixed": mix(primary, light_anchor, 0.30),
        "primaryFixedDim": primary,
        "onPrimaryFixed": on_primary,
        "onPrimaryFixedVariant": mix(primary, dark_anchor, 0.55),
        "secondaryFixed": mix(secondary, light_anchor, 0.30),
        "secondaryFixedDim": secondary,
        "onSecondaryFixed": on_secondary,
        "onSecondaryFixedVariant": secondary_container,
        "tertiaryFixed": mix(tertiary, light_anchor, 0.30),
        "tertiaryFixedDim": tertiary,
        "onTertiaryFixed": on_tertiary,
        "onTertiaryFixedVariant": mix(tertiary, dark_anchor, 0.45),
        "term0": surface_high,
        "term1": red,
        "term2": green,
        "term3": yellow,
        "term4": blue,
        "term5": purple,
        "term6": cyan,
        "term7": fg,
        "term8": outline,
        "term9": mix(red, fg, 0.20),
        "term10": mix(green, fg, 0.20),
        "term11": mix(yellow, fg, 0.20),
        "term12": mix(blue, fg, 0.20),
        "term13": mix(purple, fg, 0.20),
        "term14": mix(cyan, fg, 0.20),
        "term15": "ffffff" if not is_light else bg,
        "rosewater": mix(red, fg, 0.50),
        "flamingo": mix(red, purple, 0.35),
        "pink": mix(purple, red, 0.40),
        "mauve": purple,
        "red": red,
        "maroon": mix(red, yellow, 0.25),
        "peach": mix(yellow, red, 0.40),
        "yellow": yellow,
        "green": green,
        "teal": cyan,
        "sky": mix(blue, fg, 0.25),
        "sapphire": mix(blue, purple, 0.25),
        "blue": blue,
        "lavender": mix(purple, blue, 0.40),
        "text": fg,
        "subtext1": on_surface_variant,
        "subtext0": outline,
        "overlay2": mix(fg, bg, 0.50),
        "overlay1": mix(fg, bg, 0.58),
        "overlay0": mix(fg, bg, 0.66),
        "surface2": surface_highest,
        "surface1": surface_high,
        "surface0": surface_container,
        "base": bg,
        "mantle": surface_low,
        "crust": surface_lowest,
        "success": green,
        "onSuccess": on_success,
        "successContainer": success_container,
        "onSuccessContainer": mix(green, fg, 0.55),
    }


def write_scheme_lua(scheme: dict[str, str], path: Path) -> bool:
    lines = ["return {"]
    width = max(len(k) for k in scheme)
    for key, val in scheme.items():
        lines.append(f'    {key:<{width}} = "{val}",')
    lines.append("}")
    new_text = "\n".join(lines) + "\n"
    if path.is_file() and path.read_text(encoding="utf-8") == new_text:
        return False
    path.write_text(new_text, encoding="utf-8")
    return True


def write_fuzzel_files(scheme: dict[str, str], out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    colors = {
        "background": scheme["background"] + "ee",
        "text": scheme["onSurface"] + "ff",
        "prompt": scheme["primary"] + "ff",
        "placeholder": scheme["outline"] + "ff",
        "input": scheme["onSurface"] + "ff",
        "match": scheme["primary"] + "ff",
        "selection": scheme["primary"] + "ff",
        "selection-text": scheme["onPrimary"] + "ff",
        "selection-match": scheme["onPrimary"] + "ff",
        "counter": scheme["outline"] + "ff",
        "border": scheme["primary"] + "ff",
    }

    ini_lines = ["[colors]"] + [f"{k}={v}" for k, v in colors.items()]
    (out_dir / "fuzzel.ini").write_text("\n".join(ini_lines) + "\n", encoding="utf-8")

    args = [f"--override=colors.{k}={v}" for k, v in colors.items()]
    (out_dir / "fuzzel.args").write_text(" ".join(shlex.quote(a) for a in args) + "\n", encoding="utf-8")


def write_foot_files(scheme: dict[str, str], out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    pairs = {
        "foreground": scheme["onSurface"],
        "background": scheme["background"],
        "cursor": f"{scheme['background']} {scheme['primary']}",
        "selection-foreground": scheme["onPrimary"],
        "selection-background": scheme["primary"],
    }
    for idx in range(8):
        pairs[f"regular{idx}"] = scheme[f"term{idx}"]
        pairs[f"bright{idx}"] = scheme[f"term{idx + 8}"]

    section = "colors-light" if luminance(scheme["background"]) > 0.45 else "colors-dark"
    ini_lines = [f"[{section}]"] + [f"{k}={v}" for k, v in pairs.items()]
    (out_dir / "foot.ini").write_text("\n".join(ini_lines) + "\n", encoding="utf-8")

    args = [f"--override={section}.{k}={v}" for k, v in pairs.items()]
    (out_dir / "foot.args").write_text(" ".join(shlex.quote(a) for a in args) + "\n", encoding="utf-8")


def write_gtk_css(scheme: dict[str, str], out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    css = "\n".join([
        f"@define-color accent_bg_color #{scheme['primary']};",
        f"@define-color accent_fg_color #{scheme['onPrimary']};",
        f"@define-color accent_color #{scheme['primary']};",
        f"@define-color window_bg_color #{scheme['background']};",
        f"@define-color window_fg_color #{scheme['onSurface']};",
        f"@define-color view_bg_color #{scheme['surfaceContainerLow']};",
        f"@define-color view_fg_color #{scheme['onSurface']};",
        f"@define-color headerbar_bg_color #{scheme['surfaceContainer']};",
        f"@define-color headerbar_fg_color #{scheme['onSurface']};",
        f"@define-color card_bg_color #{scheme['surfaceContainerHigh']};",
        f"@define-color card_fg_color #{scheme['onSurface']};",
    ]) + "\n"
    (out_dir / "gtk.css").write_text(css, encoding="utf-8")


def update_qml_current(path: Path, theme_name: str) -> None:
    if not path.is_file():
        return
    text = path.read_text(encoding="utf-8")
    updated, count = CURRENT_RE.subn(rf'\g<1>{theme_name}\g<3>', text, count=1)
    if count:
        path.write_text(updated, encoding="utf-8")


def apply_runtime_side_effects(theme_name: str, is_light: bool, notify: bool, reload_hypr: bool) -> None:
    state_home = Path(os.environ.get("XDG_STATE_HOME", str(Path.home() / ".local" / "state")))
    state_dir = state_home / "hypr"
    state_dir.mkdir(parents=True, exist_ok=True)
    (state_dir / "theme").write_text(theme_name + "\n", encoding="utf-8")

    color_scheme = "prefer-light" if is_light else "prefer-dark"
    subprocess.run(
        ["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", color_scheme],
        check=False,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    if reload_hypr:
        subprocess.run(
            ["hyprctl", "reload"],
            check=False,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    if notify:
        subprocess.run(
            ["notify-send", "-u", "low", "-a", "Shell", "Theme updated", theme_name],
            check=False,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("theme", nargs="?", help="Theme name from Theme.qml")
    parser.add_argument("--list", action="store_true", help="List available themes from Theme.qml")
    parser.add_argument("--sync", action="store_true", help="Sync outputs from Theme.qml without notifying")
    parser.add_argument("--no-runtime", action="store_true", help="Skip hyprctl/gsettings/notify-send side effects")
    args = parser.parse_args(argv)

    current, themes = parse_theme_qml(THEME_QML)

    if args.list:
        for name in themes:
            print(name)
        return 0

    target = current if args.sync or not args.theme else args.theme
    if target not in themes:
        print(f"Unknown theme '{target}'. Available: {', '.join(themes)}", file=sys.stderr)
        return 1

    scheme = build_scheme(target, themes[target])
    if target != current:
        update_qml_current(THEME_QML, target)
    update_qml_current(QUICKSHELL_THEME_QML, target)

    scheme_changed = write_scheme_lua(scheme, SCHEME_CURRENT)
    write_fuzzel_files(scheme, THEME_OUT_DIR)
    write_foot_files(scheme, THEME_OUT_DIR)
    write_gtk_css(scheme, THEME_OUT_DIR)

    if not args.no_runtime:
        apply_runtime_side_effects(
            target,
            is_light=luminance(scheme["background"]) > 0.45,
            notify=not args.sync,
            reload_hypr=(not args.sync) or scheme_changed,
        )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
