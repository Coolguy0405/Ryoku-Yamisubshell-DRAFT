import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import shell.services as R
import shell.barkit as Style

Item {
    id: root
    property bool shown: false
    property string monitor: ""
    function show(mon) { monitor = mon || Quickshell.screens[0]?.name || ""; shown = true; }
    function hide() { shown = false; }
    function toggle(mon) { if (shown) hide(); else show(mon); }
    function stateDump() { return JSON.stringify({shown: shown, monitor: monitor}); }

    readonly property var actions: [
        { label: "Lock", action: "lock" },
        { label: "Suspend", action: "suspend" },
        { label: "Log out", action: "logout" },
        { label: "Reboot", action: "reboot" },
        { label: "Shutdown", action: "shutdown" }
    ]

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            visible: root.shown && (root.monitor === "" || root.monitor === modelData.name)
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ryoku-yami-power"
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            MouseArea { anchors.fill: parent; onClicked: root.hide() }
            Style.StyleRect {
                anchors.centerIn: parent
                width: Math.min(360, parent.width - 40)
                height: col.implicitHeight + 24
                radius: R.Theme.designRadius(8, 8)
                color: R.Theme.surface
                border.width: 1
                border.color: R.Theme.outlineVariant
                Column {
                    id: col
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                    spacing: 8
                    Text { text: "Power"; color: R.Theme.onSurface; font.pixelSize: 16; font.family: R.Theme.fontPrimary; font.bold: true }
                    Repeater {
                        model: root.actions
                        delegate: Style.StyleRect {
                            required property var modelData
                            width: col.width
                            height: 34
                            radius: R.Theme.designRadius(6, 6)
                            color: m.containsMouse ? Qt.rgba(R.Theme.primary.r, R.Theme.primary.g, R.Theme.primary.b, 0.16) : R.Theme.surfaceContainer
                            border.width: 1
                            border.color: m.containsMouse ? R.Theme.primary : R.Theme.outlineVariant
                            Text { anchors.centerIn: parent; text: modelData.label; color: R.Theme.onSurface; font.pixelSize: 13; font.family: R.Theme.fontPrimary }
                            MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: { root.hide(); R.SessionActions.run(modelData.action); } }
                        }
                    }
                }
            }
        }
    }
}
