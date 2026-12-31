pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Linux-native audio service backed by wpctl (PipeWire) with pactl fallback.
QtObject {
    id: root

    property bool available: false
    property real volume: 0.0          // 0.0 .. 1.5 (displayed as 0..150%)
    readonly property int volumePercent: Math.round(volume * 100)
    property bool muted: false

    property bool _initialized: false
    property string _backend: ""       // "wpctl" | "pactl" | ""

    signal osdChanged(real volume, bool muted)

    function _applyState(nextVol, nextMuted) {
        const clamped = Math.max(0.0, Math.min(1.5, nextVol));
        const changed = Math.abs(clamped - volume) >= 0.005 || nextMuted !== muted;
        available = true;
        volume = clamped;
        muted = nextMuted;
        if (_initialized && changed)
            osdChanged(volume, muted);
        _initialized = true;
    }

    function refresh() {
        if (!_probeDone) {
            probeProc.running = true;
            return;
        }
        if (_backend === "wpctl")
            wpctlReadProc.running = true;
        else if (_backend === "pactl")
            pactlReadProc.running = true;
    }

    function setVolume(nextVol) {
        const clamped = Math.max(0.0, Math.min(1.0, nextVol));
        const pct = Math.round(clamped * 100);
        if (_backend === "wpctl")
            Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", pct + "%"]);
        else if (_backend === "pactl")
            Quickshell.execDetached(["pactl", "set-sink-volume", "@DEFAULT_SINK@", pct + "%"]);
        else
            return;
        _applyState(clamped, muted);
    }

    function adjustVolume(delta) {
        setVolume(volume + delta);
    }

    function toggleMute() {
        if (_backend === "wpctl")
            Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
        else if (_backend === "pactl")
            Quickshell.execDetached(["pactl", "set-sink-mute", "@DEFAULT_SINK@", "toggle"]);
        else
            return;
        _applyState(volume, !muted);
    }

    property bool _probeDone: false

    property Process probeProc: Process {
        command: ["sh", "-c", "command -v wpctl >/dev/null 2>&1 && echo wpctl || (command -v pactl >/dev/null 2>&1 && echo pactl || echo none)"]
        stdout: StdioCollector {
            onStreamFinished: {
                const detected = text.trim();
                root._probeDone = true;
                if (detected === "wpctl" || detected === "pactl") {
                    root._backend = detected;
                    root.refresh();
                } else {
                    root._backend = "";
                    root.available = false;
                }
            }
        }
    }

    property Process wpctlReadProc: Process {
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                // Format: "Volume: 0.45" or "Volume: 0.45 [MUTED]"
                const line = text.trim();
                const match = line.match(/Volume:\s*([0-9.]+)/);
                if (!match)
                    return;
                const val = parseFloat(match[1]);
                const isMuted = line.indexOf("MUTED") !== -1;
                root._applyState(isNaN(val) ? 0.0 : val, isMuted);
            }
        }
    }

    property Process pactlReadProc: Process {
        command: ["sh", "-c", "pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null; pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = text;
                const volMatch = out.match(/(\d+)%/);
                if (!volMatch)
                    return;
                const val = parseInt(volMatch[1], 10) / 100.0;
                const isMuted = /Mute:\s*yes/i.test(out);
                root._applyState(val, isMuted);
            }
        }
    }

    property Timer pollTimer: Timer {
        interval: 2000
        repeat: true
        running: root.available
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
