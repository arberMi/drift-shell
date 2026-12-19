import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

ShellRoot {
    id: root

    property bool open: Quickshell.env("CHEATSHEET_OPEN") === "1"

    function toggle(): void {
        open = !open
    }

    function show(): void {
        open = true
    }

    function hide(): void {
        open = false
    }

    IpcHandler {
        target: "cheatsheet"
        function toggle(): void { root.toggle() }
        function show(): void { root.show() }
        function hide(): void { root.hide() }
    }

    PanelWindow {
        id: panel
        visible: root.open || fadeTimer.running
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"
        WlrLayershell.namespace: "quickshell-cheatsheet"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusiveZone: -1

        Timer {
            id: fadeTimer
            interval: Theme.animDuration + 20
        }

        Connections {
            target: root
            function onOpenChanged() {
                if (!root.open)
                    fadeTimer.restart()
            }
        }

        Cheatsheet {
            anchors.fill: parent
            showing: root.open
            onCloseRequested: root.hide()
        }
    }
}
