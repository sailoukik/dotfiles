// ⚡ Lightning screenshot overlay
// Started by scripts/screenshot.sh for each capture and quits afterwards, so it
// uses nothing in between. Works on a frozen frame: what you see is what you get.
//
//   drag          select a region       click   take the window under the pointer
//   Enter         whole screen          Esc or right-click   cancel

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        id: win

        readonly property string frame:  Quickshell.env("STORM_FRAME")
        readonly property string script: Quickshell.env("STORM_SCRIPT")
        readonly property string target: Quickshell.env("STORM_TARGET")
        // Windows on this screen as [x, y, w, h], topmost first
        readonly property var windows: JSON.parse(Quickshell.env("STORM_WINDOWS") || "[]")

        property rect sel: Qt.rect(width / 2, height / 2, 0, 0)
        property point origin
        property bool dragging: false
        property bool done: false
        readonly property bool active: sel.width > 2 && sel.height > 2

        screen: Quickshell.screens.find(s => s.name === Quickshell.env("STORM_SCREEN")) ?? Quickshell.screens[0]
        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "storm-shot"

        function windowAt(x, y) {
            for (const w of windows)
                if (x >= w[0] && x < w[0] + w[2] && y >= w[1] && y < w[1] + w[3]) {
                    const l = Math.max(0, w[0]), t = Math.max(0, w[1])
                    return Qt.rect(l, t, Math.min(width, w[0] + w[2]) - l, Math.min(height, w[1] + w[3]) - t)
                }
            return Qt.rect(x, y, 0, 0)
        }

        function capture() {
            if (done || !active) return
            done = true
            // Logical coordinates to real pixels of the frozen frame
            const k = shot.sourceSize.width / width
            const geometry = `${Math.round(sel.width * k)}x${Math.round(sel.height * k)}+${Math.round(sel.x * k)}+${Math.round(sel.y * k)}`
            Quickshell.execDetached([script, "save", target, geometry, frame])
            strike.start()
        }

        function cancel() {
            if (done) return
            done = true
            Quickshell.execDetached(["rm", "-f", "--", frame])
            Qt.quit()
        }

        // ── Lightning ─────────────────────────────────────────────────────────
        // A jagged line from a to b that is calm at both ends
        function bolt(ax, ay, bx, by, sway) {
            const dx = bx - ax, dy = by - ay, len = Math.hypot(dx, dy)
            const n = Math.max(2, Math.min(26, Math.round(len / 34)))
            const pts = [Qt.point(ax, ay)]
            for (let i = 1; i < n; i++) {
                const t = i / n
                const off = (Math.random() - 0.5) * sway * Math.min(1, 4 * t * (1 - t) + 0.25)
                pts.push(Qt.point(ax + dx * t - dy / len * off, ay + dy * t + dx / len * off))
            }
            pts.push(Qt.point(bx, by))
            return pts
        }

        property var tethers: [[], [], [], []]
        property var edges: []

        function crackle() {
            if (!active) { tethers = [[], [], [], []]; edges = []; return }
            const l = sel.x, t = sel.y, r = sel.x + sel.width, b = sel.y + sel.height
            tethers = [bolt(0, 0, l, t, 70), bolt(width, 0, r, t, 70), bolt(width, height, r, b, 70), bolt(0, height, l, b, 70)]
            edges = [...bolt(l, t, r, t, 9), ...bolt(r, t, r, b, 9), ...bolt(r, b, l, b, 9), ...bolt(l, b, l, t, 9)]
        }

        onSelChanged: if (!flicker.running) crackle()
        Timer {
            id: flicker
            interval: 60 // lightning looks right at about 16 fps, and it stays cheap
            repeat: true
            running: win.active
            triggeredOnStart: true
            onTriggered: win.crackle()
        }

        component Bolt: ShapePath {
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
        }

        // ── Scene ─────────────────────────────────────────────────────────────
        Image {
            id: shot
            anchors.fill: parent
            source: "file://" + win.frame
            cache: false
        }

        // Darken everything outside the selection
        Rectangle { color: "#8C05080F"; x: 0; y: 0; width: win.width; height: win.sel.y }
        Rectangle { color: "#8C05080F"; x: 0; y: win.sel.y + win.sel.height; width: win.width; height: win.height - y }
        Rectangle { color: "#8C05080F"; x: 0; y: win.sel.y; width: win.sel.x; height: win.sel.height }
        Rectangle { color: "#8C05080F"; x: win.sel.x + win.sel.width; y: win.sel.y; width: win.width - x; height: win.sel.height }

        Shape {
            anchors.fill: parent
            visible: win.active
            preferredRendererType: Shape.CurveRenderer

            Bolt { strokeColor: "#4000E5FF"; strokeWidth: 9; PathPolyline { path: win.tethers[0] } }
            Bolt { strokeColor: "#4000E5FF"; strokeWidth: 9; PathPolyline { path: win.tethers[1] } }
            Bolt { strokeColor: "#4000E5FF"; strokeWidth: 9; PathPolyline { path: win.tethers[2] } }
            Bolt { strokeColor: "#4000E5FF"; strokeWidth: 9; PathPolyline { path: win.tethers[3] } }
            Bolt { strokeColor: "#D8FBFF"; strokeWidth: 2; PathPolyline { path: win.tethers[0] } }
            Bolt { strokeColor: "#D8FBFF"; strokeWidth: 2; PathPolyline { path: win.tethers[1] } }
            Bolt { strokeColor: "#D8FBFF"; strokeWidth: 2; PathPolyline { path: win.tethers[2] } }
            Bolt { strokeColor: "#D8FBFF"; strokeWidth: 2; PathPolyline { path: win.tethers[3] } }
            Bolt { strokeColor: "#6000E5FF"; strokeWidth: 8; PathPolyline { path: win.edges } }
            Bolt { strokeColor: "#FFFFFF"; strokeWidth: 2; PathPolyline { path: win.edges } }
        }

        // Rune ties where the bolts grip the selection
        Repeater {
            model: ["ᚦ", "ᛋ", "ᚦ", "ᛗ"]
            Rectangle {
                required property int index
                required property string modelData
                visible: win.active
                width: 24; height: 24; radius: 6
                x: win.sel.x + (index === 1 || index === 2 ? win.sel.width : 0) - 12
                y: win.sel.y + (index > 1 ? win.sel.height : 0) - 12
                color: "#1A2536"
                border { width: 1; color: "#FFD700" }
                Text { anchors.centerIn: parent; text: parent.modelData; color: "#FFD700"; font { family: "Noto Sans Runic"; pixelSize: 15 } }
            }
        }

        Rectangle {
            readonly property real k: shot.sourceSize.width / win.width
            width: label.implicitWidth + 24; height: 30; radius: 10
            x: Math.max(8, Math.min(win.width - width - 8, win.active ? win.sel.x + (win.sel.width - width) / 2 : (win.width - width) / 2))
            y: !win.active ? win.height * 0.12 : win.sel.y + win.sel.height + 52 < win.height ? win.sel.y + win.sel.height + 18 : win.sel.y + win.sel.height - 48
            color: "#E60B0E14"
            border { width: 1; color: "#00F0FF" }
            Text {
                id: label
                anchors.centerIn: parent
                text: win.active ? `${Math.round(win.sel.width * parent.k)} × ${Math.round(win.sel.height * parent.k)}`
                                 : "Drag a region, click a window, or press Enter for the whole screen"
                color: win.active ? "#FFD700" : "#E2E8F0"
                font { family: "JetBrainsMono Nerd Font"; pixelSize: 13; bold: win.active }
            }
        }

        // Flash inside the selection as the bolt lands
        Rectangle {
            id: flash
            x: win.sel.x; y: win.sel.y; width: win.sel.width; height: win.sel.height
            color: "#E8FDFF"
            opacity: 0
            SequentialAnimation {
                id: strike
                NumberAnimation { target: flash; property: "opacity"; to: 0.85; duration: 50 }
                NumberAnimation { target: flash; property: "opacity"; to: 0; duration: 220; easing.type: Easing.OutQuad }
                ScriptAction { script: Qt.quit() }
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.CrossCursor

            onPressed: e => {
                if (e.button === Qt.RightButton) { win.cancel(); return }
                win.origin = Qt.point(e.x, e.y)
            }
            onPositionChanged: e => {
                if (win.done) return
                if (!pressed) { win.sel = win.windowAt(e.x, e.y); return }
                const x = Math.max(0, Math.min(win.width, e.x)), y = Math.max(0, Math.min(win.height, e.y))
                if (!win.dragging && Math.hypot(x - win.origin.x, y - win.origin.y) < 6) return
                win.dragging = true
                win.sel = Qt.rect(Math.min(x, win.origin.x), Math.min(y, win.origin.y),
                                  Math.abs(x - win.origin.x), Math.abs(y - win.origin.y))
            }
            onReleased: e => {
                if (e.button !== Qt.LeftButton) return
                if (win.active) win.capture()
                win.dragging = false
            }
        }

        Item {
            focus: true
            Keys.onEscapePressed: win.cancel()
            Keys.onReturnPressed: { win.sel = Qt.rect(0, 0, win.width, win.height); win.capture() }
        }
    }
}
