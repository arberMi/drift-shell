import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

ShellRoot {
    id: root
    // Quickshell.screens is ordered by the platform. Select its first screen
    // when only one island is wanted.
    property bool primaryOnly: false
    property string islandState: "idle"

    function setState(name: string): void {
        if (["idle", "compact", "expanded", "large"].indexOf(name) !== -1)
            islandState = name
    }

    function toggle(): void {
        setState(islandState === "idle" ? "expanded" : "idle")
    }

    IpcHandler {
        target: "island"
        function setState(name: string): void { root.setState(name) }
        function toggle(): void { root.toggle() }
    }

    Variants {
        model: root.primaryOnly ? Quickshell.screens.slice(0, 1) : Quickshell.screens
        PanelWindow {
            id: panel
            required property var modelData
            screen: modelData
            anchors { top: true }
            implicitWidth: Math.ceil(Theme.expandedWidth + 2 * Theme.shadowMargin)
            implicitHeight: Math.ceil(Theme.topMargin + Theme.largeHeight + 2 * Theme.shadowMargin)
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusiveZone: Theme.exclusiveZone

            Island {
                id: island
                anchors.top: parent.top
                anchors.topMargin: Theme.topMargin
                anchors.horizontalCenter: parent.horizontalCenter
                state: root.islandState
                onRequestedState: name => root.setState(name)
            }

            mask: Region {
                item: island
                radius: Math.round(island.cornerRadius)
            }
        }
    }
}
