import QtQuick
import QtQuick.Layouts
import shell.services as R
import shell.barkit as Style

Item {
    id: root
    property string kind: "volume"
    property var screen: null
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    readonly property string placement: "top"
    readonly property real level: root.maxValue > 0 ? Math.max(0, Math.min(1, root.value / root.maxValue)) : 0
    readonly property string title: root.label !== "" ? root.label : (root.kind === "mic" ? "Microphone" : (root.kind === "brightness" ? "Brightness" : "Volume"))
    readonly property string valueText: root.muted ? "Muted" : (Math.round(root.level * 100) + "%")

    implicitWidth: 280
    implicitHeight: 56

    Style.StyleRect {
        anchors.centerIn: parent
        width: 260
        height: 44
        radius: R.Theme.designRadius(8, 8)
        color: R.Theme.surface
        border.width: 1
        border.color: R.Theme.outlineVariant
        opacity: root.shown ? 1 : 0
        scale: root.shown ? 1 : 0.96
        Behavior on opacity { NumberAnimation { duration: 120 } }
        Behavior on scale { NumberAnimation { duration: 120 } }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 10
            Text {
                text: root.kind === "brightness" ? "☀" : (root.muted || root.level === 0 ? "🔇" : "🔊")
                color: root.muted ? R.Theme.onSurfaceVariant : R.Theme.primary
                font.pixelSize: 14
                font.family: R.Theme.fontPrimary
            }
            Rectangle {
                Layout.fillWidth: true
                height: 6
                radius: 3
                color: R.Theme.surfaceContainer
                Rectangle {
                    height: parent.height
                    radius: 3
                    width: parent.width * root.level
                    color: root.muted ? R.Theme.onSurfaceVariant : R.Theme.primary
                    Behavior on width { NumberAnimation { duration: 80 } }
                }
            }
            Text {
                text: root.valueText
                color: root.muted ? R.Theme.onSurfaceVariant : R.Theme.onSurface
                font.pixelSize: 12
                font.family: R.Theme.fontPrimary
            }
        }
    }
}
