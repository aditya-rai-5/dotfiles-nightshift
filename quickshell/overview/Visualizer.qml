import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

// Audio visualizer on the wallpaper's grid "floor" (bottom of the screen).
// cava (cava.conf) does the analysis and prints one line of bar heights per frame;
// it only runs while something is playing, so silence costs nothing.
// Sits on the bottom layer with the clock: above the wallpaper, below windows, click-through.
Scope {
    id: viz

    // how much of the screen height the floor covers (nightcity.png: the grid is the bottom ~20%)
    property real floorFraction: 0.2
    property var bars: []

    // sound is playing: an MPRIS player says so, or PipeWire hears something
    readonly property bool mprisPlaying: Mpris.players.values.some(p => p.isPlaying)
    readonly property bool loud: peaks.peak > 0.004
    property bool active: false
    onMprisPlayingChanged: update()
    onLoudChanged: update()
    function update() {
        if (mprisPlaying || loud) {
            active = true;
            quietTimer.stop();
        } else {
            quietTimer.restart();
        }
    }
    Timer {
        id: quietTimer
        interval: 2500                     // keep going through short pauses between songs
        onTriggered: viz.active = false
    }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    PwNodePeakMonitor {
        id: peaks
        node: Pipewire.defaultAudioSink
        enabled: true
    }

    // start / stop cava with the sound; retry every few seconds if it isn't running
    // (e.g. cava was installed after login, or it crashed)
    function syncCava() {
        if (active && !cava.running)
            cava.running = true;
        else if (!active && cava.running)
            cava.running = false;
    }
    Timer {
        running: viz.active
        interval: 3000
        repeat: true
        triggeredOnStart: true
        onTriggered: viz.syncCava()
    }

    Process {
        id: cava
        command: ["cava", "-p", Quickshell.shellDir + "/cava.conf"]
        stdout: SplitParser {
            onRead: line => {
                const v = line.split(";");
                if (v.length > 1) {
                    v.pop();                // trailing ";"
                    const half = v.map(Number);
                    viz.bars = half.slice().reverse().concat(half);   // mirror: bass in the middle
                }
            }
        }
        onExited: code => { if (!viz.active) viz.bars = []; }
    }
    // cava stopped or not installed: let the bars fall back to zero
    onActiveChanged: {
        syncCava();
        if (!active)
            bars = [];
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors { bottom: true; left: true; right: true }
            implicitHeight: Math.round(modelData.height * viz.floorFraction)
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "nightshift-visualizer"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}
            visible: viz.active || row.opacity > 0

            Row {
                id: row
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                spacing: 4
                opacity: viz.active ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 400 } }

                readonly property int n: Math.max(viz.bars.length, 1)
                readonly property real barW: (width - (n - 1) * spacing) / n

                Repeater {
                    model: viz.bars.length
                    Item {
                        required property int index
                        width: row.barW
                        height: row.height
                        readonly property real level: Math.min(1, (viz.bars[index] ?? 0) / 100)

                        // the bar: rises from the bottom, purple → cyan, see-through
                        Rectangle {
                            id: bar
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: Math.max(2, parent.height * 0.92 * parent.level)
                            radius: Math.min(4, width / 2)
                            opacity: 0.55
                            Behavior on height { NumberAnimation { duration: 60 } }
                            gradient: Gradient {
                                GradientStop { position: 0; color: Theme.cyan }
                                GradientStop { position: 1; color: Theme.purple }
                            }
                        }
                        // bright neon cap on top of each bar
                        Rectangle {
                            anchors.bottom: bar.top
                            anchors.bottomMargin: 2
                            width: parent.width
                            height: 3
                            radius: 1.5
                            color: Theme.cyan
                            opacity: parent.level > 0.02 ? 0.9 : 0
                        }
                    }
                }
            }
        }
    }
}
