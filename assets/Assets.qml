pragma Singleton
import QtQuick

QtObject {
    component WifiIcons: QtObject {
        readonly property url full: Qt.resolvedUrl("icons/wifi_icons/wifi.svg")
        readonly property url medium: Qt.resolvedUrl("icons/wifi_icons/wifi-medium.svg")
        readonly property url low: Qt.resolvedUrl("icons/wifi_icons/wifi-low.svg")
        readonly property url off: Qt.resolvedUrl("icons/wifi_icons/wifi-off.svg")
    }

    component BtIcons: QtObject {
        readonly property url normal: Qt.resolvedUrl("icons/bt_icons/bluetooth.svg")
        readonly property url connected: Qt.resolvedUrl("icons/bt_icons/bluetooth-connected.svg")
        readonly property url off: Qt.resolvedUrl("icons/bt_icons/bluetooth-off.svg")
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
}