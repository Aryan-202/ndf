pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Linux-native telemetry, process/service, disk, cache, and keybind service.
// Core metrics run via a single lightweight /proc + /sys pass every 2s;
// heavier queries (processes, services, disks, keybinds) run only on demand.
QtObject {
    id: root

    readonly property string _telemetryScript: {
        const u = Qt.resolvedUrl("../scripts/telemetry.sh").toString();
        return u.indexOf("file://") === 0 ? decodeURIComponent(u.slice(7)) : u;
    }

    // Live core metrics
    property real cpuUsage: 0.0          // 0..100
    property real gpuUsage: -1.0         // 0..100, or -1 if unavailable
    property real memUsage: 0.0          // 0..100
    property real memUsedGb: 0.0
    property real memTotalGb: 0.0
    property real diskUsage: 0.0         // 0..100
    property real diskUsedGb: 0.0
    property real diskTotalGb: 0.0
    property int tempCelsius: -1         // -1 if unavailable
    property int uptimeSeconds: 0
    property real netDownBps: 0.0
    property real netUpBps: 0.0
    property string cacheSizeLabel: "…"
    property string weatherText: ""
    property bool hasNix: false

    // Rolling history buffers for sparklines (max 30 samples)
    property int maxSamples: 30
    property var cpuHistory: []
    property var memHistory: []
    property var netDownHistory: []
    property var netUpHistory: []

    // On-demand Dashboard models
    property ListModel processesModel: ListModel {}
    property ListModel servicesModel: ListModel {}
    property ListModel disksModel: ListModel {}
    property ListModel keybindsModel: ListModel {}

    // Internal previous cumulative counters for rate deltas
    property real _prevCpuTotal: 0
    property real _prevCpuIdle: 0
    property real _prevNetRx: 0
    property real _prevNetTx: 0
    property real _prevSampleMs: 0

    signal historyUpdated()

    function _pushSample(arr, value) {
        const next = arr ? arr.slice() : [];
        next.push(value);
        while (next.length > maxSamples)
            next.shift();
        return next;
    }

    function formatBytesPerSec(bps) {
        if (bps >= 1048576)
            return (bps / 1048576).toFixed(1) + " MB/s";
        if (bps >= 1024)
            return (bps / 1024).toFixed(0) + " KB/s";
        return Math.round(bps) + " B/s";
    }

    function formatUptime(sec) {
        if (sec <= 0)
            return "—";
        const d = Math.floor(sec / 86400);
        const h = Math.floor((sec % 86400) / 3600);
        const m = Math.floor((sec % 3600) / 60);
        if (d > 0)
            return d + "d " + h + "h";
        if (h > 0)
            return h + "h " + m + "m";
        return m + "m";
    }

    function refresh() {
        if (!telemetryProc.running)
            telemetryProc.running = true;
    }

    function refreshProcesses() {
        if (!procListProc.running)
            procListProc.running = true;
    }

    function refreshServices() {
        if (!svcListProc.running)
            svcListProc.running = true;
    }

    function refreshDisks() {
        if (!diskListProc.running)
            diskListProc.running = true;
    }

    function refreshCacheSize() {
        if (!cacheProc.running)
            cacheProc.running = true;
    }

    function refreshKeybinds() {
        if (!keybindsProc.running)
            keybindsProc.running = true;
    }

    function refreshWeather() {
        if (!weatherProc.running)
            weatherProc.running = true;
    }

    function controlUserService(unitName, action) {
        if (!unitName || (action !== "restart" && action !== "stop" && action !== "start"))
            return;
        Quickshell.execDetached(["systemctl", "--user", action, unitName]);
        NotificationService.pushSystem("Services", "systemctl " + action, unitName, "normal");
        delayedSvcRefresh.restart();
    }

    function runNixGarbageCollect() {
        if (!hasNix) {
            NotificationService.pushSystem("Storage", "Nix unavailable", "nix-collect-garbage is not installed.", "low");
            return;
        }
        Quickshell.execDetached(["nix-collect-garbage", "-d"]);
        NotificationService.pushSystem("Storage", "Nix GC started", "Cleaning unused store paths in background.", "normal");
    }

    function setNightLight(kelvin) {
        ShellState.nightLightTemp = kelvin;
        ShellState.nightLightEnabled = (kelvin > 0);
        if (kelvin <= 0) {
            Quickshell.execDetached(["sh", "-c", "pkill -x hyprsunset >/dev/null 2>&1; pkill -x wlsunset >/dev/null 2>&1; true"]);
            return;
        }
        Quickshell.execDetached([
            "sh", "-c",
            "pkill -x hyprsunset >/dev/null 2>&1; pkill -x wlsunset >/dev/null 2>&1; " +
            "if command -v hyprsunset >/dev/null 2>&1; then nohup hyprsunset -t " + kelvin + " >/dev/null 2>&1 & " +
            "elif command -v wlsunset >/dev/null 2>&1; then nohup wlsunset -T " + (kelvin + 100) + " -t " + kelvin + " >/dev/null 2>&1 & fi"
        ]);
    }

    function _loadDefaultKeybinds() {
        keybindsModel.clear();
        const defaults = [
            { combo: "Super + Space", action: "Open ndf Command Palette" },
            { combo: "Super + D", action: "Open System Dashboard" },
            { combo: "Super + K", action: "Toggle Keybinds Overlay" },
            { combo: "Super + N", action: "Toggle Notification Center" },
            { combo: "Super + W", action: "Toggle Desktop Glass Widgets" },
            { combo: "Super + Return", action: "Open Terminal" },
            { combo: "Super + Q", action: "Close Focused Window" },
            { combo: "Super + 1–9", action: "Switch Workspace" },
            { combo: "Super + Shift + 1–9", action: "Move Window to Workspace" },
            { combo: "Super + F", action: "Toggle Fullscreen" }
        ];
        for (let i = 0; i < defaults.length; i++)
            keybindsModel.append(defaults[i]);
    }

    property Timer delayedSvcRefresh: Timer {
        interval: 900
        repeat: false
        onTriggered: root.refreshServices()
    }

    property Process nixProbe: Process {
        command: ["sh", "-c", "command -v nix-collect-garbage >/dev/null 2>&1 && echo yes || echo no"]
        stdout: StdioCollector {
            onStreamFinished: root.hasNix = (text.trim() === "yes")
        }
    }

    property Process telemetryProc: Process {
        command: ["sh", root._telemetryScript]
        stdout: StdioCollector {
            onStreamFinished: {
                const nowMs = Date.now();
                const dtSec = root._prevSampleMs > 0 ? Math.max(0.2, (nowMs - root._prevSampleMs) / 1000.0) : 2.0;
                const lines = text.split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (line.indexOf("CPU=") === 0) {
                        const c = line.slice(4).split(/\s+/).map(Number);
                        if (c.length >= 4) {
                            const idle = c[3] + (c[4] || 0);
                            let total = 0;
                            for (let j = 0; j < c.length; j++) total += (c[j] || 0);
                            if (root._prevCpuTotal > 0 && total > root._prevCpuTotal) {
                                const dTotal = total - root._prevCpuTotal;
                                const dIdle = idle - root._prevCpuIdle;
                                root.cpuUsage = Math.max(0, Math.min(100, ((dTotal - dIdle) / dTotal) * 100));
                            }
                            root._prevCpuTotal = total;
                            root._prevCpuIdle = idle;
                        }
                    } else if (line.indexOf("MEM=") === 0) {
                        const m = line.slice(4).split(/\s+/).map(Number);
                        if (m.length >= 2 && m[0] > 0) {
                            root.memTotalGb = m[0] / 1048576.0;
                            root.memUsedGb = m[1] / 1048576.0;
                            root.memUsage = (m[1] / m[0]) * 100.0;
                        }
                    } else if (line.indexOf("UPTIME=") === 0) {
                        root.uptimeSeconds = parseInt(line.slice(7), 10) || 0;
                    } else if (line.indexOf("TEMP=") === 0) {
                        root.tempCelsius = parseInt(line.slice(5), 10);
                        if (isNaN(root.tempCelsius)) root.tempCelsius = -1;
                    } else if (line.indexOf("DISK=") === 0) {
                        const d = line.slice(5).split(/\s+/);
                        if (d.length >= 3) {
                            const dTot = parseFloat(d[0]) || 0;
                            const dUsed = parseFloat(d[1]) || 0;
                            root.diskTotalGb = dTot / 1073741824.0;
                            root.diskUsedGb = dUsed / 1073741824.0;
                            root.diskUsage = dTot > 0 ? (dUsed / dTot) * 100.0 : 0;
                        }
                    } else if (line.indexOf("NET=") === 0) {
                        const n = line.slice(4).split(/\s+/).map(Number);
                        if (n.length >= 2) {
                            if (root._prevNetRx > 0 && n[0] >= root._prevNetRx)
                                root.netDownBps = (n[0] - root._prevNetRx) / dtSec;
                            if (root._prevNetTx > 0 && n[1] >= root._prevNetTx)
                                root.netUpBps = (n[1] - root._prevNetTx) / dtSec;
                            root._prevNetRx = n[0];
                            root._prevNetTx = n[1];
                        }
                    } else if (line.indexOf("GPU=") === 0) {
                        const gVal = parseFloat(line.slice(4));
                        root.gpuUsage = isNaN(gVal) ? -1 : gVal;
                    }
                }
                root._prevSampleMs = nowMs;
                root.cpuHistory = root._pushSample(root.cpuHistory, root.cpuUsage);
                root.memHistory = root._pushSample(root.memHistory, root.memUsage);
                root.netDownHistory = root._pushSample(root.netDownHistory, root.netDownBps / 1024.0);
                root.netUpHistory = root._pushSample(root.netUpHistory, root.netUpBps / 1024.0);
                root.historyUpdated();
            }
        }
    }

    property Process procListProc: Process {
        command: ["ps", "-eo", "pid,pcpu,pmem,comm", "--sort=-pcpu", "--no-headers"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.processesModel.clear();
                const lines = text.split("\n");
                let count = 0;
                for (let i = 0; i < lines.length && count < 18; i++) {
                    const line = lines[i].trim();
                    if (!line) continue;
                    const parts = line.split(/\s+/);
                    if (parts.length < 4) continue;
                    root.processesModel.append({
                        pid: parts[0],
                        cpu: parts[1],
                        mem: parts[2],
                        name: parts.slice(3).join(" ")
                    });
                    count++;
                }
            }
        }
    }

    property Process svcListProc: Process {
        command: ["sh", "-c", "command -v systemctl >/dev/null 2>&1 && systemctl --user list-units --type=service --all --no-pager --plain --no-legend | head -n 20 || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.servicesModel.clear();
                const lines = text.split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (!line) continue;
                    const parts = line.split(/\s+/);
                    if (parts.length < 4) continue;
                    root.servicesModel.append({
                        unit: parts[0],
                        activeState: parts[2],
                        subState: parts[3],
                        desc: parts.slice(4).join(" ")
                    });
                }
            }
        }
    }

    property Process diskListProc: Process {
        command: ["df", "-hP", "-x", "tmpfs", "-x", "devtmpfs", "-x", "squashfs", "-x", "overlay"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.disksModel.clear();
                const lines = text.split("\n");
                for (let i = 1; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (!line) continue;
                    const parts = line.split(/\s+/);
                    const n = parts.length;
                    if (n < 5) continue;
                    const mount = parts[n - 1];
                    const pct = parseInt(parts[n - 2].replace("%", ""), 10) || 0;
                    root.disksModel.append({
                        fs: n >= 6 ? parts[0] : mount,
                        size: parts[n - 5],
                        used: parts[n - 4],
                        avail: parts[n - 3],
                        percent: pct,
                        mount: mount
                    });
                }
            }
        }
    }

    property Process cacheProc: Process {
        command: ["sh", "-c", "du -sh \"$HOME/.cache\" 2>/dev/null | cut -f1 || echo 'N/A'"]
        stdout: StdioCollector {
            onStreamFinished: root.cacheSizeLabel = text.trim() || "N/A"
        }
    }

    property Process keybindsProc: Process {
        command: ["sh", "-c", "command -v hyprctl >/dev/null 2>&1 && hyprctl binds -j 2>/dev/null || echo '[]'"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const arr = JSON.parse(text || "[]");
                    if (!Array.isArray(arr) || arr.length === 0) {
                        root._loadDefaultKeybinds();
                        return;
                    }
                    root.keybindsModel.clear();
                    const modNames = function(mask) {
                        const out = [];
                        if (mask & 64) out.push("Super");
                        if (mask & 4) out.push("Ctrl");
                        if (mask & 8) out.push("Alt");
                        if (mask & 1) out.push("Shift");
                        return out;
                    };
                    const limit = Math.min(arr.length, 40);
                    for (let i = 0; i < limit; i++) {
                        const b = arr[i];
                        const keys = modNames(b.modmask || 0);
                        if (b.key) keys.push(b.key);
                        root.keybindsModel.append({
                            combo: keys.join(" + "),
                            action: (b.dispatcher || "") + (b.arg ? " " + b.arg : "")
                        });
                    }
                } catch (e) {
                    root._loadDefaultKeybinds();
                }
            }
        }
    }

    property Process weatherProc: Process {
        command: ["sh", "-c", "command -v curl >/dev/null 2>&1 && curl -fsS --max-time 4 'https://wttr.in/?format=%c+%t' 2>/dev/null || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                const val = text.trim();
                if (val.length > 0 && val.length < 40)
                    root.weatherText = val;
            }
        }
    }

    property Timer pollTimer: Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    property Timer weatherTimer: Timer {
        interval: 1800000
        repeat: true
        running: ShellState.showWeatherCard
        triggeredOnStart: false
        onTriggered: root.refreshWeather()
    }

    Component.onCompleted: {
        nixProbe.running = true;
        refresh();
        _loadDefaultKeybinds();
    }
}
