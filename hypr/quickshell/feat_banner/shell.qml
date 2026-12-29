// 🏆 Gold banner for a new feat. Started by scripts/feats.py, gone after a few seconds.

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        id: win
        readonly property var feat: JSON.parse(Quickshell.env("THOR_FEAT") || '{"rune":"ᚦ","title":"","text":""}')
        property var bolts: [[], []]

        anchors { top: true; left: true; right: true }
        implicitHeight: 300
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {} // clicks pass through
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "thor-feat"

        function crackle() {
            const y = card.y + card.height / 2
            bolts = [[0, card.x], [width, card.x + card.width]].map(([from, to]) => {
                const pts = []
                for (let i = 0; i <= 16; i++) pts.push(Qt.point(from + (to - from) * i / 16, y + (i % 16 ? (Math.random() - 0.5) * 56 : 0)))
                return pts
            })
        }

        SequentialAnimation {
            running: true
            NumberAnimation { target: card; property: "y"; from: -140; to: 76; duration: 420; easing.type: Easing.OutBack }
            ScriptAction { script: { storm.start(); Quickshell.execDetached(["pw-play", "--volume", "0.6", Quickshell.env("HOME") + "/.config/hypr/sounds/thunder_strike.wav"]) } }
            NumberAnimation { target: glow; property: "opacity"; to: 0.9; duration: 60 }
            NumberAnimation { target: glow; property: "opacity"; to: 0; duration: 500 }
            PauseAnimation { duration: 4200 }
            NumberAnimation { target: card; property: "y"; to: -150; duration: 350; easing.type: Easing.InBack }
            ScriptAction { script: Qt.quit() }
        }
        Timer { id: storm; property int left: 12; interval: 60; repeat: true; triggeredOnStart: true; onTriggered: { win.crackle(); if (--left <= 0) { stop(); win.bolts = [[], []] } } }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            visible: storm.running
            component Bolt: ShapePath { fillColor: "transparent"; joinStyle: ShapePath.RoundJoin }
            Bolt { strokeColor: "#5000E5FF"; strokeWidth: 9; PathPolyline { path: win.bolts[0] } }
            Bolt { strokeColor: "#5000E5FF"; strokeWidth: 9; PathPolyline { path: win.bolts[1] } }
            Bolt { strokeColor: "#FFFFFF"; strokeWidth: 2; PathPolyline { path: win.bolts[0] } }
            Bolt { strokeColor: "#FFFFFF"; strokeWidth: 2; PathPolyline { path: win.bolts[1] } }
        }

        component Words: Text { color: "#E2E8F0"; textFormat: Text.PlainText; font { family: "JetBrainsMono Nerd Font"; pixelSize: 13 } }

        Rectangle {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            y: -140
            width: 520; height: 108; radius: 16
            gradient: Gradient {
                GradientStop { position: 0; color: "#F52A2108" }
                GradientStop { position: 1; color: "#F50B0E14" }
            }
            border { width: 2; color: "#FFD700" }
            Rectangle {
                id: medal
                anchors { left: parent.left; leftMargin: 20; verticalCenter: parent.verticalCenter }
                width: 68; height: 68; radius: 34
                color: "#3A2E0A"
                border { width: 3; color: "#FFD700" }
                Words { anchors.centerIn: parent; text: win.feat.rune; color: "#FFD700"; font { family: "Noto Sans Runic"; pixelSize: 34 } }
            }
            Column {
                anchors { left: medal.right; leftMargin: 18; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
                spacing: 4
                Words { text: "FEAT OF THOR"; color: "#00F0FF"; font { pixelSize: 11; letterSpacing: 2 } }
                Words { width: parent.width; elide: Text.ElideRight; text: win.feat.title; color: "#FFD700"; font { pixelSize: 20; bold: true } }
                Words { width: parent.width; elide: Text.ElideRight; wrapMode: Text.Wrap; maximumLineCount: 2; text: win.feat.text }
            }
            Rectangle { id: glow; anchors.fill: parent; radius: parent.radius; color: "#FFF3B0"; opacity: 0 }
        }
    }
}
