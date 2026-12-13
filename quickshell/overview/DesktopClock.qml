import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Mpris

// Big clock on the wallpaper (same look as the lock screen), on every monitor,
// with a greeting and, while something plays, a now-playing card with controls.
// It sits on the "bottom" layer: above the wallpaper, below every window.
// Only the now-playing card takes clicks; everything else is click-through.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: desk
        required property var modelData
        screen: modelData

        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "nightshift-clock"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        // click-through everywhere except the now-playing card
        property Region noInput: Region {}
        property Region mediaInput: Region { item: media }
        mask: media.visible ? mediaInput : noInput

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        // the player to show: one that is playing, else one that is paused with a track
        readonly property var player: {
            const ps = Mpris.players.values;
            return ps.find(p => p.isPlaying && p.trackTitle)
                ?? ps.find(p => p.playbackState === MprisPlaybackState.Paused && p.trackTitle)
                ?? null;
        }

        readonly property string greeting: {
            const h = clock.date.getHours();
            const part = h < 5 ? "NIGHT" : h < 12 ? "MORNING" : h < 17 ? "AFTERNOON" : h < 22 ? "EVENING" : "NIGHT";
            return "// GOOD " + part + ", " + (Quickshell.env("USER") || "").toUpperCase();
        }

        Column {
            id: face
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -parent.height * 0.12
            spacing: 6

            Text {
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
            Item { width: 1; height: 8 }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: desk.greeting
                color: Theme.purple
                font.family: Theme.font
                font.pixelSize: 13
                font.bold: true
                font.letterSpacing: 2
            }
        }

        // ── now playing ──────────────────────────────────────────────────
        Rectangle {
            id: media
            readonly property var p: desk.player
            visible: p !== null
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: face.bottom
            anchors.topMargin: 34
            width: 420
            height: 76
            radius: 14
            color: Qt.rgba(0.031, 0.043, 0.071, 0.82)       // Theme.bg
            border.width: 1
            border.color: Qt.rgba(0.427, 0.157, 0.851, 0.6) // Theme.border

            ClippingRectangle {
                id: art
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 52
                height: 52
                radius: 8
                color: Theme.surface
                Image {
                    anchors.fill: parent
                    source: media.p ? media.p.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    sourceSize: Qt.size(104, 104)
                    asynchronous: true
                    visible: status === Image.Ready
                }
                Text {
                    anchors.centerIn: parent
                    visible: !media.p || !media.p.trackArtUrl
                    text: "󰎈"
                    color: Theme.purple
                    font.family: Theme.font
                    font.pixelSize: 24
                }
            }

            Column {
                anchors.left: art.right
                anchors.leftMargin: 14
                anchors.right: controls.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Text {
                    width: parent.width
                    text: media.p ? media.p.trackTitle : ""
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 14
                    font.bold: true
                }
                Text {
                    width: parent.width
                    text: media.p ? (media.p.trackArtist || media.p.identity) : ""
                    elide: Text.ElideRight
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 12
                }
            }

            Row {
                id: controls
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                MediaButton {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "󰒮"
                    onActivated: if (media.p) media.p.previous()
                }
                MediaButton {
                    anchors.verticalCenter: parent.verticalCenter
                    primary: true
                    glyph: media.p && media.p.isPlaying ? "󰏤" : "󰐊"
                    onActivated: if (media.p) media.p.togglePlaying()
                }
                MediaButton {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "󰒭"
                    onActivated: if (media.p) media.p.next()
                }
            }
        }
    }
}
