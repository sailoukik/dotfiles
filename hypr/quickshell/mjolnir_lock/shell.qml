// ⚒ Mjölnir lock screen, started by scripts/lock.sh
//
// Uses the Wayland session lock: Hyprland itself keeps the session hidden, even if
// this program dies. Exit code 42 means unlocked with the right password. After any
// other exit, lock.sh hands the still-locked session to hyprlock.

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property string hypr:  Quickshell.env("HOME") + "/.config/hypr"
    readonly property bool   quiet: Quickshell.env("THOR_LOCK_QUIET") === "1"
    readonly property var    runes: "ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ".split("")

    property string password: ""
    property string message: ""
    property string state: "ready" // ready, checking, unworthy, worthy
    property int    failures: 0
    property bool   capsLock: false
    property string status: ""
    property string playing: ""

    signal struck()   // hammer lands
    signal unworthy()

    settings.watchFiles: false // never reload while locked

    function sound(name, volume) {
        Quickshell.execDetached(["pw-play", "--volume", String(volume), hypr + "/sounds/" + name + ".wav"])
    }
    function fallback() { Qt.exit(1) }

    function submit() {
        if (state === "checking" || state === "worthy" || password === "") return
        state = "checking"
        message = ""
        if (!pam.start()) fallback()
    }

    PamContext {
        id: pam
        config: "hyprlock"
        onPamMessage: {
            if (responseRequired) respond(root.password)
            else if (messageIsError) root.message = message
        }
        onCompleted: result => {
            root.password = ""
            if (result === PamResult.Success) {
                root.state = "worthy"
                root.sound("thunder_strike", 0.7)
                release.start()
            } else {
                root.failures++
                root.state = "unworthy"
                root.sound("uru_clang", 0.5)
                root.unworthy()
                caps.running = true
            }
        }
        onError: root.fallback()
    }

    // Let the hammer rise, unlock, then leave once Hyprland has been told
    SequentialAnimation {
        id: release
        PauseAnimation { duration: 420 }
        ScriptAction { script: lock.locked = false }
        PauseAnimation { duration: 150 }
        ScriptAction { script: Qt.exit(42) }
    }

    // Hyprland never confirmed the lock: let hyprlock try
    Timer { interval: 4000; running: true; onTriggered: if (!lock.secure) root.fallback() }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Process {
        id: caps
        running: true
        command: ["sh", "-c", "cat /sys/class/leds/*capslock/brightness 2>/dev/null | grep -q '[1-9]'"]
        onExited: code => root.capsLock = code === 0
    }
    Process {
        id: info
        command: ["sh", "-c", 'cd "$0" && echo "$(./battery_lock.sh)   •   $(./network_lock.sh)" && ./player_lock.sh', root.hypr + "/scripts"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n")
                root.status = lines[0] ?? ""
                root.playing = lines[1] ?? ""
            }
        }
    }
    Timer { interval: 15000; running: true; repeat: true; triggeredOnStart: true; onTriggered: info.running = true }

    WlSessionLock {
        id: lock
        locked: true

        WlSessionLockSurface {
            id: surface
            color: "#0B0E14"

            component Words: Text {
                color: "#E2E8F0"
                horizontalAlignment: Text.AlignHCenter
                font { family: "JetBrainsMono Nerd Font"; pixelSize: 15 }
            }
            component Action: Words {
                property var command
                MouseArea {
                    anchors.fill: parent; anchors.margins: -8
                    cursorShape: Qt.PointingHandCursor
                    onClicked: parent.command ? Quickshell.execDetached(parent.command) : root.fallback()
                }
            }

            Item {
                id: scene
                anchors.fill: parent

                Image {
                    anchors.fill: parent
                    source: "file://" + (Quickshell.env("THOR_LOCK_IMAGE") || root.hypr + "/wallpapers/thor_wallpaper.jpg")
                    sourceSize.height: Math.round(surface.height * (surface.screen?.devicePixelRatio ?? 1))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#A005080F" }
                        GradientStop { position: 1; color: "#E005080F" }
                    }
                }

                Words { x: 32; y: 26; text: root.status; color: "#00F0FF" }

                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height * 0.09
                    Words { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "HH:mm"); color: "#FFD700"; font { pixelSize: 104; bold: true } }
                    Words { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "dddd, d MMMM"); color: "#00F0FF"; font.pixelSize: 20 }
                    Words { anchors.horizontalCenter: parent.horizontalCenter; topPadding: 8; width: Math.min(implicitWidth, 600); elide: Text.ElideRight; text: root.playing }
                }

                // Shock ring where the hammer lands
                Rectangle {
                    id: ring
                    property real grow: 0
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: hammer.rest + hammer.height * 0.94 - height / 2
                    width: 200 + 900 * grow; height: width * 0.16; radius: height / 2
                    color: "transparent"
                    border { width: 4; color: "#9FF6FF" }
                    opacity: grow > 0 && grow < 1 ? (1 - grow) * 0.8 : 0
                }

                Image {
                    id: hammer
                    readonly property real rest: scene.height * 0.36
                    width: 208; height: 256
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: -height
                    source: "file://" + root.hypr + "/assets/mjolnir.png"
                    smooth: true; mipmap: true
                    transformOrigin: Item.Bottom
                }

                // One rune lights up for each character
                Row {
                    id: slots
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: hammer.rest + hammer.height + 34
                    height: 34
                    spacing: 6
                    Repeater {
                        model: Math.max(8, Math.min(24, root.password.length))
                        Words {
                            required property int index
                            readonly property bool lit: index < root.password.length || root.state === "worthy"
                            text: root.runes[index]
                            color: root.state === "unworthy" && !root.password ? "#FF5555" : lit ? "#FFD700" : "#4A5C74"
                            scale: lit ? 1.15 : 1
                            font { family: "Noto Sans Runic"; pixelSize: 24 }
                            Behavior on color { ColorAnimation { duration: 120 } }
                            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutBack } }
                        }
                    }
                }
                Words {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: slots.y + 50
                    text: root.state === "checking" ? "The hammer judges you..."
                        : root.state === "worthy" ? "⚡ Worthy"
                        : root.state === "unworthy" && !root.password ? "You are not worthy" + (root.failures > 1 ? ` (${root.failures})` : "")
                        : "Speak your password, worthy one"
                    color: root.state === "unworthy" && !root.password ? "#FF5555" : root.state === "worthy" ? "#FFD700" : "#A2B2C8"
                }
                Words {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: slots.y + 78
                    text: root.message || (root.capsLock ? "Caps Lock is on" : "")
                    color: "#FFD700"
                    font.pixelSize: 13
                }

                Row {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 44 }
                    spacing: 48
                    Action { text: "󰤄  Suspend"; color: "#00F0FF"; command: ["systemctl", "suspend"] }
                    Action { text: "󰜉  Reboot"; color: "#FFD700"; command: ["systemctl", "reboot"] }
                    Action { text: "󰐥  Power"; color: "#FF5555"; command: ["systemctl", "poweroff"] }
                    Action { text: "󰌾  Plain lock"; color: "#A2B2C8" } // switches to hyprlock
                }
            }

            Rectangle { id: flash; anchors.fill: parent; color: "#DFFBFF"; opacity: 0 }

            SequentialAnimation {
                running: true
                PauseAnimation { duration: 120 }
                NumberAnimation { target: hammer; property: "y"; to: hammer.rest; duration: 260; easing.type: Easing.InCubic }
                ScriptAction { script: if (!root.quiet && surface.screen === Quickshell.screens[0]) root.sound("mjolnir_strike", 1) }
                ParallelAnimation {
                    SequentialAnimation {
                        NumberAnimation { target: flash; property: "opacity"; to: 0.55; duration: 30 }
                        NumberAnimation { target: flash; property: "opacity"; to: 0; duration: 380; easing.type: Easing.OutQuad }
                    }
                    NumberAnimation { target: ring; property: "grow"; from: 0; to: 1; duration: 620; easing.type: Easing.OutCubic }
                    SequentialAnimation {
                        loops: 3
                        NumberAnimation { target: shake; property: "y"; to: 7; duration: 30 }
                        NumberAnimation { target: shake; property: "y"; to: -4; duration: 40 }
                        NumberAnimation { target: shake; property: "y"; to: 0; duration: 40 }
                    }
                }
            }
            SequentialAnimation {
                id: refuse // the hammer will not be lifted
                NumberAnimation { target: hammer; property: "rotation"; to: -5; duration: 60 }
                NumberAnimation { target: hammer; property: "rotation"; to: 5; duration: 90 }
                NumberAnimation { target: hammer; property: "rotation"; to: -3; duration: 80 }
                NumberAnimation { target: hammer; property: "rotation"; to: 0; duration: 80 }
            }
            ParallelAnimation {
                running: root.state === "worthy"
                NumberAnimation { target: hammer; property: "y"; to: -hammer.height; duration: 380; easing.type: Easing.InBack }
                SequentialAnimation {
                    NumberAnimation { target: flash; property: "opacity"; to: 0.4; duration: 60 }
                    NumberAnimation { target: flash; property: "opacity"; to: 0; duration: 300 }
                }
            }
            Connections { target: root; function onUnworthy() { refuse.restart() } }
            Translate { id: shake }
            Component.onCompleted: scene.transform = [shake]

            TextInput {
                id: input
                opacity: 0
                focus: true
                echoMode: TextInput.Password
                enabled: root.state !== "checking" && root.state !== "worthy"
                onTextEdited: { root.password = text; if (root.state === "unworthy") root.state = "ready" }
                onAccepted: root.submit()
                Keys.onEscapePressed: { text = ""; root.password = "" }
                Keys.onPressed: e => { if (e.key === Qt.Key_CapsLock) caps.running = true }
                Keys.onReleased: e => { if (e.key === Qt.Key_CapsLock) caps.running = true }
                onEnabledChanged: if (enabled) forceActiveFocus()
                Connections { target: root; function onPasswordChanged() { if (input.text !== root.password) input.text = root.password } }
            }
            MouseArea { anchors.fill: parent; z: -1; onPressed: input.forceActiveFocus() }
        }
    }
}
