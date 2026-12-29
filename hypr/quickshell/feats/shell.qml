// 🏆 Hall of feats, opened by scripts/overlay.sh. Esc or a click closes it.

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        id: win
        property var feats: []
        readonly property int earned: feats.filter(f => f.earned).length

        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "thor-feats"

        Process {
            running: true
            command: [Quickshell.env("HOME") + "/.config/hypr/scripts/feats.py", "list"]
            stdout: StdioCollector { onStreamFinished: { try { win.feats = JSON.parse(text) } catch (e) { console.warn("feats:", e) } } }
        }

        component Words: Text { color: "#E2E8F0"; font { family: "JetBrainsMono Nerd Font"; pixelSize: 13 } }

        MouseArea { anchors.fill: parent; onClicked: Qt.quit() }
        Rectangle {
            anchors.centerIn: parent
            width: grid.width + 56; height: page.implicitHeight + 52
            radius: 18
            color: "#EB0B0E14"
            border { width: 2; color: "#FFD700" }
            visible: win.feats.length > 0
            MouseArea { anchors.fill: parent }

            Column {
                id: page
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 26 }
                spacing: 16
                Words { anchors.horizontalCenter: parent.horizontalCenter; text: "Feats of Thor"; color: "#FFD700"; font { pixelSize: 24; bold: true } }
                Words { anchors.horizontalCenter: parent.horizontalCenter; text: `${win.earned} of ${win.feats.length} earned`; color: "#A2B2C8" }
                Grid {
                    id: grid
                    columns: 3; spacing: 12
                    Repeater {
                        model: win.feats
                        Rectangle {
                            id: feat
                            required property var modelData
                            readonly property bool won: modelData.earned !== ""
                            width: 340; height: 84; radius: 12
                            color: won ? "#33FFD700" : "#1A2536"
                            border { width: 1; color: won ? "#FFD700" : "#2C3E58" }
                            Rectangle {
                                id: medal
                                anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                                width: 52; height: 52; radius: 26
                                color: feat.won ? "#3A2E0A" : "#111927"
                                border { width: 2; color: feat.won ? "#FFD700" : "#3D5573" }
                                Words { anchors.centerIn: parent; text: feat.modelData.rune; color: feat.won ? "#FFD700" : "#5B7596"; font { family: "Noto Sans Runic"; pixelSize: 26 } }
                            }
                            Column {
                                anchors { left: medal.right; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                                spacing: 4
                                Words { width: parent.width; elide: Text.ElideRight; text: feat.modelData.name; color: feat.won ? "#FFD700" : "#E2E8F0"; font { pixelSize: 14; bold: true } }
                                Words { width: parent.width; elide: Text.ElideRight; text: feat.modelData.how; color: "#A2B2C8"; font.pixelSize: 11 }
                                Words { visible: feat.won; text: "Earned " + feat.modelData.earned; color: "#00F0FF"; font.pixelSize: 11 }
                                Row {
                                    visible: !feat.won
                                    spacing: 10
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 160; height: 6; radius: 3; color: "#0B0E14"
                                        Rectangle { width: parent.width * feat.modelData.have / feat.modelData.goal; height: 6; radius: 3; color: "#00C8E0" }
                                    }
                                    Words { text: `${feat.modelData.have} / ${feat.modelData.goal}`; color: "#A2B2C8"; font.pixelSize: 11 }
                                }
                            }
                        }
                    }
                }
            }
        }
        Item { focus: true; Keys.onEscapePressed: Qt.quit() }
    }
}
