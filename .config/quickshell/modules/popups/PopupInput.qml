import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.common

// One-line text field for popups, with a placeholder. Enter emits `accepted`.
// Focus and key navigation go through `input`.
Rectangle {
    id: root
    property alias input: field
    property alias text: field.text
    property string placeholder: ""

    signal accepted()

    Layout.fillWidth: true
    implicitHeight: 28
    radius: 6
    color: Theme.popupHover
    border { width: 1; color: field.activeFocus ? Theme.accent : "transparent" }

    TextInput {
        id: field
        anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.text
        selectionColor: Theme.accentDim
        font.pixelSize: Theme.fontSize
        clip: true
        onAccepted: root.accepted()

        BarText {
            anchors.verticalCenter: parent.verticalCenter
            visible: field.text === ""
            text: root.placeholder
            color: Theme.textMuted
            font.bold: false
        }
    }
}
