pragma Singleton
import QtQuick

QtObject {
    // Existing SVG icon sets under assets/icons/
    component WifiIcons: QtObject {
        readonly property url full: Qt.resolvedUrl("icons/wifi_icons/wifi.svg")
        readonly property url medium: Qt.resolvedUrl("icons/wifi_icons/wifi-medium.svg")
        readonly property url low: Qt.resolvedUrl("icons/wifi_icons/wifi-low.svg")
        readonly property url off: Qt.resolvedUrl("icons/wifi_icons/wifi-off.svg")
    }

    component BtIcons: QtObject {
        // Matches existing directory name: assets/icons/blt_icons/
        readonly property url normal: Qt.resolvedUrl("icons/blt_icons/bluetooth.svg")
        readonly property url connected: Qt.resolvedUrl("icons/blt_icons/bluetooth-connected.svg")
        readonly property url off: Qt.resolvedUrl("icons/blt_icons/bluetooth-off.svg")
    }

    component SoundIcons: QtObject {
        readonly property url low: Qt.resolvedUrl("icons/sound_icons/volume-1.svg")
        readonly property url high: Qt.resolvedUrl("icons/sound_icons/volume-2.svg")
        readonly property url mute: Qt.resolvedUrl("icons/sound_icons/volume-off.svg")
        readonly property url off: Qt.resolvedUrl("icons/sound_icons/volume-x.svg")
    }

    readonly property WifiIcons wifi: WifiIcons {}
    readonly property BtIcons bt: BtIcons {}
    readonly property SoundIcons sound: SoundIcons {}

    // Dynamic icon resolvers backed by live system state
    function wifiIcon(strength, enabled) {
        if (!enabled)
            return wifi.off;
        if (strength >= 66)
            return wifi.full;
        if (strength >= 33)
            return wifi.medium;
        return wifi.low;
    }

    function btIcon(enabled, connected) {
        if (!enabled)
            return bt.off;
        if (connected)
            return bt.connected;
        return bt.normal;
    }

    function soundIcon(volume, muted) {
        if (muted)
            return sound.off;
        if (volume <= 0)
            return sound.mute;
        if (volume < 50)
            return sound.low;
        return sound.high;
    }
}
