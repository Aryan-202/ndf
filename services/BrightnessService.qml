pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Linux-native backlight service backed by brightnessctl (gracefully no-ops on desktops).
QtObject {
    id: root

    property bool available: false
    property real brightness: 1.0      // 0.0 .. 1.0
    readonly property int brightnessPercent: Math.round(brightness * 100)

    property bool _probeDone: false
    property bool _initialized: false

    signal osdChanged(real value)

    function refresh() {
        if (!_probeDone) {
            probeProc.running = true;
            return;
        }
        if (available)
            readProc.running = true;
    }

    function setBrightness(nextVal) {
        if (!available)
            return;
        const clamped = Math.max(0.05, Math.min(1.0, nextVal));
        const pct = Math.round(clamped * 100);
        Quickshell.execDetached(["brightnessctl", "set", pct + "%"]);
        const changed = Math.abs(clamped - brightness) >= 0.01;
        brightness = clamped;
        if (_initialized && changed)
            osdChanged(brightness);
    }

    function adjustBrightness(delta) {
        setBrightness(brightness + delta);
    }

    property Process probeProc: Process {
        command: ["sh", "-c", "command -v brightnessctl >/dev/null 2>&1 && brightnessctl -m 2>/dev/null | head -n 1 || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                root._probeDone = true;
                const line = text.trim();
                root.available = line.length > 0 && line.indexOf(",") !== -1;
                if (root.available) {
                    const pctMatch = line.match(/,(\d+)%,/);
                    if (pctMatch)
                        root.brightness = Math.max(0.0, Math.min(1.0, parseInt(pctMatch[1], 10) / 100.0));
                    root._initialized = true;
                }
            }
        }
    }

    property Process readProc: Process {
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.split("\n")[0].trim();
                const pctMatch = line.match(/,(\d+)%,/);
                if (!pctMatch)
                    return;
                const next = Math.max(0.0, Math.min(1.0, parseInt(pctMatch[1], 10) / 100.0));
                const changed = Math.abs(next - root.brightness) >= 0.01;
                root.brightness = next;
                if (root._initialized && changed)
                    root.osdChanged(next);
                root._initialized = true;
            }
        }
    }

    property Timer pollTimer: Timer {
        interval: 3000
        repeat: true
        running: root.available
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
