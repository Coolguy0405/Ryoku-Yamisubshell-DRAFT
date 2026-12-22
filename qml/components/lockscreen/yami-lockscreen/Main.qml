// Yami's lock face inside Ryoku's lock process. Upstream yami's lock.rs draws
// the login face (wallpaper under a veil, clock, date, kanji) on every screen
// and the password field on the main one, with the field shaking in steps on a
// wrong attempt. Ryoku keeps the session lock and PAM; this entry draws that
// face on top of Ryoku's `lock`, the way MacLock's face sits inside Gokko.
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: entry

    property var screen
    property var lock

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || (entry.home + "/.local/state")

    // Only the main screen takes the password field; the others get the face
    // (clock, date, kanji), exactly like upstream's `if !main { return }`.
    readonly property bool primary: !entry.screen || Quickshell.screens.length === 0 || entry.screen === Quickshell.screens[0]

    anchors.fill: parent

    // Yami dark theme (theme.rs as the bar port reads it)
    readonly property color bg: "#171414"
    readonly property color panel: "#1f1b1b"
    readonly property color border: "#2a2525"
    readonly property color text: "#d9d2cc"
    readonly property color textDim: "#8c8282"
    readonly property color textFaint: "#5a5555"
    readonly property color red: "#d36a5f"
    readonly property color ember: "#ff8a78"

    FontLoader { id: tiny5; source: Qt.resolvedUrl("../../../../data/fonts/Tiny5.ttf") }
    FontLoader { id: jpFont; source: Qt.resolvedUrl("../../../../data/fonts/DotGothic16-Regular.ttf") }
    FontLoader { id: term; source: Qt.resolvedUrl("../../../../data/fonts/TerminessNerdFontMono-Regular.ttf") }

    component PxText: Text {
        color: entry.text
        font.family: tiny5.status === FontLoader.Ready ? tiny5.name : "monospace"
        renderType: Text.NativeRendering
        antialiasing: false
    }

    // Password lives in this entry's own key buffer (no TextInput), the way
    // MacLock's face does inside Gokko; ready while this entry holds focus.
    property string pass: ""
    property int fails: 0
    property bool busy: entry.lock ? entry.lock.state === "busy" : false

    // The current wallpaper, so the face shows the user's own under the veil.
    property string wallpaper: ""
    FileView {
        path: entry.stateHome + "/ryoku-wallpaper"
        printErrors: false
        onLoaded: entry.wallpaper = text().trim().split("\n")[0].replace(/^file:\/\//, "")
    }

    Connections {
        target: entry.lock
        ignoreUnknownSignals: true
        function onStateChanged() {
            if (!entry.lock) return;
            if (entry.lock.state === "failed") {
                entry.pass = "";
                entry.fails++;
                shake.restart();
            }
        }
    }

    // Wrong password: the field shakes in steps, 60 ms each, like upstream.
    SequentialAnimation {
        id: shake
        running: false
        NumberAnimation { target: fieldWrap; property: "x"; to: 8; duration: 60 }
        NumberAnimation { target: fieldWrap; property: "x"; to: -8; duration: 60 }
        NumberAnimation { target: fieldWrap; property: "x"; to: 6; duration: 60 }
        NumberAnimation { target: fieldWrap; property: "x"; to: -6; duration: 60 }
        NumberAnimation { target: fieldWrap; property: "x"; to: 4; duration: 60 }
        NumberAnimation { target: fieldWrap; property: "x"; to: -4; duration: 60 }
        NumberAnimation { target: fieldWrap; property: "x"; to: 0; duration: 60 }
    }

    property var now: new Date()
    Timer { interval: 1000; running: entry.visible; repeat: true; triggeredOnStart: true; onTriggered: entry.now = new Date() }
    function pad(n) { return n < 10 ? "0" + n : "" + n }

    function submit() {
        if (entry.busy || entry.pass.length === 0 || !entry.lock) return;
        entry.lock.authenticate(entry.pass);
    }

    focus: entry.primary
    Keys.onPressed: (ev) => {
        if (!entry.primary) return;
        if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) {
            entry.submit();
            ev.accepted = true;
        } else if (ev.key === Qt.Key_Backspace) {
            entry.pass = entry.pass.slice(0, -1);
            ev.accepted = true;
        } else if (ev.text.length === 1) {
            entry.pass += ev.text;
            ev.accepted = true;
        }
    }

    // Wallpaper under a veil; graphite shows through when there is none.
    Rectangle { anchors.fill: parent; color: entry.bg }
    Image {
        anchors.fill: parent
        visible: entry.wallpaper !== ""
        source: entry.wallpaper ? "file://" + entry.wallpaper : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
    }
    Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.45 }

    // The face: kanji, clock, date on every screen.
    Column {
        anchors.centerIn: parent
        spacing: 10

        PxText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "闇"
            color: entry.red
            font.family: jpFont.status === FontLoader.Ready ? jpFont.name : (tiny5.status === FontLoader.Ready ? tiny5.name : "monospace")
            font.pixelSize: 110
        }

        PxText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: entry.pad(entry.now.getHours()) + ":" + entry.pad(entry.now.getMinutes())
            font.pixelSize: 64
        }

        PxText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: ["Sun","Mon","Tue","Wed","Thu","Fri","Sat"][entry.now.getDay()] + " "
                  + entry.pad(entry.now.getDate()) + "." + entry.pad(entry.now.getMonth() + 1) + "." + entry.now.getFullYear()
            color: entry.textDim
            font.pixelSize: 22
        }
    }

    // The password field, main screen only.
    Column {
        id: fieldWrap
        visible: entry.primary
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 150
        spacing: 8

        Row {
            spacing: 8
            anchors.horizontalCenter: parent.horizontalCenter
            // pixel lock icon
            Canvas {
                width: 14; height: 14
                anchors.verticalCenter: parent.verticalCenter
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = String(entry.red);
                    // shackle
                    ctx.fillRect(3, 0, 1, 1); ctx.fillRect(10, 0, 1, 1);
                    ctx.fillRect(2, 1, 1, 3); ctx.fillRect(11, 1, 1, 3);
                    ctx.fillRect(3, 3, 1, 1); ctx.fillRect(10, 3, 1, 1);
                    // body
                    ctx.fillRect(2, 4, 10, 8);
                    ctx.fillStyle = String(entry.bg);
                    ctx.fillRect(6, 7, 2, 3);
                }
                Component.onCompleted: requestPaint()
            }
            PxText {
                anchors.verticalCenter: parent.verticalCenter
                text: (entry.lock && entry.lock.user) ? entry.lock.user : (Quickshell.env("USER") || "")
                color: entry.text
                font.pixelSize: 18
            }
        }

        // hard pixel shadow, then the field box
        Item {
            width: 392; height: 48
            anchors.horizontalCenter: parent.horizontalCenter
            Rectangle {
                x: 4; y: 4
                width: parent.width - 8; height: parent.height - 8
                color: "#40000000"
            }
            Rectangle {
                anchors.fill: parent
                anchors.rightMargin: 4; anchors.bottomMargin: 4
                color: entry.panel
                border.width: 1
                border.color: entry.fails > 0 ? entry.ember : entry.border

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Repeater {
                        model: entry.pass.length
                        delegate: Rectangle { width: 8; height: 8; color: entry.text }
                    }
                    PxText {
                        visible: entry.pass.length === 0
                        anchors.verticalCenter: parent.verticalCenter
                        text: entry.busy ? "checking…" : "password"
                        color: entry.textFaint
                        font.pixelSize: 16
                    }
                }
            }
        }

        PxText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: {
                if (entry.busy) return "checking…";
                if (entry.lock && entry.lock.message && entry.fails > 0) return entry.lock.message;
                if (entry.fails > 0) return "incorrect ×" + entry.fails;
                return "enter to unlock";
            }
            color: entry.fails > 0 ? entry.ember : entry.textFaint
            font.pixelSize: 16
        }
    }

    // The lock surface swallows pointer input behind the face.
    MouseArea { anchors.fill: parent }
}
