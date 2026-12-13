pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root

    // Change this to switch themes:
    // catppuccin, tokyonight, gruvbox, nord, dracula, rosepine, everforest, kanagawa
    property string current: "catppuccin"

    // Order: bg, fg, red, green, yellow, blue, purple
    readonly property var themes: ({
        catppuccin: ["#1e1e2e", "#cdd6f4", "#f38ba8", "#a6e3a1", "#f9e2af", "#89b4fa", "#cba6f7"],
        tokyonight: ["#1a1b26", "#c0caf5", "#f7768e", "#9ece6a", "#e0af68", "#7aa2f7", "#bb9af7"],
        gruvbox:    ["#282828", "#ebdbb2", "#fb4934", "#b8bb26", "#fabd2f", "#83a598", "#d3869b"],
        nord:       ["#2e3440", "#d8dee9", "#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead"],
        dracula:    ["#282a36", "#f8f8f2", "#ff5555", "#50fa7b", "#f1fa8c", "#8be9fd", "#bd93f9"],
        rosepine:   ["#191724", "#e0def4", "#eb6f92", "#31748f", "#f6c177", "#9ccfd8", "#c4a7e7"],
        everforest: ["#2d353b", "#d3c6aa", "#e67e80", "#a7c080", "#dbbc7f", "#7fbbb3", "#d699b6"],
        kanagawa:   ["#1f1f28", "#dcd7ba", "#c34043", "#76946a", "#c0a36e", "#7e9cd8", "#957fb8"]
    })

    readonly property var palette: themes[current] ?? themes.catppuccin

    readonly property color bg: palette[0]
    readonly property color fg: palette[1]
    readonly property color red: palette[2]
    readonly property color green: palette[3]
    readonly property color yellow: palette[4]
    readonly property color blue: palette[5]
    readonly property color purple: palette[6]
}
