pragma Singleton
import QtQuick
import Quickshell

// NIGHTSHIFT palette (same as themes/colors.md)
Singleton {
    readonly property color bg:      "#080b12"
    readonly property color bg2:     "#101522"
    readonly property color surface: "#151b29"
    readonly property color purple:  "#a855f7"
    readonly property color green:   "#39ff14"
    readonly property color cyan:    "#00e5ff"
    readonly property color text:    "#d8dee9"
    readonly property color muted:   "#8491a5"
    readonly property color border:  "#6d28d9"
    readonly property color error:   "#ff4d6d"

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int radius: 10
    readonly property int animMs: 140
}
