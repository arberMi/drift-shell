import QtQuick
import QtQuick.Effects

Item {
    id: root
    // Optional children are placed inside the rounded, fading content layer.
    default property alias contentItem: center.data
    property alias leading: leading
    property alias center: center
    property alias trailing: trailing
    signal requestedState(string name)

    state: "idle"
    readonly property real targetWidth: state === "idle" ? Theme.idleWidth
        : state === "compact" ? Theme.compactWidth : Theme.expandedWidth
    readonly property real targetHeight: state === "large" ? Theme.largeHeight
        : state === "expanded" ? Theme.expandedHeight : Theme.idleHeight
    readonly property real targetRadius: state === "large" ? Theme.largeRadius
        : state === "expanded" ? Theme.expandedRadius : Theme.idleHeight / 2

    // Interpolate all three dimensions with the same progress, including on
    // interruption. Capture the currently rendered values before retargeting.
    property real fromWidth: Theme.idleWidth
    property real fromHeight: Theme.idleHeight
    property real fromRadius: Theme.idleHeight / 2
    property real toWidth: Theme.idleWidth
    property real toHeight: Theme.idleHeight
    property real toRadius: Theme.idleHeight / 2
    property real progress: 1
    property real hoverScale: pointer.containsMouse && state === "idle" ? Theme.hoverFactor : 1
    readonly property real cornerRadius: Math.min(height / 2, Math.max(0,
        (fromRadius + (toRadius - fromRadius) * progress) * hoverScale))
    width: (fromWidth + (toWidth - fromWidth) * progress) * hoverScale
    height: (fromHeight + (toHeight - fromHeight) * progress) * hoverScale

    property bool collapsing: false
    function retarget() {
        shapeMotion.stop()
        contentMotion.stop()
        const currentWidth = width / hoverScale
        const currentHeight = height / hoverScale
        const currentRadius = cornerRadius / hoverScale
        fromWidth = currentWidth
        fromHeight = currentHeight
        fromRadius = currentRadius
        toWidth = targetWidth
        toHeight = targetHeight
        toRadius = targetRadius
        collapsing = toHeight < fromHeight || (toHeight === fromHeight && toWidth < fromWidth)
        progress = 0
        shapeMotion.start()
        contentMotion.start()
    }
    onStateChanged: retarget()

    SequentialAnimation {
        id: shapeMotion
        PauseAnimation { duration: root.collapsing ? Theme.contentFadeOut : 0 }
        NumberAnimation {
            target: root
            property: "progress"
            to: 1
            duration: root.collapsing ? Theme.collapseDuration : Theme.expandDuration
            easing.type: root.collapsing ? Easing.OutCubic : Easing.OutBack
            easing.overshoot: Theme.overshoot
        }
    }

    SequentialAnimation {
        id: contentMotion
        PauseAnimation { duration: root.collapsing ? 0 : Theme.contentDelay }
        NumberAnimation {
            target: content
            property: "opacity"
            to: root.state === "idle" ? 0 : 1
            duration: root.state === "idle" ? Theme.contentFadeOut : Theme.contentFadeIn
            easing.type: Easing.OutCubic
        }
    }

    Behavior on hoverScale {
        NumberAnimation {
            duration: Theme.hoverDuration
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        id: surface
        anchors.fill: parent
        color: Theme.fill
        radius: root.cornerRadius
        antialiasing: true
        layer.enabled: true
        layer.smooth: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Theme.fill
            shadowOpacity: Theme.shadowOpacity * Math.min(1, Math.max(0,
                (root.height - Theme.idleHeight) / (Theme.expandedHeight - Theme.idleHeight)))
            shadowBlur: Theme.shadowBlur
            shadowVerticalOffset: -Theme.shadowOffset
        }
    }

    // A rounded alpha mask clips future content to the animated surface.
    Item {
        id: clipSource
        anchors.fill: parent
        visible: false
        layer.enabled: true
        Rectangle {
            anchors.fill: parent
            radius: root.cornerRadius
            color: "white"
            antialiasing: true
        }
    }
    Item {
        id: content
        anchors.fill: parent
        opacity: 0
        scale: Theme.contentStartScale + (1 - Theme.contentStartScale) * opacity
        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: clipSource
        }
        Item { id: leading; anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter }
        Item { id: center; anchors.centerIn: parent }
        Item { id: trailing; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton)
                root.requestedState(root.state === "idle" ? "expanded" : "idle")
            else if (mouse.button === Qt.RightButton)
                root.requestedState(root.state === "large" ? "idle" : "large")
            else if (mouse.button === Qt.MiddleButton)
                root.requestedState(root.state === "compact" ? "idle" : "compact")
        }
    }
}
