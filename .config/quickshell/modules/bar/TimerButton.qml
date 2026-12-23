import QtQuick
import qs.config
import qs.services
import qs.modules.popups

// Countdown timers and stopwatch. Shows the timer that ends next ("+N" for the
// others), else the stopwatch, else just an icon. Click: timer popup. Also
// opened by the "Timer" launcher entry (.local/share/applications/timer.desktop),
// so it must stay visible.
BarButton {
    id: root
    popupId: "timer"

    readonly property var timer: Timers.next
    readonly property bool running: timer ? timer.endsAt > 0 : Stopwatch.running
    readonly property int others: Math.max(0, Timers.list.length - 1)

    icon: timer ? (running ? Icons.timerOutline : Icons.pause)
        : Stopwatch.active ? (running ? Icons.timer : Icons.pause)
        : Icons.timerOutline
    label: timer ? Timers.format(Timers.remainingOf(timer)) + (others > 0 ? ` +${others}` : "")
        : Stopwatch.active ? Stopwatch.format(Stopwatch.elapsed)
        : ""
    labelColor: running ? Theme.accent : Theme.text

    TimerPopup {
        anchorItem: root
        popupId: root.popupId
        monitorName: root.monitorName
    }
}
