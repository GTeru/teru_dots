pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// The bar's stopwatch (modules/popups/TimerPopup.qml). Wall-clock based and
// saved in $XDG_RUNTIME_DIR like services/Timers.qml.
Singleton {
    id: root

    readonly property bool running: adapter.startedAt > 0
    readonly property bool active: running || adapter.before > 0
    readonly property real elapsed: adapter.before + (running ? Math.max(0, now - adapter.startedAt) : 0)

    property real now: Date.now()

    function start() {
        if (running)
            return;
        now = Date.now();
        adapter.startedAt = now;
    }

    function pause() {
        if (!running)
            return;
        now = Date.now();
        const total = elapsed;
        adapter.startedAt = 0;
        adapter.before = total;
    }

    function reset() {
        adapter.startedAt = 0;
        adapter.before = 0;
    }

    // "4:05", "1:00:00", or with tenths "4:05.3". Rounds down, unlike a countdown.
    function format(ms, tenths) {
        const total = Math.floor(ms / 1000);
        const h = Math.floor(total / 3600);
        const m = Math.floor(total / 60) % 60;
        const s = String(total % 60).padStart(2, "0");
        const out = h ? `${h}:${String(m).padStart(2, "0")}:${s}` : `${m}:${s}`;
        return tenths ? `${out}.${Math.floor(ms / 100) % 10}` : out;
    }

    Timer {
        interval: 100
        repeat: true
        triggeredOnStart: true
        running: root.running
        onTriggered: root.now = Date.now()
    }

    FileView {
        path: `${Quickshell.env("XDG_RUNTIME_DIR")}/quickshell-stopwatch.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter
            property real startedAt: 0   // epoch ms while running, else 0
            property real before: 0      // ms counted in earlier runs
        }
    }
}
