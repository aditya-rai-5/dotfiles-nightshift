// NIGHTSHIFT Quickshell: workspace overview (SUPER + D), clock on the wallpaper, volume/brightness OSD
// Overview: a full-screen grid of every workspace with live previews of its windows.
// DesktopClock.qml: big lock-screen-style clock + now playing, above the wallpaper, below windows.
// Osd.qml: volume / mic / brightness pill when they change.
// Visualizer.qml: audio bars on the wallpaper's floor while sound plays (needs cava).
// MediaPopup.qml: now-playing panel under the bar (click the waybar visualizer).
// Runs as a small background daemon (started at login) so it opens instantly;
// scripts/overview.sh toggles it with:  qs -p <this dir> ipc call overview toggle
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

ShellRoot {
    id: root

    property bool shown: false        // what the user asked for
    property bool loaded: false       // window exists (stays true while it fades out)
    property var targetScreen: null

    function show() {
        Hyprland.refreshMonitors();
        Hyprland.refreshWorkspaces();
        Hyprland.refreshToplevels();
        const mon = Hyprland.focusedMonitor;
        const screens = Quickshell.screens;
        targetScreen = screens.find(s => mon && s.name === mon.name) ?? screens[0];
        loaded = true;
        shown = true;
    }
    function hide() {
        shown = false;
        unloadTimer.restart();
    }
    function toggle() {
        shown ? hide() : show();
    }

    // Hyprland 0.56+ takes Lua dispatchers: hl.dsp.focus({ workspace = 2 })
    function dispatch(lua) {
        Hyprland.dispatch(lua);
    }

    Timer {
        id: unloadTimer
        interval: Theme.animMs + 40
        onTriggered: if (!root.shown) root.loaded = false
    }

    // keep window positions fresh while the overview is open
    Timer {
        id: refreshTimer
        interval: 60
        onTriggered: {
            Hyprland.refreshWorkspaces();
            Hyprland.refreshToplevels();
        }
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (root.shown && /window|workspace|monitor/.test(event.name))
                refreshTimer.restart();
        }
    }

    IpcHandler {
        target: "overview"
        function toggle(): void { root.toggle(); }
        function open(): void { root.show(); }
        function close(): void { root.hide(); }
    }

    DesktopClock {}
    Osd {}
    Visualizer {}
    MediaPopup {}

    LazyLoader {
        active: root.loaded
        Overview {
            shell: root
        }
    }
}
