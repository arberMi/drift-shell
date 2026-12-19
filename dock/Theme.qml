pragma Singleton
import QtQuick

QtObject {
    // Logical pixels are scaled together. Change this value to resize the dock.
    readonly property real scale: 1.0
    readonly property color fill: "#000000"
    readonly property real bottomMargin: 8 * scale
    readonly property real shadowMargin: 40 * scale
    readonly property real idleWidth: 126 * scale
    readonly property real idleHeight: 37 * scale
    readonly property real compactWidth: 190 * scale
    readonly property real expandedWidth: 371 * scale
    readonly property real expandedHeight: 84 * scale
    readonly property real largeHeight: 200 * scale
    readonly property real expandedRadius: 42 * scale
    readonly property real largeRadius: 44 * scale
    readonly property real hoverFactor: 1.05
    // Durations are in milliseconds. OutBack supplies a small overshoot.
    readonly property int expandDuration: 420
    readonly property int collapseDuration: 340
    readonly property int hoverDuration: 180
    readonly property int contentDelay: 100
    readonly property int contentFadeIn: 220
    readonly property int contentFadeOut: 120
    readonly property real overshoot: 0.8
    readonly property real contentStartScale: 0.92
    readonly property real shadowOpacity: 0.35
    readonly property real shadowBlur: 0.9
    readonly property real shadowOffset: 6 * scale
    readonly property int exclusiveZone: 0
}
