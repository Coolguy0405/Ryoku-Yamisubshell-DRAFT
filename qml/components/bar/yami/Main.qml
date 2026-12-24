import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons as RyokuUi
import shell.services as R

Scope {
    id: root

    // The screen Ryoku's bar Frame hosts this copy on. frameHost = "each"
    // loads the entry once per monitor and hands it the screen as modelData;
    // the window below must bind to THAT screen only, never to all screens.
    property var modelData: null

    // Yami defaults (config.rs)
    property var leftMods: ["launcher","sep","workspaces","sep","mode"]
    property var baseRightMods: ["tray","sep","net","kb","cpu","ram","bat","profile","sep","vol","bright","sep","clock","sep","control","settings","power"]
    property int barWidthPc: 100
    property int barMargin: 0
    property int barPadL: 6
    property int barPadR: 6
    property int barGap: 8
    property int barMid: 12
    property int barTaskGap: 4
    property int sepW: 10
    property string sepStyle: "dots" // dots|line|blocks|gap
    property string sepColorMode: "border" // border|accent|dim
    property string barPos: "top" // top/bottom for now

    // Item settings, written by Ryoku Settings > Desktop > Subshell settings
    // into ~/.config/ryoku/subshells/yami/settings.json.
    FileView {
        id: settingsFile
        blockLoading: true
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config")
              + "/ryoku/subshells/yami/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: yamiSettings
            property bool showActiveWindow: true
            property bool showClock: true
            property bool floatBar: false
            property bool clockDate: true
            property bool clockSeconds: false
        }
    }
    readonly property var centerMods: root.showActiveWindow ? ["tasks"] : []
    readonly property var rightMods: baseRightMods.filter(function (m) {
        return root.showClock || m !== "clock";
    })
    readonly property bool showActiveWindow: yamiSettings.showActiveWindow
    readonly property bool showClock: yamiSettings.showClock
    readonly property bool floatBar: yamiSettings.floatBar
    readonly property bool clockDate: yamiSettings.clockDate
    readonly property bool clockSeconds: yamiSettings.clockSeconds
    readonly property bool isStrip: !floatBar && barWidthPc >= 100
    readonly property int barH: 32
    readonly property int shade: isStrip ? 0 : 3
    // Yami dark theme
    readonly property color bg: "#171414"
    readonly property color bgHi: "#1f1b1b"
    readonly property color border: "#2a2525"
    readonly property color text: "#d9d2cc"
    readonly property color textDim: "#8c8282"
    readonly property color textFaint: "#5a5555"
    readonly property color red: "#d36a5f"
    readonly property color ember: "#ff8a78"
    readonly property color ok: "#8fbf86"
    readonly property color warn: "#d7a66a"
    readonly property color surfaceHi: "#2a2626"

    FontLoader { id: tiny5; source: Qt.resolvedUrl("../../../../data/fonts/Tiny5.ttf") }
    FontLoader { id: term; source: Qt.resolvedUrl("../../../../data/fonts/TerminessNerdFontMono-Regular.ttf") }
    FontLoader { id: jpFont; source: Qt.resolvedUrl("../../../../data/fonts/DotGothic16-Regular.ttf") }

    readonly property string pxFont: tiny5.status === FontLoader.Ready ? tiny5.name : "monospace"
    readonly property string jpName: jpFont.status === FontLoader.Ready ? jpFont.name : pxFont

    function sepColor() {
        if (sepColorMode === "accent") return red;
        if (sepColorMode === "dim") return textFaint;
        return border;
    }
    function low() { return barPos === "bottom"; }

    // Ryoku's bar Frame hosts one copy of this entry per monitor and passes
    // its screen in as root.modelData. Bind the window to that screen only —
    // never to Quickshell.screens, or every copy spawns a window on every
    // monitor (the "two bars" bug). The Component wrapper also keeps win as
    // the component root, so the panel properties below stay in scope for
    // their unqualified references.
    Variants {
        model: root.modelData ? [root.modelData] : []
        delegate: Component {
            PanelWindow {
                id: win
                required property ShellScreen modelData
                screen: modelData
                color: "transparent"
                implicitHeight: barH + shade
                anchors.top: !root.low()
                anchors.bottom: root.low()
                anchors.left: true
                anchors.right: true
                exclusiveZone: barH

                readonly property int sideMargin: {
                    if (root.isStrip) return 0;
                    var ow = win.width;
                    var m = root.floatBar ? root.barMargin : 0;
                    var pc = root.barWidthPc;
                    var hi = Math.max(1, ow - 2*m);
                    var w = Math.max(Math.min(240, hi), Math.min(hi, Math.floor(ow * pc / 100)));
                    return Math.max(m, Math.floor((ow - w - root.shade) / 2));
                }
                readonly property int panelW: win.width - sideMargin * 2 - root.shade
                readonly property int panelH: root.barH

                // shadow (hard, 3px right/bottom)
                Rectangle {
                    visible: !root.isStrip
                    x: sideMargin + root.shade
                    y: root.shade
                    width: panelW
                    height: panelH
                    color: "#70000000"
                }
                // panel
                Rectangle {
                    x: sideMargin
                    y: 0
                    width: root.isStrip ? win.width : panelW
                    height: panelH
                    color: root.bg
                    border.color: root.isStrip ? "transparent" : root.border
                    border.width: root.isStrip ? 0 : 1
                }
                // edge line toward desktop
                Rectangle {
                    visible: true
                    x: sideMargin
                    y: root.isStrip ? (root.low() ? 0 : panelH - 1) : (root.low() ? 0 : panelH - 1)
                    width: root.isStrip ? win.width : panelW
                    height: 1
                    color: root.border
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton && R.ShellState && R.ShellState.requestSurface)
                            R.ShellState.requestSurface("wallMenu", win.modelData.name, null);
                    }
                }

                Item {
                    id: content
                    x: sideMargin
                    y: 0
                    width: root.isStrip ? win.width : panelW
                    height: panelH

                    property var ws: (RyokuUi.Wm && RyokuUi.Wm.workspaces) ? RyokuUi.Wm.workspaces : []
                    property var activeWs: (RyokuUi.Wm && RyokuUi.Wm.focusedWorkspace) ? RyokuUi.Wm.focusedWorkspace : null
                    readonly property string activeTitle: (R.Dock && R.Dock.focusedClient && R.Dock.focusedClient.title) ? R.Dock.focusedClient.title : ""
                    property int tasksAvail: 400

                    function focusedOutputName() {
                        if (RyokuUi.Wm && RyokuUi.Wm.focusedOutput && RyokuUi.Wm.focusedOutput.name) return RyokuUi.Wm.focusedOutput.name;
                        return win.modelData.name || "";
                    }
                    function visibleWorkspaces() {
                        var out = [];
                        var mon = focusedOutputName();
                        for (var i = 0; i < ws.length; i++) {
                            var w = ws[i];
                            if (!w) continue;
                            if (w.monitor && w.monitor.name && w.monitor.name !== mon) continue;
                            out.push(w);
                        }
                        out.sort(function(a,b){ return (a.id||0)-(b.id||0); });
                        var filtered = [];
                        for (var j=0;j<out.length;j++) {
                            var ww = out[j];
                            var busy = ww.active || (ww.lastIpcObject && ww.lastIpcObject.windows > 0);
                            if (busy) filtered.push(ww);
                        }
                        return filtered.length > 0 ? filtered : out.slice(0,5);
                    }

                    Row {
                        id: leftRow
                        x: root.barPadL
                        y: 0
                        height: panelH
                        spacing: root.barGap
                        Repeater {
                            model: root.leftMods
                            delegate: Loader {
                                property string modName: modelData
                                sourceComponent: content.modComponent(modelData)
                                anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                            }
                        }
                    }

                    Row {
                        id: rightRow
                        anchors.right: parent.right
                        anchors.rightMargin: root.barPadR
                        y: 0
                        height: panelH
                        spacing: root.barGap
                        Repeater {
                            model: root.rightMods
                            delegate: Loader {
                                property string modName: modelData
                                sourceComponent: content.modComponent(modelData)
                                anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                            }
                        }
                    }

                    Row {
                        id: centerRow
                        y: 0
                        height: panelH
                        spacing: root.barGap
                        x: {
                            var leftEnd = root.barPadL + leftRow.width;
                            var rightStart = content.width - root.barPadR - rightRow.width;
                            var x0 = leftRow.width > 0 ? leftEnd + root.barMid : leftEnd;
                            var x1 = rightRow.width > 0 ? rightStart - root.barMid : rightStart;
                            var gw = centerRow.width;
                            return Math.max(x0, Math.min(x1 - gw, Math.floor(content.width/2 - gw/2)));
                        }
                        Repeater {
                            model: root.centerMods
                            delegate: Loader {
                                property string modName: modelData
                                sourceComponent: content.modComponent(modelData)
                                anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                            }
                        }
                    }

                    function modComponent(name) {
                        if (name === "sep") return sepComp;
                        if (name === "launcher") return launcherComp;
                        if (name === "workspaces") return workspacesComp;
                        if (name === "mode") return modeComp;
                        if (name === "tasks") return tasksComp;
                        if (name === "tray") return trayComp;
                        if (name === "net") return netComp;
                        if (name === "kb") return kbComp;
                        if (name === "cpu") return cpuComp;
                        if (name === "ram") return ramComp;
                        if (name === "bat") return batComp;
                        if (name === "profile") return profileComp;
                        if (name === "vol") return volComp;
                        if (name === "bright") return brightComp;
                        if (name === "clock") return clockComp;
                        if (name === "control") return controlComp;
                        if (name === "settings") return settingsComp;
                        if (name === "power") return powerComp;
                        return null;
                    }

                    // ---- shared bits ----
                    component PxText: Text {
                        color: root.text
                        font.family: root.pxFont
                        font.pixelSize: 16
                        renderType: Text.NativeRendering
                        antialiasing: false
                    }
                    component Icon7: Canvas {
                        id: ic
                        property string name: ""
                        property color c: root.text
                        property int cell: 2
                        width: 14; height: 14
                        onNameChanged: requestPaint()
                        onCChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.clearRect(0,0,width,height);
                            var map = iconMap();
                            var rows = map[name];
                            if (!rows) return;
                            ctx.fillStyle = c;
                            for (var j=0;j<7;j++) {
                                var row = rows[j] || "";
                                for (var i=0;i<7;i++) {
                                    if (row.charAt(i) === '#') ctx.fillRect(i*cell, j*cell, cell, cell);
                                }
                            }
                        }
                        function iconMap() {
                            return {
                                "sliders":["..#....","#######","..#....",".......","....#..","#######","....#.."],
                                "gear":["#.###.#",".#####.","##...##","##...##","##...##",".#####.","#.###.#"],
                                "power":["...#...",".#.#.#.","#..#..#","#.....#","#.....#",".#...#.","..###.."],
                                "wifi":[".#####.","#.....#","..###..",".#...#.","...#...","..#.#..","...#..."],
                                "lan":["...#...","..###..",".#.#.#.","...#...","...#...","...#...","#######"],
                                "bt":["#.....#","##...#.","#.###..","#..#...","#.###..","##...#.","#.....#"],
                                "speaker":["...#...","..##.#.","####..#","####..#","####..#","..##.#.","...#..."],
                                "mute":["...#...","..##...","####.#.","####..#","####.#.","..##...","...#..."],
                                "sun":["...#...",".#...#.","..###..","#.###.#","..###..",".#...#.","...#..."],
                                "moon":["..###..",".##....","##.....","##.....","##.....",".##...#","..####."],
                                "bolt":["....##.","...##..","..##...",".#####.","...##..","..##...",".##...."],
                                "leaf":["....###","..#####",".###..#",".##..##","#.#.##.","#..##..","#......"],
                                "gauge":[".......","..###..",".#...#.","#..#..#","#.#...#","#.....#","#######"],
                                "float":["####...","#..#...","#.#####","###...#","..#...#","..#...#","..#####"],
                                "tile":["###.###","#.#.#.#","#.#.#.#","#.#.#.#","#.#.#.#","#.#.#.#","###.###"],
                                "down":["...#...","...#...","...#...","#..#..#",".#.#.#.","..###..","...#..."],
                                "up":["...#...","..###..",".#.#.#.","#..#..#","...#...","...#...","...#..."],
                                "dots":[".......",".#.#.#.",".......",".......",".#.#.#.",".......","......."]
                            };
                        }
                    }

                    // ---- separator ----
                    Component {
                        id: sepComp
                        Item {
                            width: root.sepW; height: root.barH
                            Canvas {
                                anchors.fill: parent
                                onPaint: {
                                    var ctx = getContext("2d"); ctx.clearRect(0,0,width,height);
                                    var c = String(root.sepColor());
                                    ctx.fillStyle = c;
                                    var cx = Math.floor(width/2) - 1;
                                    var cy = Math.floor(root.barH/2);
                                    if (root.sepStyle === "line") {
                                        ctx.fillRect(cx, 7, 1, root.barH - 14);
                                    } else if (root.sepStyle === "blocks") {
                                        for (var i=0;i<3;i++) ctx.fillRect(cx, cy - 7 + i*5, 3, 3);
                                    } else if (root.sepStyle === "gap") {
                                        // nothing
                                    } else { // dots
                                        for (var k=0;k<4;k++) ctx.fillRect(cx, cy - 8 + k*4, 2, 2);
                                    }
                                }
                                Component.onCompleted: requestPaint()
                            }
                        }
                    }

                    // ---- launcher ----
                    Component {
                        id: launcherComp
                        Item {
                            width: 26; height: root.barH - 1
                            property bool hov: ma.containsMouse
                            Row {
                                anchors.centerIn: parent
                                spacing: 2
                                Column { spacing: 2; Repeater { model: 2; delegate: Rectangle { width:6; height:6; color: (index===0 || hov) ? root.red : root.textDim } } }
                                Column { spacing: 2; Repeater { model: 2; delegate: Rectangle { width:6; height:6; color: hov ? root.red : root.textDim } } }
                            }
                            MouseArea {
                                id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (R.ShellState && R.ShellState.requestSurface)
                                        R.ShellState.requestSurface("yamiLauncher", win.modelData.name, null);
                                }
                            }
                        }
                    }

                    // ---- workspaces ----
                    Component {
                        id: workspacesComp
                        Row {
                            spacing: 4
                            Repeater {
                                model: content.visibleWorkspaces()
                                delegate: Rectangle {
                                    required property var modelData
                                    property bool active: !!(modelData && modelData.active)
                                    property bool urgent: !!(modelData && modelData.urgent)
                                    property bool busy: active || !!(modelData && modelData.lastIpcObject && modelData.lastIpcObject.windows > 0)
                                    width: 22; height: 22; radius: 0
                                    color: active ? root.red : (maWs.containsMouse ? root.bgHi : "#00000000")
                                    border.width: 1
                                    border.color: active ? root.red : (urgent ? root.warn : (busy ? root.textDim : root.border))
                                    PxText {
                                        anchors.centerIn: parent
                                        text: {
                                            if (modelData && modelData.name && modelData.name.length > 0) return modelData.name.charAt(0);
                                            var n = modelData && modelData.id ? modelData.id : 0;
                                            return n > 0 ? String(n) : "";
                                        }
                                        color: active ? "#0b0909" : (busy ? root.text : root.textDim)
                                        font.pixelSize: 16
                                    }
                                    MouseArea {
                                        id: maWs; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (RyokuUi.Wm && RyokuUi.Wm.focusWorkspace) RyokuUi.Wm.focusWorkspace(modelData.id);
                                            else if (modelData && modelData.activate) modelData.activate();
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ---- mode ----
                    Component {
                        id: modeComp
                        Item {
                            property bool stacking: false
                            width: modeLabel.implicitWidth + 14 + 7 + 14
                            height: 22
                            Rectangle {
                                anchors.fill: parent
                                color: maMode.containsMouse ? root.surfaceHi : "transparent"
                                border.width: maMode.containsMouse ? 1 : 0
                                border.color: root.border
                            }
                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 7
                                spacing: 7
                                Icon7 { name: stacking ? "float" : "tile"; c: root.textDim; anchors.verticalCenter: parent.verticalCenter }
                                PxText { id: modeLabel; text: stacking ? "стол" : "лента"; color: root.text }
                            }
                            MouseArea { id: maMode; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: stacking = !stacking // visual-only placeholder (Niri mode not exposed here)
                            }
                        }
                    }

                    // ---- tasks (active window title) ----
                    Component {
                        id: tasksComp
                        Item {
                            width: Math.min(420, Math.max(120, content.width - leftRow.width - rightRow.width - root.barPadL - root.barPadR - root.barMid*2))
                            height: root.barH
                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 0; spacing: 8
                                Rectangle {
                                    width: 22; height: 22; color: "#00000000"; border.width: 1; border.color: root.border
                                    PxText { anchors.centerIn: parent; text: content.activeTitle.length > 0 ? content.activeTitle.charAt(0).toUpperCase() : "•"; color: root.textDim; font.pixelSize: 12 }
                                }
                                PxText {
                                    text: content.activeTitle.length > 0 ? content.activeTitle : "стол"
                                    color: root.text
                                    elide: Text.ElideRight
                                    width: Math.max(40, parent.parent.width - 34)
                                }
                            }
                        }
                    }

                    // ---- tray (icons) ----
                    Component {
                        id: trayComp
                        Item {
                            property var items: (R.Tray && R.Tray.items) ? R.Tray.items : []
                            visible: items.length > 0
                            width: visible ? (items.length * 24 - 2) : 0
                            height: root.barH
                            Row {
                                spacing: 2
                                anchors.verticalCenter: parent.verticalCenter
                                Repeater {
                                    model: items
                                    delegate: Item {
                                        width: 22; height: 22
                                        Rectangle { anchors.fill: parent; color: maTr.containsMouse ? root.bgHi : "transparent"; border.width: maTr.containsMouse ? 1 : 0; border.color: root.red }
                                        Image {
                                            anchors.centerIn: parent
                                            width: 16; height: 16
                                            source: {
                                                if (modelData && modelData.iconPath) return "file://" + modelData.iconPath;
                                                if (modelData && modelData.iconName && R.Icons && R.Icons.iconSource) return R.Icons.iconSource(modelData.iconName, 16);
                                                return "";
                                            }
                                            sourceSize.width: 16; sourceSize.height: 16
                                            fillMode: Image.PreserveAspectFit
                                            asynchronous: true
                                        }
                                        MouseArea {
                                            id: maTr; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: (mouse) => {
                                                if (!R.Tray) return;
                                                var p = mapToItem(null, mouse.x, mouse.y);
                                                if (mouse.button === Qt.RightButton) R.Tray.contextMenu(modelData.service, p.x, p.y);
                                                else R.Tray.activate(modelData.service, p.x, p.y);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ---- net ----
                    Component {
                        id: netComp
                        Item {
                            property bool off: !(R.Network && R.Network.connection && R.Network.connection.online)
                            property bool wifi: !!(R.Network && R.Network.kind === "wifi")
                            property string label: off ? "нет сети" : ""
                            width: off ? (14 + 6 + offTxt.implicitWidth) : 14
                            height: root.barH
                            property bool hov: maNet.containsMouse
                            Icon7 { x: 0; anchors.verticalCenter: parent.verticalCenter; name: wifi ? "wifi" : "lan"; c: off ? root.ember : (hov ? root.text : root.text) }
                            PxText { id: offTxt; visible: parent.off; x: 20; anchors.verticalCenter: parent.verticalCenter; text: "нет сети"; color: root.ember }
                            MouseArea { id: maNet; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor }
                        }
                    }

                    // ---- kb ----
                    Component {
                        id: kbComp
                        Item {
                            property string s: {
                                var v = content.kbLayout || "";
                                if (!v || v.length === 0) return "??";
                                v = v.toLowerCase();
                                if (v.indexOf("ru") >= 0) return "ru";
                                if (v.indexOf("us") >= 0 || v.indexOf("en") >= 0) return "en";
                                return v.substring(0,2);
                            }
                            width: kbText.implicitWidth + 12
                            height: 22
                            Rectangle { anchors.fill: parent; color: maKb.containsMouse ? root.surfaceHi : "transparent"; border.width: maKb.containsMouse ? 1 : 0; border.color: root.border }
                            PxText { id: kbText; anchors.centerIn: parent; text: s; color: root.text }
                            MouseArea { id: maKb; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor }
                        }
                    }

                    Component.onCompleted: {
                        if (R.Sysinfo && R.Sysinfo.setActive) R.Sysinfo.setActive(root, true);
                    }
                    Component.onDestruction: {
                        if (R.Sysinfo && R.Sysinfo.setActive) R.Sysinfo.setActive(root, false);
                    }
                    readonly property real cpuVal: (R.Sysinfo && R.Sysinfo.cpu !== undefined) ? R.Sysinfo.cpu : 0
                    readonly property real memVal: (R.Sysinfo && R.Sysinfo.mem !== undefined) ? R.Sysinfo.mem : 0
                    readonly property var bat: R.Battery || null
                    readonly property var sink: R.Audio ? R.Audio.sink : null
                    readonly property string kbLayout: (R.KeyboardLayout && R.KeyboardLayout.variant) ? R.KeyboardLayout.variant : ""

                    // ---- stat modules (cpu/ram) ----
                    component StatModule: Item {
                        id: sm
                        property string label: "цп"
                        property real value: 0.0
                        property string valueText: "0%"
                        property bool hot: false
                        width: labelTxt.implicitWidth + 6 + 48 + 6 + 34
                        height: root.barH
                        property bool hov: maStat.containsMouse
                        PxText { id: labelTxt; x:0; anchors.verticalCenter: parent.verticalCenter; text: sm.label; color: hov ? root.textDim : root.textFaint }
                        // gauge 48x10, 6 segments
                        Row {
                            x: labelTxt.implicitWidth + 6
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Repeater {
                                model: 6
                                delegate: Rectangle {
                                    width: 6; height: 10
                                    color: root.surfaceHi
                                    Rectangle {
                                        anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                                        width: {
                                            var seg = 6; var v = Math.max(0, Math.min(1, sm.value));
                                            var amount = Math.max(0, Math.min(1, v*seg - index));
                                            return Math.round(parent.width * amount);
                                        }
                                        color: sm.hot ? root.ember : root.red
                                        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: 1; color: Qt.lighter(parent.color, 1.35); visible: parent.width > 0 }
                                    }
                                }
                            }
                        }
                        PxText {
                            x: labelTxt.implicitWidth + 6 + 48 + 6
                            anchors.verticalCenter: parent.verticalCenter
                            text: sm.valueText
                            color: sm.hot ? root.ember : root.textDim
                        }
                        MouseArea { id: maStat; anchors.fill: parent; hoverEnabled: true }
                    }

                    Component { id: cpuComp; StatModule { label: "цп"; value: content.cpuVal; valueText: Math.round(content.cpuVal*100) + "%"; hot: content.cpuVal > 0.85 } }
                    Component { id: ramComp; StatModule { label: "озу"; value: content.memVal; valueText: Math.round(content.memVal*100) + "%"; hot: content.memVal > 0.85 } }

                    // ---- battery ----
                    Component {
                        id: batComp
                        Item {
                            visible: !!(content.bat && content.bat.present)
                            property var b: content.bat
                            property bool charging: !!(b && b.charging)
                            property bool plugged: !!(b && b.onAc)
                            property bool low: !!(b && b.pct <= 15 && !b.charging && !b.onAc)
                            property real frac: b ? Math.max(0, Math.min(1, b.pct/100)) : 0
                            property string txt: b ? (b.pct + "%") : "--%"
                            property bool hov: maBat.containsMouse
                            width: visible ? (batRow.implicitWidth + 4) : 0
                            height: root.barH
                            Row {
                                id: batRow
                                x: 2
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 6
                                Icon7 { visible: charging; name: "bolt"; c: hov ? root.text : root.ok; anchors.verticalCenter: parent.verticalCenter }
                                Canvas {
                                    width: 22; height: 14
                                    property real frac: parent.parent.frac
                                    property bool low: parent.parent.low
                                    property bool hov: parent.parent.hov
                                    property bool charging: parent.parent.charging
                                    property bool plugged: parent.parent.plugged
                                    onFracChanged: requestPaint(); onLowChanged: requestPaint(); onHovChanged: requestPaint(); onChargingChanged: requestPaint()
                                    onPaint: {
                                        var ctx=getContext("2d"); ctx.clearRect(0,0,width,height);
                                        var cell=2; var x=0,y=0;
                                        function rr(ix,iy,w,h,col){ ctx.fillStyle=col; ctx.fillRect(x+ix*cell,y+iy*cell,w*cell,h*cell); }
                                        var body = low ? root.ember : (hov ? root.text : root.textDim);
                                        var fill = low ? root.ember : ((charging||plugged) ? root.ok : root.red);
                                        var empty = '#3a3535';
                                        rr(1,0,8,1,body); rr(1,6,8,1,body); rr(0,1,1,5,body); rr(9,1,1,5,body); rr(10,2,1,3,body);
                                        var lit = frac <= 0 ? 0 : Math.max(1, Math.ceil(frac * 6));
                                        for (var k=0;k<6;k++) rr(2+k,2,1,3, k<lit?fill:empty);
                                    }
                                    Component.onCompleted: requestPaint()
                                }
                                PxText { text: txt; color: low ? root.ember : (hov ? root.text : root.textDim) }
                            }
                            MouseArea { id: maBat; anchors.fill: parent; hoverEnabled: true }
                        }
                    }

                    // ---- profile ----
                    Component {
                        id: profileComp
                        Item {
                            property string prof: (R.PowerProfiles && R.PowerProfiles.profile) ? R.PowerProfiles.profile : "balanced"
                            property bool present: !!(R.PowerProfiles && R.PowerProfiles.available)
                            property bool readable: (yamiSettings && yamiSettings.powerProfileLabels) === "readable"
                            property string label: readable ? (prof === "balanced" ? "Bal" : (prof === "performance" ? "Perf" : "PwrS")) : (prof === "power-saver" ? "leaf" : (prof === "performance" ? "bolt" : "gauge"))
                            property string icon: prof === "power-saver" ? "leaf" : (prof === "performance" ? "bolt" : "gauge")
                            width: readable ? 40 : 14; height: root.barH
                            Row {
                                anchors.centerIn: parent
                                spacing: 2
                                Icon7 { name: icon; c: maProf.containsMouse ? root.text : (!present ? root.textFaint : (prof === "performance" ? root.red : (prof === "power-saver" ? root.ok : root.textDim))); anchors.verticalCenter: parent.verticalCenter }
                                PxText { visible: readable; text: readable ? label : ""; color: maProf.containsMouse ? root.text : (!present ? root.textFaint : (prof === "performance" ? root.red : (prof === "power-saver" ? root.ok : root.textDim))); anchors.verticalCenter: parent.verticalCenter }
                            }
                            MouseArea {
                                id: maProf; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (!R.PowerProfiles || !R.PowerProfiles.available) return;
                                    var order = ["balanced","performance","power-saver"];
                                    var i = order.indexOf(prof); R.PowerProfiles.setProfile(order[(i+1)%order.length]);
                                }
                            }
                        }
                    }

                    // ---- volume ----
                    Component {
                        id: volComp
                        Item {
                            property var s: content.sink
                            property bool muted: !!(s && s.audio && s.audio.muted)
                            property real vol: (s && s.audio && s.audio.volume !== undefined) ? s.audio.volume : 0
                            property string txt: muted ? "—" : String(Math.round(vol * 100))
                            width: volRow.implicitWidth
                            height: root.barH
                            property bool hov: maVol.containsMouse
                            Row {
                                id: volRow
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 5
                                Icon7 { name: muted ? "mute" : "speaker"; c: muted ? root.textFaint : (hov ? root.text : root.text); anchors.verticalCenter: parent.verticalCenter }
                                PxText { id: volVal; text: txt; color: muted ? root.textFaint : root.text; anchors.verticalCenter: parent.verticalCenter; width: Math.max(implicitWidth, volRef.implicitWidth) }
                                PxText { id: volRef; visible: false; text: "100" }
                            }
                            MouseArea { id: maVol; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: if (s && s.audio) s.audio.muted = !s.audio.muted
                            }
                        }
                    }

                    // ---- brightness ----
                    Component {
                        id: brightComp
                        Item {
                            property real v: (R.OsdFeed && R.OsdFeed.brightness !== undefined) ? R.OsdFeed.brightness : -1
                            property string txt: v >= 0 ? String(Math.round(v * 100)) : "--"
                            width: brRow.implicitWidth
                            height: root.barH
                            property bool hov: maBr.containsMouse
                            Row {
                                id: brRow; anchors.verticalCenter: parent.verticalCenter; spacing: 5
                                Icon7 { name: "sun"; c: hov ? root.text : root.text }
                                PxText { text: txt; color: root.text; width: Math.max(implicitWidth, brRef.implicitWidth) }
                                PxText { id: brRef; visible: false; text: "100" }
                            }
                            MouseArea { id: maBr; anchors.fill: parent; hoverEnabled: true }
                        }
                    }

                    // ---- clock ----
                    Component {
                        id: clockComp
                        Item {
                            id: clockRoot
                            width: clockRow.implicitWidth + 8
                            height: root.barH
                            property bool hov: maClock.containsMouse
                            property var now: new Date()
                            Timer { interval: root.clockSeconds ? 1000 : 15000; running: win.visible; repeat: true; triggeredOnStart: true; onTriggered: clockRoot.now = new Date() }
                            function pad(n){ return n < 10 ? "0"+n : ""+n }
                            function dayRu(d){ return ["вс","пн","вт","ср","чт","пт","сб"][d] }
                            Rectangle {
                                visible: clockRoot.hov
                                x: -4; y: root.barH - 3; width: parent.width + 8; height: 2; color: root.red
                            }
                            Row {
                                id: clockRow
                                anchors.centerIn: parent
                                spacing: 6
                                PxText {
                                    text: clockRoot.pad(clockRoot.now.getHours()) + ":" + clockRoot.pad(clockRoot.now.getMinutes()) + (root.clockSeconds ? ":" + clockRoot.pad(clockRoot.now.getSeconds()) : "")
                                    color: clockRoot.hov ? root.text : root.text
                                }
                                PxText {
                                    visible: root.clockDate
                                    text: clockRoot.dayRu(clockRoot.now.getDay()) + " " + clockRoot.pad(clockRoot.now.getDate()) + "." + clockRoot.pad(clockRoot.now.getMonth()+1)
                                    color: root.textDim
                                }
                            }
                            MouseArea { id: maClock; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor }
                        }
                    }

                    // ---- control/settings/power ----
                    Component {
                        id: controlComp
                        Item {
                            width: 26; height: 22
                            Rectangle { anchors.fill: parent; color: maC.containsMouse ? root.surfaceHi : "transparent"; border.width: maC.containsMouse ? 1 : 0; border.color: root.border }
                            Icon7 { anchors.centerIn: parent; name: "sliders"; c: maC.containsMouse ? root.text : root.textDim }
                            MouseArea { id: maC; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: if (R.ShellState && R.ShellState.requestSurface) R.ShellState.requestSurface("sidebar-left", win.modelData.name, null)
                            }
                        }
                    }
                    Component {
                        id: settingsComp
                        Item {
                            width: 26; height: 22
                            Rectangle { anchors.fill: parent; color: maS.containsMouse ? root.surfaceHi : "transparent"; border.width: maS.containsMouse ? 1 : 0; border.color: root.border }
                            Icon7 { anchors.centerIn: parent; name: "gear"; c: maS.containsMouse ? root.text : root.textDim }
                            MouseArea { id: maS; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: if (R.ShellState && R.ShellState.requestSurface) R.ShellState.requestSurface("settings", win.modelData.name, null)
                            }
                        }
                    }
                    Component {
                        id: powerComp
                        Item {
                            width: 26; height: 22
                            Rectangle { anchors.fill: parent; color: maP.containsMouse ? root.surfaceHi : "transparent"; border.width: maP.containsMouse ? 1 : 0; border.color: root.border }
                            Icon7 { anchors.centerIn: parent; name: "power"; c: root.ember }
                            MouseArea { id: maP; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: if (R.ShellState && R.ShellState.requestSurface) R.ShellState.requestSurface("power", win.modelData.name, null)
                            }
                        }
                    }
                }
            }
        }
    }
}
