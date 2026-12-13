import QtQuick

// Round media button for the now-playing card (DesktopClock.qml).
Rectangle {
    id: btn
    property string glyph
    property bool primary: false
    signal activated

    width: primary ? 40 : 32
    height: width
    radius: width / 2
    color: primary ? (hov.hovered ? Theme.cyan : Theme.purple)
                   : hov.hovered ? Theme.surface : "transparent"
    Behavior on color { ColorAnimation { duration: 120 } }

    Text {
        anchors.centerIn: parent
        text: btn.glyph
        color: btn.primary ? Theme.bg : hov.hovered ? Theme.cyan : Theme.text
        font.family: Theme.font
        font.pixelSize: btn.primary ? 18 : 16
    }
    HoverHandler { id: hov; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: btn.activated() }
}
