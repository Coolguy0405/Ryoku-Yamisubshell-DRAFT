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
    function hide() { shown = false; query = ""; }
    function toggle(mon) { if (shown) hide(); else show(mon); }
    function stateDump() { return JSON.stringify({shown: shown, monitor: monitor}); }

    property string query: ""
    readonly property var apps: {
        const q = query.toLowerCase().trim();
        const list = (DesktopEntries.applications ? DesktopEntries.applications.values : []).filter(a => !a.noDisplay);
        const filtered = q ? list.filter(a => (a.name || "").toLowerCase().indexOf(q) !== -1 || (a.genericName || "").toLowerCase().indexOf(q) !== -1) : list;
        filtered.sort((a,b) => (a.name||"").localeCompare(b.name||""));
        return filtered.slice(0, 8);
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            visible: root.shown && (root.monitor === "" || root.monitor === modelData.name)
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ryoku-yami-launcher"
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            MouseArea { anchors.fill: parent; onClicked: root.hide() }

            Style.StyleRect {
                id: card
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.max(60, parent.height * 0.18)
                width: Math.min(560, parent.width - 40)
                height: col.implicitHeight + 24
                radius: R.Theme.designRadius(8, 8)
                color: R.Theme.surface
                border.width: 1
                border.color: R.Theme.outlineVariant

                Column {
                    id: col
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                    spacing: 8

                    Rectangle {
                        width: parent.width
                        height: 34
                        radius: R.Theme.designRadius(6, 6)
                        color: R.Theme.surfaceContainer
                        border.width: 1
                        border.color: searchInput.activeFocus ? R.Theme.primary : R.Theme.outlineVariant
                        TextInput {
                            id: searchInput
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            color: R.Theme.onSurface
                            selectionColor: R.Theme.primary
                            selectedTextColor: R.Theme.onPrimary
                            font.pixelSize: 13
                            font.family: R.Theme.fontPrimary
                            text: root.query
                            onTextChanged: if (text !== root.query) root.query = text
                            Keys.onEscapePressed: root.hide()
                            Keys.onReturnPressed: if (root.apps.length > 0) { R.AppLaunch.run(root.apps[0]); root.hide(); }
                        }
                        Text {
                            anchors.fill: searchInput
                            verticalAlignment: Text.AlignVCenter
                            visible: !searchInput.text.length
                            text: "Search applications..."
                            color: R.Theme.onSurfaceVariant
                            font: searchInput.font
                        }
                    }

                    Repeater {
                        model: root.apps
                        delegate: Style.StyleRect {
                            required property var modelData
                            required property int index
                            width: col.width
                            height: 34
                            radius: R.Theme.designRadius(6, 6)
                            color: rowMouse.containsMouse ? Qt.rgba(R.Theme.primary.r, R.Theme.primary.g, R.Theme.primary.b, 0.16) : "transparent"
                            border.width: rowMouse.containsMouse ? 1 : 0
                            border.color: R.Theme.primary
                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 10
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.name || ""
                                    color: R.Theme.onSurface
                                    font.pixelSize: 13
                                    font.family: R.Theme.fontPrimary
                                    elide: Text.ElideRight
                                    width: parent.width - 10
                                }
                            }
                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: { R.AppLaunch.run(modelData); root.hide(); }
                            }
                        }
                    }

                    Text {
                        visible: root.apps.length === 0
                        text: "No applications match."
                        color: R.Theme.onSurfaceVariant
                        font.pixelSize: 12
                        font.family: R.Theme.fontPrimary
                    }
                }
            }

            onVisibleChanged: if (visible) { root.query = ""; searchInput.forceActiveFocus(); }
        }
    }
}
