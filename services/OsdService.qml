pragma Singleton
import QtQuick
import Quickshell.Services.UPower

// Transient event & OSD coordinator for the center Motion Island.
// Surfaces volume/brightness OSD, Wi-Fi/Bluetooth state toasts, and low-battery warnings.
QtObject {
    id: root

    // eventKind: "" | "volume" | "brightness" | "wifi" | "bluetooth" | "battery" | "info"
    property string eventKind: ""
    property string eventTitle: ""
    property string eventSubtitle: ""
    property real eventValue: 0.0
    property bool eventMuted: false
    property bool eventFlag: false
    property bool eventActive: false

    property bool _lowBatteryNotified: false

    function showSlider(kind, title, value, muted) {
        eventKind = kind;
        eventTitle = title;
        eventSubtitle = "";
        eventValue = Math.max(0.0, Math.min(1.5, value));
        eventMuted = Boolean(muted);
        eventFlag = true;
        eventActive = true;
        hideTimer.interval = 2100;
        hideTimer.restart();
    }

    function showToast(kind, title, subtitle, flag) {
        eventKind = kind;
        eventTitle = title;
        eventSubtitle = subtitle || "";
        eventValue = 0.0;
        eventMuted = false;
        eventFlag = flag !== undefined ? Boolean(flag) : true;
        eventActive = true;
        hideTimer.interval = 2800;
        hideTimer.restart();
    }

    function dismiss() {
        hideTimer.stop();
        eventActive = false;
    }

    property Timer hideTimer: Timer {
        interval: 2200
        repeat: false
        onTriggered: root.eventActive = false
    }

    property Connections audioConn: Connections {
        target: AudioService
        function onOsdChanged(vol, muted) {
            root.showSlider("volume", muted ? "Muted" : "Volume", vol, muted);
        }
    }

    property Connections brightnessConn: Connections {
        target: BrightnessService
        function onOsdChanged(val) {
            root.showSlider("brightness", "Brightness", val, false);
        }
    }

    property Connections netConn: Connections {
        target: NetworkService
        function onStateNotification(title, subtitle, enabled) {
            root.showToast("wifi", title, subtitle, enabled);
        }
    }

    property Connections btConn: Connections {
        target: BluetoothService
        function onStateNotification(title, subtitle, enabled) {
            root.showToast("bluetooth", title, subtitle, enabled);
        }
    }

    // Battery low warning listener (active only when UPower reports a battery)
    property Connections batteryConn: Connections {
        target: UPower.displayDevice
        function onPercentageChanged() {
            const dev = UPower.displayDevice;
            if (!dev || !dev.isPresent)
                return;
            const pct = Math.round(dev.percentage * 100);
            const discharging = (dev.state === UPowerDeviceState.Discharging);
            if (discharging && pct <= 15 && !root._lowBatteryNotified) {
                root._lowBatteryNotified = true;
                root.showToast("battery", "Battery Low", pct + "% remaining", false);
            } else if (!discharging || pct > 20) {
                root._lowBatteryNotified = false;
            }
        }
    }
}
