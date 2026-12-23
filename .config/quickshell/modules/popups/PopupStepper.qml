import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.common

// Number picker for popups: − value + in 0..max, wrapping at both ends. The
// wheel steps it too.
Rectangle {
    id: root
    property int value: 0
    property int max: 59
    property string unit: ""

    function step(delta) {
        value = (value + delta + max + 1) % (max + 1);
    }

    Layout.fillWidth: true
    implicitHeight: 28
    radius: 6
    color: "transparent"
    border { width: 1; color: Theme.popupBorder }

    // Touchpads send many small deltas: step once per wheel notch (120).
    property int wheelRest: 0
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: wheel => {
            root.wheelRest += wheel.angleDelta.y;
            const steps = Math.trunc(root.wheelRest / 120);
            root.wheelRest -= steps * 120;
            if (steps !== 0)
                root.step(steps);
            wheel.accepted = true;
        }
    }

    BarText {
        anchors.centerIn: parent
        text: `${String(root.value).padStart(2, "0")} ${root.unit}`
    }

    Rectangle {
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 2 }
        width: 24
        radius: 5
        color: minus.containsMouse ? Theme.popupHover : "transparent"

        IconText {
            anchors.centerIn: parent
            text: Icons.minus
            font.pixelSize: Theme.fontSize
        }
        MouseArea {
            id: minus
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.step(-1)
        }
    }

    Rectangle {
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom; margins: 2 }
        width: 24
        radius: 5
        color: plus.containsMouse ? Theme.popupHover : "transparent"

        IconText {
            anchors.centerIn: parent
            text: Icons.plus
            font.pixelSize: Theme.fontSize
        }
        MouseArea {
            id: plus
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.step(1)
        }
    }
}
