import QtQuick
import Quickshell
import Quickshell.Widgets

// One workspace: a label, then a scaled-down copy of the screen with its windows.
Item {
    id: card

    required property var overview
    required property int wsId
    property bool selected: false
    property int order: 0                    // position in the grid, for the staggered entrance

    // entrance: cards fade and grow in one after another
    property real enter: 0
    SequentialAnimation on enter {
        PauseAnimation { duration: card.order * 28 }
        NumberAnimation { from: 0; to: 1; duration: 240; easing.type: Easing.OutCubic }
    }
    transform: Scale {
        origin.x: card.width / 2
        origin.y: card.height / 2
        xScale: 0.94 + 0.06 * card.enter
        yScale: 0.94 + 0.06 * card.enter
    }

    readonly property var windows: overview.windowsOn(wsId)
    readonly property bool current: wsId === overview.focusedWs
    readonly property bool hasMatch: overview.query === "" || windows.some(t => overview.matches(t))
    readonly property bool dropTarget: drop.containsDrag

    width: overview.cardW
    height: overview.cardH + overview.labelH
    // dimmed when the search matches nothing here (animated), times the entrance
    property real matchOpacity: hasMatch ? 1 : 0.35
    Behavior on matchOpacity { NumberAnimation { duration: Theme.animMs } }
    opacity: matchOpacity * enter

    // label: number · window count
    Row {
        height: overview.labelH
        spacing: 8
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: card.wsId
            color: card.current ? Theme.purple : Theme.text
            font.family: Theme.font
            font.pixelSize: 15
            font.bold: true
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: card.windows.length === 0 ? "empty"
                : card.windows.length === 1 ? "1 window" : card.windows.length + " windows"
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 12
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: card.current
            text: "● current"
            color: Theme.green
            font.family: Theme.font
            font.pixelSize: 11
        }
    }

    // the "screen"
    ClippingRectangle {
        id: screenRect
        y: overview.labelH
        width: overview.cardW
        height: overview.cardH
        radius: Theme.radius
        color: Qt.rgba(0.063, 0.082, 0.133, 0.85)   // Theme.bg2 @ 85%

        // HoverHandler still sees the pointer while it is over a window thumbnail
        HoverHandler { id: hover }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onClicked: card.overview.goWorkspace(card.wsId)
        }

        DropArea {
            id: drop
            anchors.fill: parent
            keys: ["nightshift-window"]
            onDropped: {
                if (card.overview.dragging)
                    card.overview.moveWindow(card.overview.dragging, card.wsId);
            }
        }

        // empty workspace
        Column {
            anchors.centerIn: parent
            visible: card.windows.length === 0
            spacing: 4
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "+"
                color: hover.hovered || card.dropTarget ? Theme.cyan : Theme.surface
                font.family: Theme.font
                font.pixelSize: Math.max(28, overview.cardH * 0.22)
            }
        }

        Repeater {
            model: card.windows
            WindowThumb {
                required property var modelData
                overview: card.overview
                toplevel: modelData
                cardW: screenRect.width
                cardH: screenRect.height
            }
        }
    }

    // border on top of the thumbnails
    Rectangle {
        y: overview.labelH
        width: overview.cardW
        height: overview.cardH
        radius: Theme.radius
        color: card.dropTarget ? Qt.rgba(0, 0.9, 1, 0.08) : "transparent"
        border.width: card.current || card.selected || card.dropTarget || hover.hovered ? 2 : 1
        border.color: card.dropTarget ? Theme.cyan
                    : card.selected ? Theme.cyan
                    : card.current ? Theme.purple
                    : hover.hovered ? Theme.border
                    : Theme.surface
        Behavior on border.color { ColorAnimation { duration: Theme.animMs } }
    }
}
