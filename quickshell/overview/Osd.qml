import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

// On-screen pill for volume / mic / brightness changes, bottom-center of the
// focused monitor. Volume and mute come straight from PipeWire (keys, waybar
// scroll, pavucontrol…); brightness is announced by the Hyprland binds with
//   qs -p <this dir> ipc call osd brightness
Scope {
    id: osd

    property string kind: "volume"     // volume | mic | brightness
    property real value: 0             // 0..1 (volume may go a bit above 1)
    property bool muted: false
    property bool shown: false
    property bool armed: false         // ignore the burst of values PipeWire sends at startup

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    function show(k, v, m) {
        if (!armed)
            return;
        kind = k;
        value = v;
        muted = m;
        shown = true;
        hideTimer.restart();
    }

    PwObjectTracker {
        objects: [osd.sink, osd.source]
    }

    Timer {
        running: true
        interval: 2500
        onTriggered: osd.armed = true
    }
    Timer {
        id: hideTimer
        interval: 1400
        onTriggered: osd.shown = false
    }

    Connections {
        target: osd.sink ? osd.sink.audio : null
        function onVolumeChanged() { osd.show("volume", osd.sink.audio.volume, osd.sink.audio.muted); }
        function onMutedChanged() { osd.show("volume", osd.sink.audio.volume, osd.sink.audio.muted); }
    }
    Connections {
        target: osd.source ? osd.source.audio : null
        function onMutedChanged() { osd.show("mic", osd.source.audio.volume, osd.source.audio.muted); }
    }

    // brightness: ask brightnessctl for the current percent (machine-readable output:
    // device,class,current,percent%,max)
    Process {
        id: brightnessProc
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const pct = parseInt((text.split(",")[3] || "0").replace("%", ""));
                osd.show("brightness", pct / 100, false);
            }
        }
    }

    IpcHandler {
        target: "osd"
        function brightness(): void { brightnessProc.running = true; }
    }

    PanelWindow {
        id: win
        visible: osd.shown || card.opacity > 0
        screen: {
            const mon = Hyprland.focusedMonitor;
            return Quickshell.screens.find(s => mon && s.name === mon.name) ?? Quickshell.screens[0];
        }
        anchors.bottom: true
        margins.bottom: 90
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 340
        implicitHeight: 64
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "nightshift-osd"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}

        Rectangle {
            id: card
            readonly property bool off: osd.muted || osd.value <= 0.001
            readonly property color accent: off ? Theme.muted : osd.value > 1.0 ? Theme.error : Theme.cyan

            width: parent.width
            height: 56
            y: osd.shown ? 4 : 18
            opacity: osd.shown ? 1 : 0
            radius: height / 2
            color: Qt.rgba(0.063, 0.082, 0.133, 0.96)       // Theme.bg2
            border.width: 1
            border.color: Qt.rgba(0.427, 0.157, 0.851, 0.8) // Theme.border
            Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 160 } }

            Text {
                id: icon
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                width: 26
                horizontalAlignment: Text.AlignHCenter
                color: card.accent
                font.family: Theme.font
                font.pixelSize: 22
                text: {
                    if (osd.kind === "mic")
                        return osd.muted ? "󰍭" : "󰍬";
                    if (osd.kind === "brightness")
                        return osd.value < 0.34 ? "󰃞" : osd.value < 0.67 ? "󰃟" : "󰃠";
                    if (card.off)
                        return "󰝟";
                    return osd.value < 0.34 ? "󰕿" : osd.value < 0.67 ? "󰖀" : "󰕾";
                }
            }

            // track + gradient fill (same purple → cyan as the focused window border)
            Rectangle {
                id: track
                anchors.left: icon.right
                anchors.leftMargin: 16
                anchors.right: label.left
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                height: 8
                radius: 4
                color: Theme.surface

                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: parent.width * Math.min(1, osd.kind === "mic" ? (osd.muted ? 0 : 1) : osd.muted ? 0 : osd.value)
                    Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Theme.purple }
                        GradientStop { position: 1; color: card.accent === Theme.muted ? Theme.muted : card.accent }
                    }
                }
            }

            Text {
                id: label
                anchors.right: parent.right
                anchors.rightMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                width: 52
                horizontalAlignment: Text.AlignRight
                color: card.off ? Theme.muted : Theme.text
                font.family: Theme.font
                font.pixelSize: 15
                font.bold: true
                text: osd.kind === "mic" ? (osd.muted ? "off" : "on")
                    : osd.muted ? "mute"
                    : Math.round(osd.value * 100) + "%"
            }
        }
    }
}
