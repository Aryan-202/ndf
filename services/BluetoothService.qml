pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Linux-native Bluetooth status service backed by bluetoothctl.
QtObject {
    id: root

    property bool available: false
    property bool enabled: false
    property bool connected: false
    property int connectedCount: 0
    property string connectedName: ""

    property bool _probeDone: false
    property bool _initialized: false

    signal stateNotification(string title, string subtitle, bool enabled)

    function refresh() {
        if (!_probeDone) {
            probeProc.running = true;
            return;
        }
        if (!available)
            return;
        showProc.running = true;
        devicesProc.running = true;
    }

    function toggle() {
        if (!available)
            return;
        const next = !enabled;
        Quickshell.execDetached(["bluetoothctl", "power", next ? "on" : "off"]);
        enabled = next;
        if (!next) {
            connected = false;
            connectedCount = 0;
            connectedName = "";
        }
        stateNotification(next ? "Bluetooth On" : "Bluetooth Off", next ? "Ready to pair" : "Adapter powered off", next);
        delayedRefresh.restart();
    }

    property Timer delayedRefresh: Timer {
        interval: 1200
        repeat: false
        onTriggered: root.refresh()
    }

    property Process probeProc: Process {
        command: ["sh", "-c", "command -v bluetoothctl >/dev/null 2>&1 && echo ok || echo none"]
        stdout: StdioCollector {
            onStreamFinished: {
                root._probeDone = true;
                root.available = (text.trim() === "ok");
                if (root.available)
                    root.refresh();
            }
        }
    }

    property Process showProc: Process {
        command: ["bluetoothctl", "show"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.indexOf("No default controller") !== -1 || text.trim().length === 0) {
                    root.available = false;
                    root.enabled = false;
                    root.connected = false;
                    return;
                }
                const powered = /Powered:\s*yes/i.test(text);
                if (root._initialized && powered !== root.enabled)
                    root.stateNotification(powered ? "Bluetooth On" : "Bluetooth Off", powered ? "Adapter active" : "Adapter powered off", powered);
                root.enabled = powered;
                root._initialized = true;
            }
        }
    }

    property Process devicesProc: Process {
        command: ["bluetoothctl", "devices", "Connected"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n").filter(function(l) { return l.indexOf("Device ") === 0; });
                const prevCount = root.connectedCount;
                root.connectedCount = lines.length;
                root.connected = lines.length > 0;
                if (lines.length > 0) {
                    const parts = lines[0].trim().split(" ");
                    root.connectedName = parts.slice(2).join(" ");
                    if (root._initialized && prevCount === 0)
                        root.stateNotification("Bluetooth Connected", root.connectedName, true);
                } else {
                    if (root._initialized && prevCount > 0)
                        root.stateNotification("Bluetooth Disconnected", root.connectedName || "Device disconnected", root.enabled);
                    root.connectedName = "";
                }
            }
        }
    }

    property Timer pollTimer: Timer {
        interval: 6000
        repeat: true
        running: root.available
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
