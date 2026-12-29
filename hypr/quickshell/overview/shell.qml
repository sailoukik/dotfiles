// 🌈 Bifrost overview: the realms on the branches of Yggdrasil
//
//   click a realm       travel there          1-0, or arrows and Enter   the same
//   click a window      travel to it          drag a window              throw it to another realm
//   Esc or click outside   close
//
// Each window is captured once when this opens, so nothing keeps drawing.

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        id: win

        readonly property string hypr: Quickshell.env("HOME") + "/.config/hypr"
        readonly property var runes: ["ᚠ", "ᚢ", "ᚦ", "ᚨ", "ᚱ", "ᚲ", "ᚷ", "ᚹ", "ᚺ", "ᚾ"]
        // Names and colors come from the borders' own list
        readonly property var realms: realmFile.text().split("\n")
            .map(line => line.match(/\{ "(\w{6})",.*-- \d+ (\w+)/)).filter(m => m)
            .map(m => ({ main: "#" + m[1], name: m[2] }))
        readonly property var monitor: Hyprland.monitorFor(screen)
        property int current: Hyprland.focusedWorkspace?.id ?? 1
        property int chosen: current
        property bool settled: false // ignore a pointer that was already resting here
        property int hovered: 0 // realm under a dragged window

        readonly property real cardW: Math.min((width - 200) / 5 - 24, (height - 330) / 2 * width / height)
        readonly property real cardH: cardW * height / width

        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "#B8060A12"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "thor-overview"

        function cardX(i) { return width / 2 + (i % 5 - 2) * (cardW + 24) - cardW / 2 }
        function cardY(i) { return height / 2 + 24 + (i < 5 ? -cardH - 66 : 66) }
        function realmAt(x, y) {
            for (let i = 0; i < 10; i++)
                if (x >= cardX(i) && x < cardX(i) + cardW && y >= cardY(i) && y < cardY(i) + cardH) return i + 1
            return 0
        }
        function travel(id) { Hyprland.dispatch(`hl.dsp.focus({ workspace = ${id} })`); Qt.quit() }
        function visit(address) { Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${address}" })`); Qt.quit() }
        function throwTo(address, id) {
            Hyprland.dispatch(`hl.dsp.window.move({ workspace = ${id}, follow = false, window = "address:0x${address}" })`)
            if (mode.text().trim() !== "worthy")
                Quickshell.execDetached(["pw-play", "--volume", "0.6", hypr + "/sounds/hammer_throw.wav"])
            Quickshell.execDetached([hypr + "/scripts/feats.py", "note", "throw"])
            settle.restart()
        }

        FileView { id: realmFile; path: win.hypr + "/modules/realms.lua"; blockLoading: true }
        FileView { id: mode; path: Quickshell.env("XDG_RUNTIME_DIR") + "/thor_power_mode"; blockLoading: true; printErrors: false }
        Timer { id: settle; interval: 120; onTriggered: Hyprland.refreshToplevels() }
        Timer { interval: 350; running: true; onTriggered: win.settled = true }
        Component.onCompleted: Hyprland.refreshToplevels()

        component Words: Text {
            color: "#E2E8F0"
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 13 }
        }

        MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

        // ── The rainbow bridge and Yggdrasil ──────────────────────────────────
        component Limb: ShapePath { fillColor: "transparent"; capStyle: ShapePath.RoundCap; strokeColor: "#5E4322" }
        component Band: ShapePath {
            property int n: 0
            readonly property real inset: n * 7
            fillColor: "transparent"
            strokeWidth: 7
            startX: win.width * 0.04 + inset; startY: win.cardY(0) - 40
            PathQuad {
                x: win.width * 0.96 - inset; y: win.cardY(0) - 40
                controlX: win.width / 2; controlY: 40 - win.cardY(0) * 0.62 + inset * 2.4
            }
        }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            opacity: 0.75
            Band { n: 0; strokeColor: "#FF5555" }
            Band { n: 1; strokeColor: "#FFD700" }
            Band { n: 2; strokeColor: "#50FA7B" }
            Band { n: 3; strokeColor: "#00F0FF" }
            Band { n: 4; strokeColor: "#3D7BFF" }
            Band { n: 5; strokeColor: "#9B51E0" }
        }
        Shape {
            id: tree
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            readonly property real c: win.width / 2
            readonly property real m: win.height / 2 + 24

            readonly property string branches: {
                let d = ""
                for (let i = 0; i < 10; i++) {
                    if (i % 5 === 2) continue
                    const up = i < 5, x = win.cardX(i) + win.cardW / 2, side = Math.sign(x - c)
                    const y = up ? win.cardY(i) + win.cardH : win.cardY(i)
                    d += `M ${c} ${m + (up ? 34 : 58)} Q ${c + (x - c) * 0.42} ${m + (up ? -2 : 6)} ${x - side * 60} ${m + (up ? -6 : 8)} Q ${x} ${m + (up ? -10 : 10)} ${x} ${y} `
                }
                return d
            }
            Limb { strokeWidth: 8; PathSvg { path: tree.branches } }
            Limb {
                strokeWidth: 9 // roots
                PathSvg {
                    path: [-1, 1].map(s => `M ${tree.c + s * 20} ${win.height - 70} Q ${tree.c + s * 90} ${win.height - 48} ${tree.c + s * 330} ${win.height + 6} M ${tree.c + s * 20} ${win.height - 90} Q ${tree.c + s * 200} ${win.height - 62} ${tree.c + s * 620} ${win.height + 6}`).join(" ")
                }
            }
            ShapePath {
                strokeColor: "transparent"
                fillGradient: LinearGradient {
                    x1: tree.c - 40; y1: 0; x2: tree.c + 40; y2: 0
                    GradientStop { position: 0; color: "#3A2814" }
                    GradientStop { position: 0.4; color: "#83602F" }
                    GradientStop { position: 1; color: "#3A2814" }
                }
                PathSvg {
                    path: `M ${tree.c - 110} ${win.height} Q ${tree.c - 34} ${win.height - 60} ${tree.c - 26} ${tree.m + 60} L ${tree.c - 18} ${win.cardY(2) + win.cardH} L ${tree.c + 18} ${win.cardY(2) + win.cardH} L ${tree.c + 26} ${tree.m + 60} Q ${tree.c + 34} ${win.height - 60} ${tree.c + 110} ${win.height} Z`
                }
            }
        }

        // ── Realms ────────────────────────────────────────────────────────────
        Repeater {
            model: 10
            Rectangle {
                id: card
                required property int index
                readonly property int realm: index + 1
                readonly property var look: win.realms[index] ?? { main: "#FFD700", name: "" }
                readonly property bool lit: win.hovered ? win.hovered === realm : win.chosen === realm

                x: win.cardX(index); y: win.cardY(index)
                width: win.cardW; height: win.cardH
                radius: 12
                color: lit ? "#F0172233" : "#E60B0E14"
                border { width: lit ? 3 : 1; color: lit ? look.main : Qt.alpha(look.main, 0.45) }

                Words {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: card.index < 5 ? parent.top : undefined; top: card.index < 5 ? undefined : parent.bottom; margins: 9 }
                    text: `<span style="font-family:'Noto Sans Runic'">${win.runes[card.index]}</span>  ${card.look.name}`
                    textFormat: Text.RichText
                    color: card.look.main
                    font { pixelSize: 15; bold: win.current === card.realm }
                }
                Words {
                    anchors.centerIn: parent
                    text: win.runes[card.index]
                    color: Qt.alpha(card.look.main, 0.16)
                    font { family: "Noto Sans Runic"; pixelSize: card.height * 0.5 }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: if (win.settled) win.chosen = card.realm
                    onClicked: win.travel(card.realm)
                }
            }
        }

        // ── Windows ───────────────────────────────────────────────────────────
        Repeater {
            model: Hyprland.toplevels
            Item {
                id: tile
                required property var modelData
                readonly property var info: modelData.lastIpcObject
                readonly property int realm: modelData.workspace?.id ?? 0
                readonly property real k: (win.cardW - 12) / win.width
                readonly property real homeX: win.cardX(realm - 1) + 6 + ((info.at?.[0] ?? 0) - (win.monitor?.x ?? 0)) * k
                readonly property real homeY: win.cardY(realm - 1) + 6 + ((info.at?.[1] ?? 0) - (win.monitor?.y ?? 0)) * k

                visible: realm >= 1 && realm <= 10 && !!info.size && !info.hidden
                width: (info.size?.[0] ?? 0) * k
                height: (info.size?.[1] ?? 0) * k
                x: homeX; y: homeY
                z: drag.active ? 100 : info.fullscreen ? 3 : info.floating ? 2 : 1
                scale: drag.active ? 1.06 : 1
                opacity: drag.active ? 0.85 : 1

                Rectangle { anchors.fill: parent; color: "#141C2B"; radius: 4 }
                ScreencopyView {
                    id: preview
                    anchors.fill: parent
                    captureSource: tile.visible ? tile.modelData.wayland : null
                    live: false
                }
                Words {
                    anchors.centerIn: parent
                    visible: !preview.hasContent
                    width: parent.width - 8; elide: Text.ElideRight; horizontalAlignment: Text.AlignHCenter
                    text: tile.info.class ?? ""
                    font.pixelSize: 11
                }
                Rectangle {
                    anchors.fill: parent; radius: 4; color: "transparent"
                    border { width: over.hovered || drag.active ? 2 : 1; color: over.hovered || drag.active ? "#FFD700" : "#3D5573" }
                }
                Rectangle {
                    visible: over.hovered && !drag.active
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 2 }
                    height: 20; color: "#E60B0E14"
                    Words { anchors { fill: parent; leftMargin: 6; rightMargin: 6 } verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; text: tile.modelData.title; font.pixelSize: 11 }
                }

                HoverHandler { id: over; cursorShape: Qt.PointingHandCursor; onHoveredChanged: if (hovered && win.settled) win.chosen = tile.realm }
                TapHandler { onTapped: win.visit(tile.modelData.address) }
                DragHandler {
                    id: drag
                    cursorShape: Qt.ClosedHandCursor
                    readonly property point at: centroid.scenePosition
                    onAtChanged: if (active) win.hovered = win.realmAt(at.x, at.y)
                    onActiveChanged: {
                        if (active) return
                        const to = win.hovered
                        win.hovered = 0
                        if (to && to !== tile.realm) win.throwTo(tile.modelData.address, to)
                        // Dragging replaced these, so put them back
                        tile.x = Qt.binding(() => tile.homeX)
                        tile.y = Qt.binding(() => tile.homeY)
                    }
                }
            }
        }

        Rectangle { anchors.centerIn: hint; width: hint.width + 36; height: hint.height + 16; radius: 12; color: "#E60B0E14" }
        Words {
            id: hint
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 26 }
            text: "Click to travel   •   Drag a window to throw it   •   1 – 0, or arrows and Enter   •   Esc"
            color: "#A2B2C8"
        }

        Item {
            focus: true
            Keys.onPressed: e => {
                const i = win.chosen - 1
                if (e.key === Qt.Key_Escape) Qt.quit()
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.travel(win.chosen)
                else if (e.key === Qt.Key_Left) win.chosen = (i + 9) % 10 + 1
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) win.chosen = (i + 1) % 10 + 1
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_Down) win.chosen = (i + 5) % 10 + 1
                else if (e.key >= Qt.Key_0 && e.key <= Qt.Key_9) win.travel(e.key === Qt.Key_0 ? 10 : e.key - Qt.Key_0)
            }
        }
    }
}
