import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

// Big clock on the wallpaper (same look as the lock screen), on every monitor.
// It sits on the "bottom" layer: above the wallpaper, below every window, and
// clicks pass straight through it.
Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData

        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "nightshift-clock"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}                      // empty input region = click-through

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        Column {
            id: face
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -parent.height * 0.12
            spacing: 6

            Text {
                id: time
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, "HH:mm")
                color: Theme.cyan
                font.family: Theme.font
                font.pixelSize: 128
                font.weight: Font.ExtraBold
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Qt.rgba(0, 0.9, 1, 0.45)
                    shadowBlur: 1.0
                    blurMax: 32
                    shadowHorizontalOffset: 0
                    shadowVerticalOffset: 0
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, "dddd · dd MMMM yyyy").toUpperCase()
                color: Theme.text
                opacity: 0.75
                font.family: Theme.font
                font.pixelSize: 18
                font.letterSpacing: 3
            }
        }
    }
}
