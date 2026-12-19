import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

ShellRoot {
    id: root
    // Quickshell.screens is ordered by the platform. Select its first screen
    // when only one dock is wanted.
    property bool primaryOnly: false
    property string dockState: "idle"

    function setState(name: string): void {
        if (["idle", "compact", "expanded", "large"].indexOf(name) !== -1)
            dockState = name
    }

    function toggle(): void {
        setState(dockState === "idle" ? "expanded" : "idle")
    }

    IpcHandler {
        target: "dock"
        function setState(name: string): void { root.setState(name) }
        function toggle(): void { root.toggle() }
    }

    Variants {
        model: root.primaryOnly ? Quickshell.screens.slice(0, 1) : Quickshell.screens
        PanelWindow {
            id: panel
            required property var modelData
            screen: modelData
            anchors { bottom: true }
            implicitWidth: Math.ceil(Theme.expandedWidth + 2 * Theme.shadowMargin)
            implicitHeight: Math.ceil(Theme.bottomMargin + Theme.largeHeight + 2 * Theme.shadowMargin)
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusiveZone: Theme.exclusiveZone

            Dock {
                id: dock
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Theme.bottomMargin
                anchors.horizontalCenter: parent.horizontalCenter
                state: root.dockState
                onRequestedState: name => root.setState(name)
            }

            mask: Region {
                item: dock
                radius: Math.round(dock.cornerRadius)
            }
        }
    }
}
