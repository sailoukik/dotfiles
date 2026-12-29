// ⚒ Mjölnir power menu
//
//   hold a rune, or choose with arrows or its letter and hold Enter
//   let go early to cancel      Esc or click outside   close

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        id: win

        readonly property string hypr: Quickshell.env("HOME") + "/.config/hypr"
        // hold: milliseconds of charging before it strikes
        readonly property var choices: [
            { key: "L", name: "Lock",      rune: "ᛚ", color: "#00F0FF", hold: 250,  run: [hypr + "/scripts/lock.sh"] },
            { key: "S", name: "Sleep",     rune: "ᛊ", color: "#9B8CFF", hold: 400,  run: ["systemctl", "suspend"] },
            { key: "R", name: "Restart",   rune: "ᚱ", color: "#FFD700", hold: 1000, run: ["systemctl", "reboot"] },
            { key: "P", name: "Shut down", rune: "ᚦ", color: "#FF5555", hold: 1000, run: ["systemctl", "poweroff"] },
            { key: "O", name: "Log out",   rune: "ᛟ", color: "#50FA7B", hold: 1000, run: ["hyprshutdown", "-t", "Leaving Asgard..."] }
        ]
        property int  chosen: 0
        property bool holding: false
        property bool struck: false
        property real charge: 0
        readonly property point middle: Qt.point(width / 2, height / 2)
        readonly property real radius: 230

        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "#B8060A12"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "thor-power"

        function spot(i) {
            const a = (i / choices.length * 2 - 0.5) * Math.PI
            return Qt.point(middle.x + Math.cos(a) * radius, middle.y + Math.sin(a) * radius)
        }
        function press(i) { if (!struck) { chosen = i; holding = true } }
        function release() { holding = false }

        onHoldingChanged: {
            if (struck) return
            fill.stop()
            if (holding) {
                fill.to = 1; fill.duration = choices[chosen].hold * (1 - charge)
            } else {
                fill.to = 0; fill.duration = 200 * charge
            }
            fill.start()
        }
        NumberAnimation {
            id: fill
            target: win; property: "charge"
            onFinished: if (win.holding && win.charge >= 1 && !win.struck) { win.struck = true; strike.start() }
        }
        SequentialAnimation {
            id: strike
            ScriptAction { script: Quickshell.execDetached(["pw-play", win.hypr + "/sounds/thunder_strike.wav"]) }
            NumberAnimation { target: flash; property: "opacity"; to: 0.8; duration: 50 }
            NumberAnimation { target: flash; property: "opacity"; to: 0; duration: 300; easing.type: Easing.OutQuad }
            ScriptAction { script: { Quickshell.execDetached(win.choices[win.chosen].run); Qt.quit() } }
        }

        component Words: Text {
            color: "#E2E8F0"
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
        }

        MouseArea { anchors.fill: parent; onClicked: if (!win.struck) Qt.quit() }

        // ── Lightning from the hammer to the rune, only while charging ────────
        property var bolts: [[], []]
        function crackle() {
            const to = spot(chosen), dx = to.x - middle.x, dy = to.y - middle.y
            bolts = [0, 1].map(() => {
                const pts = [Qt.point(middle.x + dx * 0.25, middle.y + dy * 0.25)]
                for (let i = 1; i < 9; i++) {
                    const t = 0.25 + 0.55 * i / 9, off = (Math.random() - 0.5) * 0.17 * (0.4 + charge)
                    pts.push(Qt.point(middle.x + dx * t - dy * off, middle.y + dy * t + dx * off))
                }
                pts.push(Qt.point(middle.x + dx * 0.8, middle.y + dy * 0.8))
                return pts
            })
        }
        Timer { interval: 60; repeat: true; triggeredOnStart: true; running: win.holding || win.struck; onTriggered: win.crackle() }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            visible: win.charge > 0 && win.bolts[0].length > 0
            opacity: 0.4 + 0.6 * win.charge
            ShapePath { fillColor: "transparent"; strokeColor: "#5000E5FF"; strokeWidth: 10; PathPolyline { path: win.bolts[0] } }
            ShapePath { fillColor: "transparent"; strokeColor: "#FFFFFF"; strokeWidth: 2.5; PathPolyline { path: win.bolts[0] } }
            ShapePath { fillColor: "transparent"; strokeColor: "#9FF6FF"; strokeWidth: 1.5; PathPolyline { path: win.bolts[1] } }
        }

        Rectangle { // glow behind the hammer
            x: win.middle.x - width / 2; y: win.middle.y - height / 2
            width: 250; height: 250; radius: 125
            color: win.choices[win.chosen].color
            opacity: 0.06 + 0.22 * win.charge
        }
        Image {
            x: win.middle.x - width / 2; y: win.middle.y - height / 2
            width: 146; height: 180
            source: "file://" + win.hypr + "/assets/mjolnir.png"
            smooth: true; mipmap: true
            scale: 1 + 0.12 * win.charge
        }

        Repeater {
            model: win.choices
            Item {
                id: stone
                required property var modelData
                required property int index
                readonly property bool lit: win.chosen === index
                x: win.spot(index).x - width / 2; y: win.spot(index).y - height / 2
                width: 104; height: 104

                Rectangle {
                    anchors.fill: parent; radius: width / 2
                    color: stone.lit ? "#F0172233" : "#E60B0E14"
                    border { width: 2; color: Qt.alpha(stone.modelData.color, stone.lit ? 1 : 0.4) }
                }
                Shape { // ring fills while charging
                    anchors.fill: parent
                    visible: stone.lit && win.charge > 0
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: "transparent"; strokeColor: stone.modelData.color; strokeWidth: 7; capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: 52; centerY: 52; radiusX: 48; radiusY: 48; startAngle: -90; sweepAngle: 360 * win.charge }
                    }
                }
                Words { anchors.centerIn: parent; text: stone.modelData.rune; color: stone.modelData.color; font { family: "Noto Sans Runic"; pixelSize: 42 } }
                Words {
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.bottom; topMargin: 8 }
                    text: stone.modelData.name
                    color: stone.lit ? stone.modelData.color : "#A2B2C8"
                    font.bold: stone.lit
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: if (!win.holding && !win.struck) win.chosen = stone.index
                    onPressed: win.press(stone.index)
                    onReleased: win.release()
                    onExited: win.release()
                    onCanceled: win.release()
                }
            }
        }

        Rectangle { anchors.centerIn: hint; width: hint.width + 36; height: hint.height + 16; radius: 12; color: "#E60B0E14" }
        Words {
            id: hint
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 60 }
            text: "Hold to charge the hammer   •   Let go to cancel   •   Esc"
            color: "#A2B2C8"
        }
        Rectangle { id: flash; anchors.fill: parent; color: "#DFFBFF"; opacity: 0 }

        Item {
            focus: true
            onActiveFocusChanged: if (!activeFocus) win.release()
            Keys.onPressed: e => {
                if (e.isAutoRepeat || win.struck) return
                const n = win.choices.length
                const letter = win.choices.findIndex(c => c.key === e.text.toUpperCase())
                if (e.key === Qt.Key_Escape) Qt.quit()
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) win.press(win.chosen)
                else if (win.holding) return
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_Down || e.key === Qt.Key_Tab) win.chosen = (win.chosen + 1) % n
                else if (e.key === Qt.Key_Left || e.key === Qt.Key_Up) win.chosen = (win.chosen + n - 1) % n
                else if (letter >= 0) win.chosen = letter
            }
            Keys.onReleased: e => {
                if (!e.isAutoRepeat && (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space)) win.release()
            }
        }
    }
}
