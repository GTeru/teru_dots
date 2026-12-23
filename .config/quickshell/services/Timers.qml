pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// The bar's countdown timers, any number at once: modules/bar/TimerButton.qml
// and modules/popups/TimerPopup.qml. Each counts towards a wall-clock end time,
// so time spent suspended counts too. Saved in $XDG_RUNTIME_DIR (tmpfs), so
// they survive `qs` restarts but not a reboot. A timer that ends sends a
// critical notification (which stays up, even in do-not-disturb) and plays a
// sound, then is removed, or starts its next round if it repeats.
//
// A timer is { id, name, duration, total, endsAt, left, repeat }, times in ms:
// `duration` is the length it was set to (restart, repeat), `total` the length
// of the current round including adjustments (progress bar), `endsAt` the epoch
// end time while running (else 0), `left` the time left while paused (else 0).
Singleton {
    id: root

    readonly property var list: adapter.timers   // in creation order
    readonly property bool anyRunning: list.some(t => t.endsAt > 0)
    // The one the bar shows: the running timer that ends first, else the oldest.
    readonly property var next: list.filter(t => t.endsAt > 0).sort((a, b) => a.endsAt - b.endsAt)[0]
        ?? list[0] ?? null

    property real now: Date.now()

    function get(id) {
        return list.find(t => t.id === id) ?? null;
    }

    function remainingOf(t) {
        if (!t)
            return 0;
        return t.endsAt > 0 ? Math.max(0, t.endsAt - now) : t.left;
    }

    function add(ms, name, repeat) {
        if (!(ms > 0))
            return;
        now = Date.now();
        const id = list.reduce((max, t) => Math.max(max, t.id), 0) + 1;
        adapter.timers = list.concat([{
            id: id,
            name: (name ?? "").trim(),
            duration: ms,
            total: ms,
            endsAt: now + ms,
            left: 0,
            repeat: repeat === true
        }]);
    }

    function update(id, changes) {
        adapter.timers = list.map(t => t.id === id ? Object.assign({}, t, changes) : t);
    }

    function pause(id) {
        const t = get(id);
        if (!t || t.endsAt === 0)
            return;
        now = Date.now();
        update(id, { left: remainingOf(t), endsAt: 0 });
    }

    function resume(id) {
        const t = get(id);
        if (!t || t.endsAt > 0)
            return;
        now = Date.now();
        update(id, { endsAt: now + t.left, left: 0 });
    }

    // Add (or, negative, take away) time from the current round. Ignored if
    // that would leave nothing.
    function adjust(id, delta) {
        const t = get(id);
        now = Date.now();
        const left = remainingOf(t) + delta;
        if (!t || left <= 0)
            return;
        update(id, {
            total: t.total + delta,
            endsAt: t.endsAt > 0 ? now + left : 0,
            left: t.endsAt > 0 ? 0 : left
        });
    }

    // Start over with the length it was set to.
    function restart(id) {
        const t = get(id);
        if (!t)
            return;
        now = Date.now();
        update(id, { total: t.duration, endsAt: now + t.duration, left: 0 });
    }

    function rename(id, name) {
        update(id, { name: name.trim() });
    }

    function remove(id) {
        adapter.timers = list.filter(t => t.id !== id);
    }

    // "4:05", "1:00:00". Rounds up, so a 5 minute timer starts at 5:00 and
    // ends as 0:00 is reached.
    function format(ms) {
        const total = Math.ceil(ms / 1000);
        const h = Math.floor(total / 3600);
        const m = Math.floor(total / 60) % 60;
        const s = String(total % 60).padStart(2, "0");
        return h ? `${h}:${String(m).padStart(2, "0")}:${s}` : `${m}:${s}`;
    }

    function notify(t) {
        const up = `${format(t.total)} is up${t.repeat ? ", repeating" : ""}`;
        const summary = t.name || "Timer done";
        const body = t.name ? `Timer done: ${up}` : up;
        // "--": a name starting with "-" is not an option.
        Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "Timer", "--", summary, body]);
    }

    function finishEnded() {
        const ended = t => t.endsAt > 0 && t.endsAt <= now;
        const done = list.filter(ended);
        if (done.length === 0)
            return;
        // Repeating timers keep their rhythm: the next end that's still ahead.
        adapter.timers = list.filter(t => !ended(t) || t.repeat).map(t => {
            if (!ended(t))
                return t;
            const rounds = Math.floor((now - t.endsAt) / t.duration) + 1;
            return Object.assign({}, t, { total: t.duration, endsAt: t.endsAt + rounds * t.duration });
        });
        done.forEach(notify);
        Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"]);
    }

    Timer {
        interval: 200
        repeat: true
        triggeredOnStart: true
        running: root.anyRunning
        onTriggered: {
            root.now = Date.now();
            root.finishEnded();
        }
    }

    FileView {
        path: `${Quickshell.env("XDG_RUNTIME_DIR")}/quickshell-timers.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter
            property var timers: []
        }
    }
}
