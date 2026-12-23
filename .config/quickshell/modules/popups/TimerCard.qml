import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.modules.common

// One running or paused timer in TimerPopup: name (click to rename; Enter
// saves, Escape cancels), end time, time left, restart / pause / delete,
// progress and −/+ time.
Rectangle {
    id: root
    required property int timerId

    readonly property var timer: Timers.get(timerId)
    readonly property bool running: (timer?.endsAt ?? 0) > 0
    readonly property real remaining: Timers.remainingOf(timer)
    property bool renaming: false

    function startRename() {
        nameInput.text = timer?.name ?? "";
        renaming = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    implicitHeight: column.implicitHeight + 12
    radius: 8
    color: "transparent"
    border { width: 1; color: Theme.popupBorder }

    ColumnLayout {
        id: column
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 6; leftMargin: 8; rightMargin: 8 }
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Item {
                Layout.fillWidth: true
                implicitHeight: 18

                BarText {
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                    visible: !root.renaming
                    elide: Text.ElideRight
                    text: root.timer?.name || "Unnamed"
                    color: root.timer?.name ? Theme.text : Theme.textMuted
                }
                MouseArea {
                    anchors.fill: parent
                    visible: !root.renaming
                    cursorShape: Qt.IBeamCursor
                    onClicked: root.startRename()
                }
                TextInput {
                    id: nameInput
                    anchors.fill: parent
                    visible: root.renaming
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.accent
                    selectionColor: Theme.accentDim
                    font.pixelSize: Theme.fontSize
                    clip: true
                    onAccepted: {
                        Timers.rename(root.timerId, text);
                        root.renaming = false;
                    }
                    onActiveFocusChanged: if (!activeFocus) root.renaming = false
                    // Cancel the rename instead of closing the popup.
                    Keys.onEscapePressed: event => { root.renaming = false; event.accepted = true; }
                }
            }

            IconText {
                visible: root.timer?.repeat ?? false
                text: Icons.repeat
                color: Theme.textMuted
                font.pixelSize: Theme.fontSize
            }
            BarText {
                text: root.running ? `ends ${Qt.formatDateTime(new Date(root.timer.endsAt), "HH:mm")}` : "paused"
                color: Theme.textMuted
                font { pixelSize: 11; bold: false }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 2

            BarText {
                Layout.fillWidth: true
                text: Timers.format(root.remaining)
                color: root.running ? Theme.accent : Theme.textMuted
                font.pixelSize: 24
            }
            PopupButton {
                implicitWidth: 28
                implicitHeight: 28
                icon: Icons.restart
                onClicked: Timers.restart(root.timerId)
            }
            PopupButton {
                implicitWidth: 28
                implicitHeight: 28
                icon: root.running ? Icons.pause : Icons.play
                onClicked: root.running ? Timers.pause(root.timerId) : Timers.resume(root.timerId)
            }
            PopupButton {
                implicitWidth: 28
                implicitHeight: 28
                icon: Icons.close
                onClicked: Timers.remove(root.timerId)
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 4
            radius: 2
            color: Theme.popupBorder

            Rectangle {
                height: parent.height
                radius: parent.radius
                width: root.timer ? parent.width * Math.min(1, root.remaining / root.timer.total) : 0
                color: Theme.accent
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 2
            spacing: 4

            Repeater {
                model: [-5, -1, 1, 5]   // minutes

                PopupChip {
                    required property int modelData
                    Layout.fillWidth: true
                    implicitHeight: 22
                    text: `${modelData > 0 ? "+" : "−"}${Math.abs(modelData)}m`
                    enabled: root.remaining + modelData * 60000 > 0
                    onClicked: Timers.adjust(root.timerId, modelData * 60000)
                }
            }
        }
    }
}
