import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets

PanelWindow {
    id: win

    required property var shell

    screen: shell.targetScreen
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "nightshift-overview"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    // ── state ────────────────────────────────────────────────────────────
    property string query: ""
    property int selected: 0                 // index into wsIds (keyboard)
    property var dragging: null              // HyprlandToplevel being dragged
    property bool ready: false

    // every normal workspace, plus one empty slot after the last (like GNOME)
    readonly property var wsIds: {
        const ids = Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id);
        const f = Hyprland.focusedWorkspace;
        if (f && f.id > 0 && !ids.includes(f.id))
            ids.push(f.id);
        ids.sort((a, b) => a - b);
        const next = ids.length ? ids[ids.length - 1] + 1 : 1;
        if (next <= 10)
            ids.push(next);
        return ids;
    }
    readonly property int focusedWs: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1

    // ── grid geometry: pick the column count that gives the biggest cards ──
    readonly property real aspect: screen ? screen.width / screen.height : 16 / 9
    readonly property int gap: 28
    readonly property int labelH: 30
    readonly property var layout: {
        const n = Math.max(wsIds.length, 1);
        const availW = width - 160;
        const availH = height - 250;
        let best = { cols: 1, w: 0 };
        for (let c = 1; c <= Math.min(n, 5); c++) {
            const r = Math.ceil(n / c);
            const w = Math.min((availW - (c - 1) * gap) / c,
                               ((availH - (r - 1) * gap) / r - labelH) * aspect);
            if (w > best.w + 1)
                best = { cols: c, w: w };
        }
        best.w = Math.floor(Math.min(best.w, width * 0.42));
        return best;
    }
    readonly property int cols: layout.cols
    readonly property int cardW: layout.w
    readonly property int cardH: Math.round(cardW / aspect)

    // ── helpers ──────────────────────────────────────────────────────────
    function addr(t) {
        const a = (t.lastIpcObject && t.lastIpcObject.address) || t.address || "";
        return a.startsWith("0x") ? a : "0x" + a;
    }
    function classOf(t) {
        return (t.lastIpcObject && t.lastIpcObject.class) || "";
    }
    function matches(t) {
        if (query === "")
            return true;
        const q = query.toLowerCase();
        return classOf(t).toLowerCase().includes(q) || (t.title || "").toLowerCase().includes(q);
    }
    function windowsOn(wsId) {
        return Hyprland.toplevels.values
            .filter(t => t.workspace && t.workspace.id === wsId)
            .sort((a, b) => {
                const ia = a.lastIpcObject || {}, ib = b.lastIpcObject || {};
                // tiled below floating, older below newer
                if (!!ia.floating !== !!ib.floating)
                    return ia.floating ? 1 : -1;
                return (ib.focusHistoryID ?? 0) - (ia.focusHistoryID ?? 0);
            });
    }
    function firstMatch() {
        for (const id of wsIds) {
            const m = windowsOn(id).filter(matches);
            if (m.length)
                return m[m.length - 1];
        }
        return null;
    }
    function iconFor(t) {
        const cls = classOf(t);
        const entry = cls ? DesktopEntries.heuristicLookup(cls) : null;
        return Quickshell.iconPath(entry && entry.icon ? entry.icon : cls.toLowerCase(),
                                   "application-x-executable");
    }

    // ── actions (each one closes the overview first) ─────────────────────
    function goWorkspace(id) {
        shell.hide();
        if (id !== focusedWs)
            shell.dispatch(`hl.dsp.focus({ workspace = ${id} })`);
    }
    function focusWindow(t) {
        shell.hide();
        shell.dispatch(`hl.dsp.focus({ window = "address:${addr(t)}" })`);
    }
    function closeWindow(t) {
        shell.dispatch(`hl.dsp.window.close({ window = "address:${addr(t)}" })`);
    }
    function moveWindow(t, id) {
        if (t.workspace && t.workspace.id === id)
            return;
        shell.dispatch(`hl.dsp.window.move({ workspace = ${id}, window = "address:${addr(t)}", follow = false })`);
    }

    // drag & drop: a floating icon follows the pointer; cards are DropAreas
    function startDrag(t, x, y) {
        dragging = t;
        dragProxy.icon = iconFor(t);
        moveDrag(x, y);
        dragProxy.Drag.active = true;
    }
    function moveDrag(x, y) {
        dragProxy.x = x - dragProxy.width / 2;
        dragProxy.y = y - dragProxy.height / 2;
    }
    function endDrag() {
        dragProxy.Drag.drop();
        dragProxy.Drag.active = false;
        dragging = null;
    }

    Component.onCompleted: {
        selected = Math.max(0, wsIds.indexOf(focusedWs));
        ready = true;
        search.forceActiveFocus();
    }

    // ── look ─────────────────────────────────────────────────────────────
    Item {
        id: content
        anchors.fill: parent
        opacity: win.shell.shown && win.ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.animMs; easing.type: Easing.OutCubic } }

        // wallpaper, darkened
        Image {
            anchors.fill: parent
            source: {
                const st = Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state";
                return "file://" + st + "/nightshift/wallpaper.png";
            }
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(win.width, win.height)
            asynchronous: true
            cache: true
        }
        Rectangle {
            anchors.fill: parent
            color: Theme.bg
            opacity: 0.84
        }

        // click on empty space closes
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: win.shell.hide()
        }

        Column {
            id: main
            anchors.centerIn: parent
            spacing: 26
            scale: win.shell.shown && win.ready ? 1 : 0.97
            Behavior on scale { NumberAnimation { duration: Theme.animMs; easing.type: Easing.OutCubic } }

            // header: title + search
            Item {
                width: grid.width
                height: 44

                // clicks on the header must not reach the close-on-background area
                MouseArea {
                    anchors.fill: parent
                    onClicked: search.forceActiveFocus()
                }

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    Text {
                        text: "󰕰"
                        color: Theme.purple
                        font.family: Theme.font
                        font.pixelSize: 22
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: "WORKSPACES"
                        color: Theme.cyan
                        font.family: Theme.font
                        font.pixelSize: 15
                        font.bold: true
                        font.letterSpacing: 4
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(440, grid.width * 0.5)
                    height: 42
                    radius: 8
                    color: Theme.bg2
                    border.width: 1
                    border.color: win.query ? Theme.purple : Theme.surface

                    Text {
                        id: searchIcon
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: ""
                        color: win.query ? Theme.purple : Theme.muted
                        font.family: Theme.font
                        font.pixelSize: 15
                    }
                    TextInput {
                        id: search
                        anchors.left: searchIcon.right
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.text
                        selectionColor: Theme.border
                        font.family: Theme.font
                        font.pixelSize: 14
                        clip: true
                        focus: true
                        onTextChanged: win.query = text

                        Text {
                            visible: !search.text
                            text: "type to find a window…"
                            color: Theme.muted
                            font: search.font
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Keys.onPressed: event => {
                            const n = win.wsIds.length;
                            switch (event.key) {
                            case Qt.Key_Escape:
                                if (text) text = ""; else win.shell.hide();
                                break;
                            case Qt.Key_Return:
                            case Qt.Key_Enter: {
                                const m = text ? win.firstMatch() : null;
                                if (m) win.focusWindow(m);
                                else win.goWorkspace(win.wsIds[win.selected]);
                                break;
                            }
                            case Qt.Key_Tab:
                                win.selected = (win.selected + 1) % n; break;
                            case Qt.Key_Backtab:
                                win.selected = (win.selected + n - 1) % n; break;
                            case Qt.Key_Left:
                                if (text) return;
                                win.selected = Math.max(0, win.selected - 1); break;
                            case Qt.Key_Right:
                                if (text) return;
                                win.selected = Math.min(n - 1, win.selected + 1); break;
                            case Qt.Key_Up:
                                win.selected = Math.max(0, win.selected - win.cols); break;
                            case Qt.Key_Down:
                                win.selected = Math.min(n - 1, win.selected + win.cols); break;
                            default:
                                return;
                            }
                            event.accepted = true;
                        }
                    }
                }
            }

            // the grid: rows of workspace cards, each row centered
            Column {
                id: grid
                spacing: win.gap
                width: win.cols * win.cardW + (win.cols - 1) * win.gap

                Repeater {
                    model: Math.ceil(win.wsIds.length / win.cols)
                    Row {
                        required property int index
                        readonly property int rowIndex: index
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: win.gap

                        Repeater {
                            model: win.wsIds.slice(rowIndex * win.cols, (rowIndex + 1) * win.cols)
                            WorkspaceCard {
                                required property var modelData
                                required property int index
                                overview: win
                                wsId: modelData
                                selected: win.wsIds.indexOf(modelData) === win.selected
                                order: win.wsIds.indexOf(modelData)
                            }
                        }
                    }
                }
            }

            // footer hints
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "click: focus  ·  drag: move to workspace  ·  middle-click: close  ·  ←↑↓→ / Tab + Enter  ·  Esc"
                color: Theme.muted
                font.family: Theme.font
                font.pixelSize: 12
            }
        }

        // floating icon shown while dragging a window
        Rectangle {
            id: dragProxy
            property string icon: ""
            visible: win.dragging !== null
            width: 64
            height: 64
            radius: 14
            color: Theme.bg2
            border.width: 2
            border.color: Theme.cyan
            z: 100
            Drag.hotSpot.x: width / 2
            Drag.hotSpot.y: height / 2
            Drag.keys: ["nightshift-window"]

            IconImage {
                anchors.centerIn: parent
                implicitSize: 44
                source: dragProxy.icon
            }
        }
    }
}
