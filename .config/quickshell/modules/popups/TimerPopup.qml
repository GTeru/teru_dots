import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.modules.common

// Countdown timers (services/Timers.qml) and the stopwatch (services/Stopwatch.qml),
// in two tabs. Timers tab: a TimerCard per timer, then the new-timer form: name
// (focused on open; Enter starts the steppers' length), presets, h/m/s
// steppers, Repeat and Start.
PopupPanel {
    id: root

    property string tab: "timers"   // or "stopwatch"
    property bool repeat: false     // applies to the next timer started

    readonly property var presets: [1, 5, 10, 15, 25, 45]   // minutes
    readonly property real stepped: (hours.value * 3600 + minutes.value * 60 + seconds.value) * 1000

    function focusName() {
        if (shouldShow && tab === "timers")
            nameField.input.forceActiveFocus();
    }

    function start(ms) {
        if (!(ms > 0))
            return;
        Timers.add(ms, nameField.text, repeat);
        nameField.text = "";
        repeat = false;
        cards.positionViewAtEnd();
    }

    // Deferred: PopupPanel focuses its background while showing the window.
    onShouldShowChanged: {
        if (!shouldShow)
            return;
        tab = Timers.list.length === 0 && Stopwatch.active ? "stopwatch" : "timers";
        nameField.text = "";
        repeat = false;
        Qt.callLater(focusName);
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        PopupChip {
            Layout.fillWidth: true
            text: "Timers"
            active: root.tab === "timers"
            onClicked: { root.tab = "timers"; root.focusName(); }
        }
        PopupChip {
            Layout.fillWidth: true
            text: "Stopwatch"
            active: root.tab === "stopwatch"
            onClicked: root.tab = "stopwatch"
        }
    }

    // ======================= Timers =======================

    // Keyed by id (ScriptModel), so a card survives changes to its timer.
    ListView {
        id: cards
        visible: root.tab === "timers" && count > 0
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 260)
        clip: true
        spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: Timers.list.map(t => t.id) }

        delegate: TimerCard {
            required property int modelData
            timerId: modelData
            width: ListView.view.width
        }
    }

    PopupDivider { visible: cards.visible }

    PopupInput {
        id: nameField
        visible: root.tab === "timers"
        placeholder: "Name (optional)"
        onAccepted: root.start(root.stepped)
    }

    GridLayout {
        visible: root.tab === "timers"
        Layout.fillWidth: true
        columns: 3
        columnSpacing: 6
        rowSpacing: 6
        uniformCellWidths: true

        Repeater {
            model: root.presets

            PopupChip {
                required property int modelData
                Layout.fillWidth: true
                text: `${modelData} min`
                onClicked: root.start(modelData * 60000)
            }
        }
    }

    RowLayout {
        visible: root.tab === "timers"
        Layout.fillWidth: true
        spacing: 6
        uniformCellSizes: true

        PopupStepper { id: hours; unit: "h"; max: 23 }
        PopupStepper { id: minutes; unit: "m"; value: 5 }
        PopupStepper { id: seconds; unit: "s" }
    }

    RowLayout {
        visible: root.tab === "timers"
        Layout.fillWidth: true
        spacing: 6

        PopupChip {
            icon: Icons.repeat
            text: "Repeat"
            active: root.repeat
            onClicked: root.repeat = !root.repeat
        }
        PopupChip {
            Layout.fillWidth: true
            icon: Icons.play
            text: `Start ${Timers.format(root.stepped)}`
            enabled: root.stepped > 0
            onClicked: root.start(root.stepped)
        }
    }

    // ======================= Stopwatch =======================

    BarText {
        visible: root.tab === "stopwatch"
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: Stopwatch.format(Stopwatch.elapsed, true)
        color: Stopwatch.running ? Theme.accent : Theme.textMuted
        font.pixelSize: 36
    }

    RowLayout {
        visible: root.tab === "stopwatch"
        Layout.fillWidth: true
        spacing: 6
        uniformCellSizes: true

        PopupChip {
            Layout.fillWidth: true
            icon: Stopwatch.running ? Icons.pause : Icons.play
            text: Stopwatch.running ? "Pause" : Stopwatch.active ? "Resume" : "Start"
            onClicked: Stopwatch.running ? Stopwatch.pause() : Stopwatch.start()
        }
        PopupChip {
            Layout.fillWidth: true
            icon: Icons.restart
            text: "Reset"
            enabled: Stopwatch.active
            onClicked: Stopwatch.reset()
        }
    }
}
