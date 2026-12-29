// ᛊ Saga card: opened by scripts/overlay.sh and quits when closed
//   ← → other days      Esc or click outside   close

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        id: win
        property int ago: 0
        property var saga: null

        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "thor-saga"

        function turn(by) {
            if (ago + by < 0 || reader.running) return
            ago += by
            reader.running = true
        }

        Process {
            id: reader
            running: true
            command: [Quickshell.env("HOME") + "/.config/hypr/scripts/saga.py", String(win.ago)]
            stdout: StdioCollector { onStreamFinished: { try { win.saga = JSON.parse(text) } catch (e) { console.warn("saga:", e) } } }
        }

        component Words: Text {
            color: "#E2E8F0"
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 13 }
        }
        component Turn: Words {
            property int by: 1
            text: by > 0 ? "‹" : "›"
            color: "#00F0FF"
            opacity: by < 0 && win.ago === 0 ? 0.2 : 1
            font.pixelSize: 26
            MouseArea { anchors.fill: parent; anchors.margins: -10; cursorShape: Qt.PointingHandCursor; onClicked: win.turn(parent.by) }
        }
        component Feat: Column {
            property string value
            property string label
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            spacing: 2
            Words { anchors.horizontalCenter: parent.horizontalCenter; text: parent.value; color: "#FFD700"; font { pixelSize: 24; bold: true } }
            Words { anchors.horizontalCenter: parent.horizontalCenter; text: parent.label; color: "#A2B2C8"; font.pixelSize: 11 }
        }

        MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

        Rectangle {
            id: card
            anchors.centerIn: parent
            width: 520
            height: page.implicitHeight + 56
            radius: 18
            color: "#EB0B0E14"
            border { width: 2; color: "#FFD700" }
            visible: win.saga !== null
            scale: visible ? 1 : 0.92
            Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: page
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 28 }
                spacing: 16

                Words { Layout.alignment: Qt.AlignHCenter; text: "ᚦ ᛟ ᚱ ᛊ   ᛊ ᚨ ᚷ ᚨ"; color: "#00F0FF"; font { family: "Noto Sans Runic"; pixelSize: 16 } }
                RowLayout {
                    Layout.fillWidth: true
                    Turn { by: 1 }
                    Column {
                        Layout.fillWidth: true
                        Words { anchors.horizontalCenter: parent.horizontalCenter; text: win.saga?.day ?? ""; color: "#FFD700"; font { pixelSize: 26; bold: true } }
                        Words { anchors.horizontalCenter: parent.horizontalCenter; text: win.saga?.date ?? ""; color: "#A2B2C8" }
                    }
                    Turn { by: -1 }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: "#40FFD700" }

                RowLayout {
                    Layout.fillWidth: true
                    Feat { value: win.saga?.time ?? ""; label: win.saga?.span || "screen time" }
                    Feat { value: win.saga?.commits ?? 0; label: win.saga?.commits ? `commits  +${win.saga.added} −${win.saga.removed}` : "commits" }
                    Feat { value: win.saga?.shots ?? 0; label: "screenshots" }
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 9
                    visible: (win.saga?.apps.length ?? 0) > 0
                    Repeater {
                        model: win.saga?.apps ?? []
                        Item {
                            required property var modelData
                            required property int index
                            width: parent.width; height: 32
                            Words { text: modelData.name; width: parent.width - 90; elide: Text.ElideRight }
                            Words { anchors.right: parent.right; text: modelData.time; color: "#A2B2C8" }
                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: parent.width; height: 7; radius: 4; color: "#1A2536"
                                Rectangle {
                                    height: parent.height; radius: 4
                                    width: Math.max(7, parent.width * modelData.share)
                                    color: index === 0 ? "#FFD700" : "#00C8E0"
                                }
                            }
                        }
                    }
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 5
                    Repeater {
                        model: win.saga?.verses ?? []
                        Words {
                            required property string modelData
                            width: parent.width; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter
                            text: modelData; font.italic: true
                        }
                    }
                }
                Words {
                    Layout.fillWidth: true
                    visible: !!win.saga?.repos
                    horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                    text: "Forged in " + (win.saga?.repos ?? ""); color: "#A2B2C8"; font.pixelSize: 11
                }
            }
        }

        Item {
            focus: true
            Keys.onEscapePressed: Qt.quit()
            Keys.onLeftPressed: win.turn(1)
            Keys.onRightPressed: win.turn(-1)
        }
    }
}
