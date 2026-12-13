import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

// One window inside a workspace card: live preview + app icon, at its real
// position on the screen, scaled down.
Item {
    id: thumb

    required property var overview
    required property var toplevel
    required property real cardW
    required property real cardH

    readonly property var ipc: toplevel.lastIpcObject || ({})
    readonly property var mon: toplevel.monitor || (toplevel.workspace ? toplevel.workspace.monitor : null)
    readonly property bool known: ipc.at !== undefined && ipc.size !== undefined && mon !== null

    // the monitor in layout (logical) pixels; rotated monitors swap sides
    readonly property bool rotated: mon && mon.lastIpcObject && (mon.lastIpcObject.transform % 2) === 1
    readonly property real monW: mon ? (rotated ? mon.height : mon.width) / (mon.scale || 1) : 1
    readonly property real monH: mon ? (rotated ? mon.width : mon.height) / (mon.scale || 1) : 1
    readonly property real sx: cardW / monW
    readonly property real sy: cardH / monH

    readonly property bool hovered: mouse.containsMouse && overview.dragging === null
    readonly property bool isDragged: overview.dragging === toplevel
    readonly property bool match: overview.matches(toplevel)

    visible: known
    x: known ? Math.round((ipc.at[0] - mon.x) * sx) : 0
    y: known ? Math.round((ipc.at[1] - mon.y) * sy) : 0
    width: known ? Math.max(24, Math.round(ipc.size[0] * sx)) : 0
    height: known ? Math.max(24, Math.round(ipc.size[1] * sy)) : 0
    z: hovered ? 10 : 0
    scale: hovered ? 1.04 : 1
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    opacity: isDragged ? 0.3 : match ? 1 : 0.18
    Behavior on opacity { NumberAnimation { duration: Theme.animMs } }

    ClippingRectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: 6
        color: Theme.surface

        ScreencopyView {
            id: preview
            anchors.fill: parent
            captureSource: thumb.overview.shell.shown ? thumb.toplevel.wayland : null
            live: true
        }

        // no preview yet (or the app refuses capture): big icon instead
        IconImage {
            anchors.centerIn: parent
            visible: !preview.hasContent
            implicitSize: Math.min(parent.width, parent.height) * 0.45
            source: thumb.overview.iconFor(thumb.toplevel)
        }

        // title strip on hover
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 24
            visible: thumb.hovered && thumb.height > 60
            color: Qt.rgba(0.031, 0.043, 0.071, 0.88)   // Theme.bg
            Text {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                verticalAlignment: Text.AlignVCenter
                text: thumb.toplevel.title || thumb.overview.classOf(thumb.toplevel)
                elide: Text.ElideRight
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 11
            }
        }
    }

    // focus / hover outline
    Rectangle {
        anchors.fill: parent
        radius: 7
        color: "transparent"
        border.width: thumb.hovered || thumb.toplevel.activated ? 2 : 1
        border.color: thumb.hovered ? Theme.cyan
                    : thumb.toplevel.activated ? Theme.purple
                    : Qt.rgba(0.427, 0.157, 0.851, 0.45)   // Theme.border, faint
    }

    // app icon badge, sitting on the bottom edge
    Rectangle {
        readonly property int size: Math.round(Math.max(22, Math.min(40, thumb.height * 0.3)))
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: thumb.hovered && thumb.height > 60 ? 30 : 6
        width: size
        height: size
        radius: size / 4
        color: Qt.rgba(0.063, 0.082, 0.133, 0.92)
        visible: preview.hasContent && thumb.height > 50 && thumb.width > 50
        IconImage {
            anchors.centerIn: parent
            implicitSize: parent.size - 8
            source: thumb.overview.iconFor(thumb.toplevel)
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        preventStealing: true
        cursorShape: thumb.overview.dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor

        property point start
        property bool moved: false

        onPressed: m => {
            start = Qt.point(m.x, m.y);
            moved = false;
        }
        onPositionChanged: m => {
            if (!(m.buttons & Qt.LeftButton))
                return;
            const p = mapToItem(null, m.x, m.y);
            if (!moved && Math.hypot(m.x - start.x, m.y - start.y) > 8) {
                moved = true;
                thumb.overview.startDrag(thumb.toplevel, p.x, p.y);
            } else if (moved) {
                thumb.overview.moveDrag(p.x, p.y);
            }
        }
        onReleased: m => {
            if (moved) {
                thumb.overview.endDrag();
                moved = false;
            } else if (m.button === Qt.MiddleButton) {
                thumb.overview.closeWindow(thumb.toplevel);
            } else if (m.button === Qt.LeftButton) {
                thumb.overview.focusWindow(thumb.toplevel);
            }
        }
    }
}
