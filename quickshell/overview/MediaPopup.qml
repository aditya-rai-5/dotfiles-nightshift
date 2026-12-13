import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Services.Mpris

// Now-playing panel under the bar, opened by clicking the waybar visualizer:
//   qs -p <this dir> ipc call media toggle
// Shows every player (the playing one first): art, title, artist, which app,
// a seek bar, controls, and a button that jumps to the app's window.
// Click outside or press Esc to close.
Scope {
    id: media

    property bool shown: false
    property int pick: 0                       // which player when several are open

    // players with something loaded, the playing one first
    readonly property var players: Mpris.players.values
        .filter(p => p.trackTitle || p.isPlaying)
        .sort((a, b) => (b.isPlaying ? 1 : 0) - (a.isPlaying ? 1 : 0))
    readonly property var player: players.length ? players[Math.min(pick, players.length - 1)] : null

    function toggle() {
        if (shown) {
            shown = false;
            return;
        }
        pick = 0;
        Hyprland.refreshToplevels();
        shown = true;
    }

    function fmt(sec) {
        if (!isFinite(sec) || sec < 0)
            return "0:00";
        sec = Math.floor(sec);
        const h = Math.floor(sec / 3600), m = Math.floor(sec % 3600 / 60), s = sec % 60;
        return (h ? h + ":" + String(m).padStart(2, "0") : m) + ":" + String(s).padStart(2, "0");
    }

    // bring the player's window forward: MPRIS raise() if the app supports it,
    // else the window whose title has the track in it (browser tabs do), else by app name
    function openApp(p) {
        shown = false;
        if (p.canRaise) {
            p.raise();
            return;
        }
        const wins = Hyprland.toplevels.values;
        const title = (p.trackTitle || "").slice(0, 24).toLowerCase();
        const words = [p.desktopEntry, p.identity].concat((p.identity || "").split(/\s+/))
            .filter(w => w && w.length > 2).map(w => w.toLowerCase());
        const cls = t => ((t.lastIpcObject && t.lastIpcObject.class) || "").toLowerCase();
        const byTitle = title ? wins.find(t => (t.title || "").toLowerCase().includes(title)) : null;
        const byApp = wins.find(t => words.some(w => cls(t).includes(w)));
        const win = byTitle ?? byApp;
        if (!win)
            return;
        let a = (win.lastIpcObject && win.lastIpcObject.address) || win.address;
        if (!a.startsWith("0x"))
            a = "0x" + a;
        Hyprland.dispatch(`hl.dsp.focus({ window = "address:${a}" })`);
    }

    IpcHandler {
        target: "media"
        function toggle(): void { media.toggle(); }
    }

    // MPRIS doesn't push the position while playing: ask for it every second
    Timer {
        running: media.shown && media.player !== null && media.player.isPlaying
        interval: 1000
        repeat: true
        onTriggered: media.player.positionChanged()
    }

    PanelWindow {
        id: win
        visible: media.shown || card.opacity > 0
        screen: {
            const mon = Hyprland.focusedMonitor;
            return Quickshell.screens.find(s => mon && s.name === mon.name) ?? Quickshell.screens[0];
        }
        anchors.top: true
        margins.top: 6
        exclusionMode: ExclusionMode.Normal      // sits under waybar, reserves no space itself
        exclusiveZone: 0
        implicitWidth: 460
        implicitHeight: card.height + 12
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "nightshift-media"
        WlrLayershell.keyboardFocus: media.shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        HyprlandFocusGrab {
            windows: [win]
            active: media.shown
            onCleared: media.shown = false
        }

        Rectangle {
            id: card
            width: parent.width
            height: content.height + 32
            y: media.shown ? 0 : -10
            opacity: media.shown ? 1 : 0
            radius: 14
            color: Qt.rgba(0.031, 0.043, 0.071, 0.97)        // Theme.bg
            border.width: 1
            border.color: Qt.rgba(0.427, 0.157, 0.851, 0.85) // Theme.border
            Behavior on y { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 150 } }

            focus: media.shown
            Keys.onEscapePressed: media.shown = false

            Column {
                id: content
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 14

                // nothing playing
                Text {
                    visible: media.player === null
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: "󰝛  nothing is playing"
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 13
                }

                // several players: chips to switch between them
                Row {
                    visible: media.players.length > 1
                    spacing: 6
                    Repeater {
                        model: media.players
                        Rectangle {
                            required property var modelData
                            required property int index
                            readonly property bool cur: modelData === media.player
                            height: 24
                            width: chip.implicitWidth + 20
                            radius: 12
                            color: cur ? Qt.rgba(0.659, 0.333, 0.969, 0.2) : Theme.surface
                            border.width: 1
                            border.color: cur ? Theme.purple : "transparent"
                            Text {
                                id: chip
                                anchors.centerIn: parent
                                text: (parent.modelData.isPlaying ? "󰐊 " : "󰏤 ") + parent.modelData.identity
                                color: parent.cur ? Theme.text : Theme.muted
                                font.family: Theme.font
                                font.pixelSize: 11
                            }
                            TapHandler { onTapped: media.pick = parent.index }
                        }
                    }
                }

                // art + text
                Row {
                    visible: media.player !== null
                    width: parent.width
                    spacing: 14

                    ClippingRectangle {
                        id: art
                        width: 88
                        height: 88
                        radius: 10
                        color: Theme.surface
                        Image {
                            anchors.fill: parent
                            source: media.player ? media.player.trackArtUrl : ""
                            fillMode: Image.PreserveAspectCrop
                            sourceSize: Qt.size(176, 176)
                            asynchronous: true
                            visible: status === Image.Ready
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: !media.player || !media.player.trackArtUrl
                            text: "󰎈"
                            color: Theme.purple
                            font.family: Theme.font
                            font.pixelSize: 34
                        }
                    }

                    Column {
                        width: parent.width - art.width - parent.spacing
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4
                        Text {
                            width: parent.width
                            text: media.player ? media.player.trackTitle : ""
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 15
                            font.bold: true
                        }
                        Text {
                            width: parent.width
                            text: media.player ? [media.player.trackArtist, media.player.trackAlbum].filter(s => s).join(" · ") : ""
                            visible: text !== ""
                            elide: Text.ElideRight
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 12
                        }
                        Text {
                            text: media.player ? "󰓃  " + media.player.identity : ""
                            color: Theme.cyan
                            font.family: Theme.font
                            font.pixelSize: 11
                        }
                    }
                }

                // seek bar
                Column {
                    visible: media.player !== null && media.player.lengthSupported && media.player.length > 0
                    width: parent.width
                    spacing: 4

                    Rectangle {
                        id: seek
                        width: parent.width
                        height: 6
                        radius: 3
                        color: Theme.surface
                        readonly property real frac: media.player && media.player.length > 0
                            ? Math.min(1, media.player.position / media.player.length) : 0
                        Rectangle {
                            height: parent.height
                            radius: parent.radius
                            width: parent.width * seek.frac
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: Theme.purple }
                                GradientStop { position: 1; color: Theme.cyan }
                            }
                        }
                        // bigger click target than the 6 px bar
                        MouseArea {
                            anchors.fill: parent
                            anchors.topMargin: -8
                            anchors.bottomMargin: -8
                            enabled: media.player && media.player.canSeek
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: m => media.player.position = media.player.length * Math.max(0, Math.min(1, m.x / width))
                        }
                    }
                    Item {
                        width: parent.width
                        height: pos.height
                        Text {
                            id: pos
                            text: media.player ? media.fmt(media.player.position) : ""
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 11
                        }
                        Text {
                            anchors.right: parent.right
                            text: media.player ? media.fmt(media.player.length) : ""
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 11
                        }
                    }
                }

                // controls + open the app
                Item {
                    visible: media.player !== null
                    width: parent.width
                    height: 44

                    Row {
                        anchors.centerIn: parent
                        spacing: 10
                        MediaButton {
                            anchors.verticalCenter: parent.verticalCenter
                            glyph: "󰒮"
                            opacity: media.player && media.player.canGoPrevious ? 1 : 0.35
                            onActivated: media.player.previous()
                        }
                        MediaButton {
                            anchors.verticalCenter: parent.verticalCenter
                            primary: true
                            glyph: media.player && media.player.isPlaying ? "󰏤" : "󰐊"
                            onActivated: media.player.togglePlaying()
                        }
                        MediaButton {
                            anchors.verticalCenter: parent.verticalCenter
                            glyph: "󰒭"
                            opacity: media.player && media.player.canGoNext ? 1 : 0.35
                            onActivated: media.player.next()
                        }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        height: 30
                        width: openLabel.implicitWidth + 22
                        radius: 15
                        color: openHover.hovered ? Theme.surface : "transparent"
                        border.width: 1
                        border.color: openHover.hovered ? Theme.cyan : Qt.rgba(0.518, 0.569, 0.647, 0.35)
                        Text {
                            id: openLabel
                            anchors.centerIn: parent
                            text: "open 󰁔"
                            color: openHover.hovered ? Theme.cyan : Theme.text
                            font.family: Theme.font
                            font.pixelSize: 12
                        }
                        HoverHandler { id: openHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: media.openApp(media.player) }
                    }
                }
            }
        }
    }
}
