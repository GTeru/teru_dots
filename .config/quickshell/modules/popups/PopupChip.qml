import QtQuick
import qs.config
import qs.modules.common

// Small outlined text button for popups, filled while `active` (a selected tab
// or an option that's on). `icon` is a glyph from config/Icons.qml.
Rectangle {
    id: root
    property string text: ""
    property string icon: ""
    property bool active: false
    readonly property color contentColor: active ? Theme.onAccent : Theme.text

    signal clicked()

    implicitWidth: content.implicitWidth + 16
    implicitHeight: 28
    radius: 6
    color: active ? Theme.accent : mouse.containsMouse && enabled ? Theme.popupHover : "transparent"
    border { width: 1; color: active ? Theme.accent : Theme.popupBorder }
    opacity: enabled ? 1 : 0.4

    Behavior on color { ColorAnimation { duration: Theme.animDuration } }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 4

        IconText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            text: root.icon
            color: root.contentColor
            font.pixelSize: Theme.fontSize
        }
        BarText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.text !== ""
            text: root.text
            color: root.contentColor
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.clicked()
    }
}
