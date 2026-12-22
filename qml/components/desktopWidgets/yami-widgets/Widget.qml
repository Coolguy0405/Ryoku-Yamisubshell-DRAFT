// Yami's desktop widgets inside Ryoku's desktop widget host.
// Faces: clock (time + date), graph (CPU / RAM history), weather (temp + city).
// Drawn in whole pixels like upstream yami's widgets; upstream yami stays MIT.
import QtQuick
import Quickshell
import shell.services as R

Item {
    id: face

    property string faceId: "clock"
    property string kind: "face"
    property string prefix: "yamiClock"
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: "small"
    property string inkColorA: ""
    property bool ryokuStyle: true
    property var optionOverrides: ({})

    readonly property string size: ["small", "medium", "large"].indexOf(face.sizeCfg) >= 0 ? face.sizeCfg : "small"
    readonly property var footprint: faceHost.dims(face.size)

    implicitWidth: face.footprint[0] * face.scaleCfg
    implicitHeight: face.footprint[1] * face.scaleCfg
    width: implicitWidth
    height: implicitHeight

    FaceHost {
        id: faceHost
        active: face.visible
    }

    FontLoader { id: tiny5; source: Qt.resolvedUrl("../../../../data/fonts/Tiny5.ttf") }
    FontLoader { id: term; source: Qt.resolvedUrl("../../../../data/fonts/TerminessNerdFontMono-Regular.ttf") }

    readonly property color text: "#d9d2cc"
    readonly property color textDim: "#8c8282"
    readonly property color red: "#d36a5f"
    readonly property color ok: "#8fbf86"
    readonly property color bg: "#171414"

    function pad(n) { return n < 10 ? "0" + n : "" + n }

    property var now: new Date()
    Timer { interval: 1000; running: face.visible; repeat: true; triggeredOnStart: true; onTriggered: face.now = new Date() }

    // ---- weather icon map (7x7 pixel) ----
    function iconRows(name) {
        return {
            "sun": ["...#...", ".#...#.", "..###..", "#.###.#", "..###..", ".#...#.", "...#..."],
            "cloud": [".......", ".####.", "#....#", "##..##", "#######", "#######", "......."],
            "rain": [".......", ".####.", "#....#", "#....#", "#######", "#...#.#", "#.#.#.#"],
            "snow": [".......", ".####.", "#....#", "#*#*#*", "#######", "*#*#*#", "#######"]
        }[name] || [".......", ".#.#.#.", ".......", ".......", ".#.#.#.", ".......", "......."];
    }

    Canvas {
        id: clockCanvas
        visible: face.faceId === "clock"
        width: face.footprint[0]; height: face.footprint[1]
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            var n = face.now;
            var t = face.pad(n.getHours()) + ":" + face.pad(n.getMinutes());
            var d = ["Sun","Mon","Tue","Wed","Thu","Fri","Sat"][n.getDay()] + " "
                  + face.pad(n.getDate()) + "." + face.pad(n.getMonth() + 1);
            var fs = Math.max(8, Math.floor(height / 5));
            var ds = Math.max(6, Math.floor(height / 12));
            ctx.fillStyle = face.text;
            ctx.font = fs + "px monospace";
            ctx.textAlign = "center"; ctx.textBaseline = "middle";
            ctx.fillText(t, width / 2, height / 2 - ds);
            ctx.fillStyle = face.textDim;
            ctx.font = ds + "px monospace";
            ctx.fillText(d, width / 2, height / 2 + fs / 2 + 2);
        }
        Timer { interval: 1000; repeat: true; running: visible; onTriggered: requestPaint() }
    }

    Canvas {
        id: graphCanvas
        visible: face.faceId === "graph"
        width: face.footprint[0]; height: face.footprint[1]
        readonly property var sys: R.Sysinfo
        property int bars: 24
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            var h = (face.sys && face.sys.cpuHistory) ? face.sys.cpuHistory : [];
            var n = h.length;
            if (n === 0) return;
            var bw = Math.max(2, Math.floor(width / face.bars));
            var gap = Math.max(1, Math.floor(bw / 3));
            var base = height - 4;
            var maxW = Math.min(face.bars, n);
            ctx.fillStyle = face.red;
            for (var i = 0; i < maxW; i++) {
                var v = Math.max(0, Math.min(1, h[n - maxW + i] || 0));
                var bh = Math.max(1, Math.floor(v * (base - 4)));
                var x = i * (bw + gap);
                ctx.fillRect(x, base - bh, bw - gap, bh);
            }
            // RAM line under CPU graph
            var ram = (face.sys && face.sys.mem !== undefined) ? face.sys.mem : 0;
            ctx.fillStyle = face.ok;
            var rh = Math.max(1, Math.floor(ram * (base - 4)));
            ctx.fillRect(0, base - rh, Math.min(width, maxW * (bw + gap)), rh);
        }
        Timer { interval: 2000; repeat: true; running: visible; onTriggered: requestPaint() }
    }

    Canvas {
        id: weatherCanvas
        visible: face.faceId === "weather"
        width: face.footprint[0]; height: face.footprint[1]
        readonly property var w: R.Weather
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            var temp = (face.w && face.w.tempNow !== undefined) ? face.w.tempNow : "--";
            var city = (face.w && face.w.city) ? face.w.city : "";
            var day = (face.w && face.w.isDay !== undefined) ? face.w.isDay : true;
            var fs = Math.max(8, Math.floor(height / 4));
            var cell = Math.max(2, Math.floor(Math.min(width, height) / 14));
            var cx = width / 2, cy = height / 2 - fs / 2 - 4;
            function rr(x, y, w, h) { ctx.fillRect(x * cell, y * cell, w * cell, h * cell); }
            ctx.fillStyle = face.text;
            if (day) {
                // sun
                rr(1, 0, 1, 1); rr(1, 6, 1, 1); rr(0, 1, 1, 1); rr(6, 1, 1, 1);
                rr(0, 2, 1, 1); rr(6, 2, 1, 1); rr(0, 4, 1, 1); rr(6, 4, 1, 1);
                rr(0, 5, 1, 1); rr(6, 5, 1, 1); rr(1, 7, 1, 1); rr(1, 7, 1, 1);
                ctx.fillStyle = face.red;
                for (var k = 0; k < 5; k++) rr(2 + k, 3, 1, 1);
                ctx.fillStyle = face.text;
                rr(3, 2, 1, 3);
            } else {
                // moon
                ctx.fillStyle = face.textDim;
                rr(1, 1, 1, 1); rr(1, 2, 1, 1); rr(1, 5, 1, 1); rr(1, 6, 1, 1);
                rr(2, 0, 1, 1); rr(2, 7, 1, 1); rr(5, 0, 1, 1); rr(5, 7, 1, 1);
                ctx.fillStyle = face.text;
                rr(3, 2, 1, 1); rr(3, 5, 1, 1); rr(4, 3, 1, 1);
            }
            ctx.font = fs + "px monospace";
            ctx.textAlign = "center"; ctx.textBaseline = "middle";
            ctx.fillStyle = face.text;
            ctx.fillText(temp + "°", cx, cy + fs / 2 + 4);
            ctx.font = Math.max(6, Math.floor(height / 12)) + "px monospace";
            ctx.fillStyle = face.textDim;
            ctx.fillText(city, cx, cy + fs + 8);
        }
        Timer { interval: 30000; repeat: true; running: visible; onTriggered: requestPaint() }
    }
}
