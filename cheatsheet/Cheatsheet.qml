import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects

Item {
    id: root

    property bool showing: false
    property string selectedCategory: "all"
    property string searchText: ""

    signal closeRequested()

    onShowingChanged: {
        if (showing) {
            searchInput.text = ""
            searchText = ""
            searchInput.forceActiveFocus()
            scrollArea.contentY = 0
        }
    }

    readonly property var filteredItems: {
        const q = searchText.trim().toLowerCase()
        const cat = selectedCategory
        return KeybindsData.items.filter(item => {
            if (cat !== "all" && item.category !== cat)
                return false
            if (q.length === 0)
                return true
            if (item.label.toLowerCase().indexOf(q) !== -1)
                return true
            if (item.desc && item.desc.toLowerCase().indexOf(q) !== -1)
                return true
            if (item.category.toLowerCase().indexOf(q) !== -1)
                return true
            for (let i = 0; i < item.keys.length; i++) {
                if (item.keys[i].toLowerCase().indexOf(q) !== -1)
                    return true
            }
            return false
        })
    }

    function cycleCategory(step) {
        const cats = KeybindsData.categories
        let idx = 0
        for (let i = 0; i < cats.length; i++) {
            if (cats[i].id === selectedCategory) {
                idx = i
                break
            }
        }
        idx = (idx + step + cats.length) % cats.length
        selectedCategory = cats[idx].id
        scrollArea.contentY = 0
    }

    // Scrim backdrop
    Rectangle {
        anchors.fill: parent
        color: Theme.scrim
        opacity: root.showing ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.closeRequested()
        }
    }

    // Main card container
    Item {
        id: cardWrapper
        anchors.centerIn: parent
        width: Math.min(parent.width - 64, Theme.cardMaxWidth)
        height: Math.min(parent.height - 64, Theme.cardMaxHeight)

        opacity: root.showing ? 1.0 : 0.0
        scale: root.showing ? 1.0 : 0.94

        Behavior on opacity {
            NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
        }

        Rectangle {
            id: cardBackground
            anchors.fill: parent
            radius: Theme.cardRadius
            color: Theme.surfaceContainer
            border.width: 1
            border.color: Theme.outlineVariant
            visible: false
        }

        MultiEffect {
            source: cardBackground
            anchors.fill: cardBackground
            shadowEnabled: true
            shadowColor: "#80000000"
            shadowBlur: 0.9
            shadowVerticalOffset: 12
        }

        Rectangle {
            id: card
            anchors.fill: parent
            radius: Theme.cardRadius
            color: Theme.surfaceContainer
            border.width: 1
            border.color: Theme.outlineVariant
            clip: true

            // Swallow clicks inside the card so scrim doesn't close it
            MouseArea {
                anchors.fill: parent
                onClicked: searchInput.forceActiveFocus()
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 16

                // Header row
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14

                    // Title & badge
                    ColumnLayout {
                        spacing: 2
                        RowLayout {
                            spacing: 10
                            Text {
                                text: "Keybinds Cheatsheet"
                                color: Theme.fgSurface
                                font.family: Theme.fontFamily
                                font.pixelSize: 22
                                font.weight: Font.DemiBold
                            }
                            Rectangle {
                                implicitWidth: countText.implicitWidth + 16
                                implicitHeight: 24
                                radius: 12
                                color: Theme.primaryContainer
                                border.width: 1
                                border.color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.35)
                                Text {
                                    id: countText
                                    anchors.centerIn: parent
                                    text: root.filteredItems.length + " binds"
                                    color: Theme.fgPrimaryContainer
                                    font.family: Theme.monoFamily
                                    font.pixelSize: 11
                                    font.weight: Font.Medium
                                }
                            }
                        }
                        Text {
                            text: "Hyprland · vayrex-shell"
                            color: Theme.fgSurfaceVariant
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // Search box
                    Rectangle {
                        Layout.preferredWidth: 300
                        Layout.preferredHeight: 38
                        radius: 19
                        color: Theme.surfaceContainerLow
                        border.width: 1
                        border.color: searchInput.activeFocus ? Theme.primary : Theme.outlineVariant

                        Behavior on border.color {
                            ColorAnimation { duration: 150 }
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 10
                            spacing: 8

                            Text {
                                text: "⌕"
                                color: searchInput.activeFocus ? Theme.primary : Theme.fgSurfaceVariant
                                font.pixelSize: 16
                            }

                            TextInput {
                                id: searchInput
                                Layout.fillWidth: true
                                color: Theme.fgSurface
                                selectionColor: Theme.primaryContainer
                                selectedTextColor: Theme.fgPrimaryContainer
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                clip: true
                                verticalAlignment: TextInput.AlignVCenter

                                onTextChanged: root.searchText = text

                                Keys.onEscapePressed: {
                                    if (text.length > 0) {
                                        text = ""
                                    } else {
                                        root.closeRequested()
                                    }
                                }
                                Keys.onTabPressed: event => {
                                    root.cycleCategory(1)
                                    event.accepted = true
                                }
                                Keys.onBacktabPressed: event => {
                                    root.cycleCategory(-1)
                                    event.accepted = true
                                }

                                Text {
                                    anchors.fill: parent
                                    verticalAlignment: Text.AlignVCenter
                                    text: "Filter keybinds or keys..."
                                    color: Theme.outline
                                    font: searchInput.font
                                    visible: !searchInput.text && !searchInput.inputMethodComposing
                                }
                            }

                            Rectangle {
                                visible: searchInput.text.length > 0
                                implicitWidth: 20
                                implicitHeight: 20
                                radius: 10
                                color: clearMouse.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh
                                Text {
                                    anchors.centerIn: parent
                                    text: "✕"
                                    color: Theme.fgSurfaceVariant
                                    font.pixelSize: 10
                                }
                                MouseArea {
                                    id: clearMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: searchInput.text = ""
                                }
                            }
                        }
                    }

                    // Close button
                    Rectangle {
                        implicitWidth: 38
                        implicitHeight: 38
                        radius: 19
                        color: closeMouse.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh
                        border.width: 1
                        border.color: Theme.outlineVariant

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: Theme.fgSurface
                            font.pixelSize: 13
                        }

                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.closeRequested()
                        }
                    }
                }

                // Category filter pills
                Flickable {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    contentWidth: catRow.implicitWidth
                    clip: true
                    interactive: contentWidth > width

                    Row {
                        id: catRow
                        spacing: 8
                        Repeater {
                            model: KeybindsData.categories
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool active: root.selectedCategory === modelData.id
                                implicitWidth: pillLabel.implicitWidth + 24
                                height: 32
                                radius: 16
                                color: active ? Theme.primary
                                    : pillMouse.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh
                                border.width: 1
                                border.color: active ? Theme.primary : Theme.outlineVariant

                                Behavior on color { ColorAnimation { duration: 140 } }

                                Text {
                                    id: pillLabel
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: active ? Theme.fgPrimary : Theme.fgSurfaceVariant
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.weight: active ? Font.DemiBold : Font.Medium
                                }

                                MouseArea {
                                    id: pillMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.selectedCategory = modelData.id
                                        scrollArea.contentY = 0
                                    }
                                }
                            }
                        }
                    }
                }

                // Divider
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Theme.outlineVariant
                    opacity: 0.6
                }

                // Scrollable keybinds content
                Flickable {
                    id: scrollArea
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentWidth: width
                    contentHeight: contentColumn.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                        width: 6
                    }

                    ColumnLayout {
                        id: contentColumn
                        width: scrollArea.width - 10
                        spacing: 16

                        // Grouped view when "All" is selected and search is empty
                        GridLayout {
                            visible: root.selectedCategory === "all" && root.searchText.trim().length === 0
                            Layout.fillWidth: true
                            columns: scrollArea.width >= 760 ? 2 : 1
                            columnSpacing: 14
                            rowSpacing: 14

                            Repeater {
                                model: KeybindsData.categories.filter(c => c.id !== "all")
                                delegate: Rectangle {
                                    id: sectionCard
                                    required property var modelData
                                    readonly property var sectionItems: KeybindsData.items.filter(i => i.category === modelData.id)

                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignTop
                                    implicitHeight: sectionLayout.implicitHeight + 24
                                    radius: Theme.sectionRadius
                                    color: Theme.surfaceContainerLow
                                    border.width: 1
                                    border.color: Theme.outlineVariant

                                    ColumnLayout {
                                        id: sectionLayout
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: 14
                                        spacing: 8

                                        RowLayout {
                                            Layout.fillWidth: true
                                            Text {
                                                text: sectionCard.modelData.label
                                                color: Theme.primary
                                                font.family: Theme.fontFamily
                                                font.pixelSize: 13
                                                font.weight: Font.DemiBold
                                            }
                                            Item { Layout.fillWidth: true }
                                            Text {
                                                text: sectionCard.sectionItems.length
                                                color: Theme.outline
                                                font.family: Theme.monoFamily
                                                font.pixelSize: 11
                                            }
                                        }

                                        Rectangle {
                                            Layout.fillWidth: true
                                            height: 1
                                            color: Theme.outlineVariant
                                            opacity: 0.45
                                        }

                                        Repeater {
                                            model: sectionCard.sectionItems
                                            delegate: BindRow {
                                                required property var modelData
                                                itemData: modelData
                                                Layout.fillWidth: true
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Flat filtered grid when searching or viewing a single category
                        GridLayout {
                            visible: !(root.selectedCategory === "all" && root.searchText.trim().length === 0) && root.filteredItems.length > 0
                            Layout.fillWidth: true
                            columns: scrollArea.width >= 760 ? 2 : 1
                            columnSpacing: 12
                            rowSpacing: 8

                            Repeater {
                                model: root.filteredItems
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: flatBindRow.implicitHeight + 14
                                    radius: 12
                                    color: Theme.surfaceContainerLow
                                    border.width: 1
                                    border.color: Theme.outlineVariant

                                    BindRow {
                                        id: flatBindRow
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.margins: 12
                                        itemData: modelData
                                    }
                                }
                            }
                        }

                        // Empty state
                        Item {
                            visible: root.filteredItems.length === 0
                            Layout.fillWidth: true
                            Layout.preferredHeight: 220

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 6
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "No matching keybinds"
                                    color: Theme.fgSurface
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 15
                                    font.weight: Font.Medium
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "Try a different keyword or press Esc to clear"
                                    color: Theme.fgSurfaceVariant
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                }
                            }
                        }
                    }
                }

                // Footer hint bar
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 16

                    Text {
                        text: "Esc  Close / Clear"
                        color: Theme.fgSurfaceVariant
                        font.family: Theme.monoFamily
                        font.pixelSize: 11
                    }
                    Text {
                        text: "Tab  Next category"
                        color: Theme.fgSurfaceVariant
                        font.family: Theme.monoFamily
                        font.pixelSize: 11
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "Super + /  Toggle cheatsheet"
                        color: Theme.primary
                        font.family: Theme.monoFamily
                        font.pixelSize: 11
                    }
                }
            }
        }
    }

    component BindRow: RowLayout {
        property var itemData
        spacing: 10

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Text {
                Layout.fillWidth: true
                text: itemData ? itemData.label : ""
                color: Theme.fgSurface
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                visible: text.length > 0
                text: itemData && itemData.desc ? itemData.desc : ""
                color: Theme.fgSurfaceVariant
                font.family: Theme.fontFamily
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }

        Row {
            spacing: 4
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            Repeater {
                model: itemData ? itemData.keys : []
                delegate: Rectangle {
                    required property string modelData
                    readonly property bool isSuper: modelData === "Super"
                    implicitWidth: Math.max(26, keyText.implicitWidth + 14)
                    height: 24
                    radius: Theme.keyRadius
                    color: isSuper ? Theme.primaryContainer : Theme.surfaceContainerHighest
                    border.width: 1
                    border.color: isSuper ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.45) : Theme.outlineVariant

                    Text {
                        id: keyText
                        anchors.centerIn: parent
                        text: modelData
                        color: isSuper ? Theme.fgPrimaryContainer : Theme.fgSurface
                        font.family: Theme.monoFamily
                        font.pixelSize: 11
                        font.weight: Font.Medium
                    }
                }
            }
        }
    }
}
