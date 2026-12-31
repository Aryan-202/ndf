pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Linux-native network status service backed by nmcli (no hardcoded interfaces).
QtObject {
    id: root

    property bool available: false
    property bool wifiEnabled: false
    property bool connected: false
    property bool isEthernet: false
    property string interfaceName: ""
    property string ssid: ""
    property int strength: 0           // 0..100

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
        radioProc.running = true;
        activeDevProc.running = true;
        wifiProc.running = true;
    }

    function toggleWifi() {
        if (!available)
            return;
        const next = !wifiEnabled;
        Quickshell.execDetached(["nmcli", "radio", "wifi", next ? "on" : "off"]);
        wifiEnabled = next;
        if (!next && !isEthernet) {
            connected = false;
            ssid = "";
            strength = 0;
        }
        stateNotification(next ? "Wi-Fi Enabled" : "Wi-Fi Disabled", next ? "Scanning networks…" : "Disconnected", next);
        delayedRefresh.restart();
    }

    property Timer delayedRefresh: Timer {
        interval: 1200
        repeat: false
        onTriggered: root.refresh()
    }

    property Process probeProc: Process {
        command: ["sh", "-c", "command -v nmcli >/dev/null 2>&1 && echo ok || echo none"]
        stdout: StdioCollector {
            onStreamFinished: {
                root._probeDone = true;
                root.available = (text.trim() === "ok");
                if (root.available)
                    root.refresh();
            }
        }
    }

    property Process radioProc: Process {
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: {
                const val = text.trim().toLowerCase();
                const nextEnabled = (val === "enabled");
                if (root._initialized && nextEnabled !== root.wifiEnabled)
                    root.stateNotification(nextEnabled ? "Wi-Fi Enabled" : "Wi-Fi Disabled", nextEnabled ? "Ready to connect" : "Radio turned off", nextEnabled);
                root.wifiEnabled = nextEnabled;
                root._initialized = true;
            }
        }
    }

    property Process activeDevProc: Process {
        command: ["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "dev"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n");
                let ethFound = false;
                let wifiFound = false;
                let iface = "";
                let conn = "";
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (!line)
                        continue;
                    const parts = line.split(":");
                    if (parts.length < 4)
                        continue;
                    const dev = parts[0];
                    const type = parts[1];
                    const state = parts[2];
                    const name = parts.slice(3).join(":");
                    if (state === "connected") {
                        if (type === "ethernet" && !ethFound) {
                            ethFound = true;
                            iface = dev;
                            conn = name;
                        } else if (type === "wifi" && !wifiFound) {
                            wifiFound = true;
                            if (!ethFound) {
                                iface = dev;
                                conn = name;
                            }
                        }
                    }
                }
                root.isEthernet = ethFound && !wifiFound;
                root.connected = ethFound || wifiFound;
                root.interfaceName = iface;
                if (root.isEthernet) {
                    root.ssid = conn || "Ethernet";
                    root.strength = 100;
                } else if (!wifiFound) {
                    root.ssid = "";
                    root.strength = 0;
                }
            }
        }
    }

    property Process wifiProc: Process {
        command: ["nmcli", "-t", "-f", "ACTIVE,SIGNAL,SSID", "dev", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (line.indexOf("yes:") === 0) {
                        const rest = line.slice(4);
                        const sep = rest.indexOf(":");
                        if (sep !== -1) {
                            const sig = parseInt(rest.slice(0, sep), 10);
                            const name = rest.slice(sep + 1).replace(/\\:/g, ":");
                            root.strength = isNaN(sig) ? 0 : sig;
                            root.ssid = name;
                            root.connected = true;
                            root.isEthernet = false;
                            return;
                        }
                    }
                }
            }
        }
    }

    property Timer pollTimer: Timer {
        interval: 5000
        repeat: true
        running: root.available
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
