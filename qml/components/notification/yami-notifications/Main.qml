import QtQuick
import QtQuick.Layouts
import shell.services as R
import shell.barkit as Style

Item {
    id: root
    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    implicitWidth: 360
    implicitHeight: Math.max(72, body.implicitHeight + 20)

    Style.StyleRect {
        anchors.fill: parent
        radius: R.Theme.designRadius(8, 8)
        color: R.Theme.surface
        border.width: 1
        border.color: R.Theme.outlineVariant

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 1
            height: 3
            radius: 2
            color: Qt.rgba(R.Theme.primary.r, R.Theme.primary.g, R.Theme.primary.b, 0.15)
            Rectangle {
                height: parent.height
                radius: 2
                color: R.Theme.primary
                width: parent.width * progressAnim.progress
            }
        }

        Column {
            id: body
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
            spacing: 4
            Text {
                width: parent.width
                text: root.notification ? (root.notification.appName || "Notification") : "Notification"
                color: R.Theme.onSurfaceVariant
                font.pixelSize: 10
                font.family: R.Theme.fontPrimary
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: root.notification ? (root.notification.summary || "") : ""
                visible: text.length > 0
                color: R.Theme.onSurface
                font.pixelSize: 13
                font.family: R.Theme.fontPrimary
                font.bold: true
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: root.notification ? (root.notification.body || "") : ""
                visible: text.length > 0
                color: R.Theme.onSurfaceVariant
                font.pixelSize: 12
                font.family: R.Theme.fontPrimary
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }
        }
    }

    QtObject {
        id: progressAnim
        property real progress: 1
    }
    NumberAnimation {
        target: progressAnim
        property: "progress"
        from: 1; to: 0
        duration: Math.max(1, root.lifespanMs)
        running: root.lifespanMs > 0 && root.visible
    }
}
