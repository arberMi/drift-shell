pragma Singleton
import QtQuick

QtObject {
    // Palette matched to scheme/current.lua
    readonly property color background: "#0a1612"
    readonly property color surface: "#0a1612"
    readonly property color surfaceContainerLowest: "#05100d"
    readonly property color surfaceContainerLow: "#121e1a"
    readonly property color surfaceContainer: "#16221e"
    readonly property color surfaceContainerHigh: "#202c28"
    readonly property color surfaceContainerHighest: "#2b3733"
    readonly property color fgSurface: "#d8e6de"
    readonly property color fgSurfaceVariant: "#bccac3"
    readonly property color outline: "#86948d"
    readonly property color outlineVariant: "#3d4944"
    readonly property color primary: "#00e0b4"
    readonly property color fgPrimary: "#00382b"
    readonly property color primaryContainer: "#00513f"
    readonly property color fgPrimaryContainer: "#20ffce"
    readonly property color secondary: "#a0d0ca"
    readonly property color secondaryContainer: "#1f4e4a"
    readonly property color tertiary: "#8cd2d9"
    readonly property color scrim: "#b805100d"

    // Layout & motion
    readonly property real cardMaxWidth: 1180
    readonly property real cardMaxHeight: 780
    readonly property real cardRadius: 24
    readonly property real sectionRadius: 16
    readonly property real keyRadius: 7
    readonly property int animDuration: 220
    readonly property string fontFamily: "Inter, Noto Sans, sans-serif"
    readonly property string monoFamily: "JetBrains Mono, monospace"
}
