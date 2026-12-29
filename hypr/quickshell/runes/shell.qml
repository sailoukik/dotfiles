// ᚱ Shortcut tablet, read from the running Hyprland so it is always right.
// Shortcuts are grouped by the "Group: text" descriptions on the binds.
//   type to search      Esc clears, then closes

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        id: win
        property var binds: []
        readonly property var groups: {
            const words = search.text.toLowerCase().split(/\s+/).filter(w => w)
            const order = ["Apps", "Windows", "Realms", "Capture", "Thor", "Other"]
            return order.map(name => ({
                name,
                rows: binds.filter(b => b.group === name && words.every(w => (b.keys.join(" ") + " " + b.group + " " + b.text).toLowerCase().includes(w)))
            })).filter(g => g.rows.length)
        }

        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "thor-runes"

        function keyName(key) {
            const names = { xf86poweroff: "Power", "mouse:272": "Left drag", "mouse:273": "Right drag", grave: "`", slash: "/", period: ".", space: "Space", return: "Enter" }
            return names[key.toLowerCase()] ?? (key.length === 1 ? key.toUpperCase() : key[0].toUpperCase() + key.slice(1))
        }

        function parse(json) {
            const rows = new Map()
            for (const b of JSON.parse(json)) {
                const mods = [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]].filter(m => b.modmask & m[0]).map(m => m[1])
                const split = b.description.match(/^(Apps|Windows|Realms|Capture|Thor): (.+)$/)
                const text = split ? split[2] : b.description || "No description"
                const id = b.description ? mods.join() + b.description : mods.join() + b.key
                if (!rows.has(id)) rows.set(id, { group: split ? split[1] : "Other", text, mods, all: [] })
                rows.get(id).all.push(keyName(b.key))
            }
            // Number rows and arrows share one line
            binds = [...rows.values()].map(r => {
                const key = r.all.length === 1 ? r.all[0] : r.all.every(k => /^\d$/.test(k)) ? `${r.all[0]} – ${r.all[r.all.length - 1]}`
                          : r.all.every(k => /^(Left|Right|Up|Down)$/.test(k)) ? "Arrows" : r.all.join(" / ")
                return { group: r.group, text: r.text, keys: [...r.mods, key] }
            })
        }

        Process {
            running: true
            command: ["hyprctl", "binds", "-j"]
            stdout: StdioCollector { onStreamFinished: win.parse(text) }
        }

        component Words: Text {
            color: "#E2E8F0"
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 13 }
        }

        MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

        Rectangle {
            id: tablet
            anchors.centerIn: parent
            width: Math.min(1120, win.width - 80)
            height: Math.min(win.height - 120, Math.max(300, flow.height + 172))
            radius: 18
            color: "#EB0B0E14"
            border { width: 2; color: "#FFD700" }
            MouseArea { anchors.fill: parent }

            Words {
                id: heading
                anchors { top: parent.top; topMargin: 24; horizontalCenter: parent.horizontalCenter }
                text: "ᚱ ᚢ ᚾ ᛖ ᛊ"; color: "#00F0FF"
                font { family: "Noto Sans Runic"; pixelSize: 18 }
            }
            Rectangle {
                id: box
                anchors { top: heading.bottom; topMargin: 14; horizontalCenter: parent.horizontalCenter }
                width: 420; height: 38; radius: 12
                color: "#1A2536"
                border { width: 1; color: "#00F0FF" }
                TextInput {
                    id: search
                    anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                    verticalAlignment: TextInput.AlignVCenter
                    color: "#FFD700"
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
                    clip: true
                    focus: true
                    Keys.onEscapePressed: text ? text = "" : Qt.quit()
                    Words { anchors.verticalCenter: parent.verticalCenter; visible: !parent.text; text: "Search the runes..."; color: "#7388A3"; font.pixelSize: 14 }
                }
            }

            Flickable {
                anchors { top: box.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; margins: 26 }
                contentHeight: flow.height
                clip: true
                Row {
                    id: flow
                    spacing: 28
                    readonly property real column: (parent.width - spacing * 2) / 3
                    // Fill three columns evenly, keeping each group whole
                    readonly property var columns: {
                        const out = [[], [], []], size = [0, 0, 0]
                        for (const g of win.groups.slice().sort((a, b) => b.rows.length - a.rows.length)) {
                            const i = size.indexOf(Math.min(...size))
                            out[i].push(g)
                            size[i] += g.rows.length + 2
                        }
                        return out
                    }
                    Repeater {
                        model: flow.columns
                        Column {
                            required property var modelData
                            width: flow.column
                            spacing: 22
                            Repeater {
                                model: parent.modelData
                                Column {
                                    required property var modelData
                                    width: flow.column
                                    spacing: 9
                                    Words { text: modelData.name; color: "#FFD700"; font { pixelSize: 16; bold: true } }
                                    Repeater {
                                        model: modelData.rows
                                        Item {
                                            id: line
                                            required property var modelData
                                            width: flow.column; height: 24
                                            Words {
                                                anchors { left: parent.left; right: caps.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                                text: line.modelData.text; elide: Text.ElideRight
                                            }
                                            Row {
                                                id: caps
                                                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                                                spacing: 4
                                                Repeater {
                                                    model: line.modelData.keys
                                                    Rectangle {
                                                        required property string modelData
                                                        width: cap.implicitWidth + 12; height: 22; radius: 6
                                                        color: "#1A2536"
                                                        border { width: 1; color: "#3D5573" }
                                                        Words { id: cap; anchors.centerIn: parent; text: parent.modelData; color: "#9FF6FF"; font.pixelSize: 11 }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Words { anchors.centerIn: parent; visible: win.binds.length > 0 && win.groups.length === 0; text: "No such rune is carved here"; color: "#A2B2C8" }
        }
    }
}
