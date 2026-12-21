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
    function show(mon) { monitor = mon || Quickshell.screens[0]?.name || ""; shown = true; R.Clipboard.wake(); }
    function hide() { shown = false; }
    function toggle(mon) { if (shown) hide(); else show(mon); }
    function stateDump() { return JSON.stringify({shown: shown, monitor: monitor, count: (R.Clipboard.entries||[]).length}); }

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
            WlrLayershell.namespace: "ryoku-yami-clipboard"
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            MouseArea { anchors.fill: parent; onClicked: root.hide() }
            Style.StyleRect {
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.max(60, parent.height * 0.16)
                width: Math.min(620, parent.width - 40)
                height: Math.min(parent.height - 120, col.implicitHeight + 24)
                radius: R.Theme.designRadius(8, 8)
                color: R.Theme.surface
                border.width: 1
                border.color: R.Theme.outlineVariant

                Column {
                    id: col
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                    spacing: 8
                    Text { text: "Clipboard"; color: R.Theme.onSurface; font.pixelSize: 16; font.family: R.Theme.fontPrimary; font.bold: true }
                    Flickable {
                        width: parent.width
                        height: Math.min(420, contentHeight)
                        contentHeight: listCol.implicitHeight
                        clip: true
                        Column {
                            id: listCol
                            width: parent.width
                            spacing: 6
                            Repeater {
                                model: (R.Clipboard.entries || []).slice(0, 20)
                                delegate: Style.StyleRect {
                                    required property var modelData
                                    width: listCol.width
                                    height: 36
                                    radius: R.Theme.designRadius(6, 6)
                                    color: mm.containsMouse ? Qt.rgba(R.Theme.primary.r, R.Theme.primary.g, R.Theme.primary.b, 0.14) : R.Theme.surfaceContainer
                                    border.width: 1
                                    border.color: R.Theme.outlineVariant
                                    Text {
                                        anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                        verticalAlignment: Text.AlignVCenter
                                        elide: Text.ElideRight
                                        text: String(modelData.preview || modelData.text || "(image)")
                                        color: R.Theme.onSurface
                                        font.pixelSize: 12
                                        font.family: R.Theme.fontPrimary
                                    }
                                    MouseArea { id: mm; anchors.fill: parent; hoverEnabled: true; onClicked: { R.Clipboard.copy(modelData.id); root.hide(); } }
                                }
                            }
                            Text {
                                visible: !(R.Clipboard.entries || []).length
                                text: "Clipboard history is empty."
                                color: R.Theme.onSurfaceVariant
                                font.pixelSize: 12
                                font.family: R.Theme.fontPrimary
                            }
                        }
                    }
                }
            }
        }
    }
}
