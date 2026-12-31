pragma Singleton
import QtQuick

// Maps live system state to self-contained icon keys rendered by components/GlassIcon.qml.
// Contains zero external file paths.
QtObject {
    function wifiIconForStrength(strength, enabled) {
        if (!enabled)
            return "wifi-off";
        if (strength >= 66)
            return "wifi";
        if (strength >= 33)
            return "wifi-medium";
        return "wifi-low";
    }

    function bluetoothIcon(enabled, connected) {
        if (!enabled)
            return "bluetooth-off";
        if (connected)
            return "bluetooth-connected";
        return "bluetooth";
    }

    function volumeIcon(level, muted) {
        if (muted)
            return "volume-off";
        if (level <= 0)
            return "volume-mute";
        if (level < 50)
            return "volume-low";
        return "volume-high";
    }

    function batteryIcon(charging) {
        return charging ? "battery-charging" : "battery";
    }

    function themeIcon(isDark) {
        return isDark ? "moon" : "sun";
    }

    // Convenience aliases matching earlier call-site naming
    function wifiIcon(strength, enabled) {
        return wifiIconForStrength(strength, enabled);
    }

    function btIcon(enabled, connected) {
        return bluetoothIcon(enabled, connected);
    }

    function soundIcon(level, muted) {
        return volumeIcon(level, muted);
    }
}
