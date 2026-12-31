import QtQuick
import QtQuick.Layouts
import "../assets"
import "../components"
import "../services"

// Pinned desktop quick toggles glass card: Wi-Fi, Bluetooth, Night Light, DND, Power Mode.
GlassPanel {
    id: root

    width: 280
    elevation: 1
    padding: 14
    radius: Colors.radiusLarge
    implicitHeight: col.implicitHeight + topPadding + bottomPadding

    ColumnLayout {
        id: col
        width: parent.width
        spacing: 10

        Text {
            text: "QUICK TOGGLES"
            color: Colors.textMuted
            font.family: Fonts.ui
            font.pixelSize: Fonts.sizeMicro
            font.weight: Fonts.weightBold
            font.letterSpacing: 1.0
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            GlassButton {
                Layout.fillWidth: true
                pill: true
                useAccentCircle: true
                iconName: Assets.wifiIconForStrength(NetworkService.strength, NetworkService.wifiEnabled || NetworkService.isEthernet)
                active: NetworkService.wifiEnabled || NetworkService.connected
                iconSize: 15
                onClicked: NetworkService.toggleWifi()
            }

            GlassButton {
                Layout.fillWidth: true
                pill: true
                useAccentCircle: true
                iconName: Assets.bluetoothIcon(BluetoothService.enabled, BluetoothService.connected)
                active: BluetoothService.enabled
                iconSize: 15
                onClicked: BluetoothService.toggle()
            }

            GlassButton {
                Layout.fillWidth: true
                pill: true
                useAccentCircle: true
                iconName: ShellState.nightLightEnabled ? "moon" : "sun"
                active: ShellState.nightLightEnabled
                iconSize: 15
                onClicked: SystemStats.setNightLight(ShellState.nightLightEnabled ? 0 : 4000)
            }

            GlassButton {
                Layout.fillWidth: true
                pill: true
                useAccentCircle: true
                iconName: NotificationService.dnd ? "bell-off" : "bell"
                active: NotificationService.dnd
                iconSize: 15
                onClicked: NotificationService.toggleDnd()
            }
        }

        // Power mode pill button
        GlassButton {
            Layout.fillWidth: true
            pill: true
            text: {
                if (ShellState.powerMode === "performance") return "Power: Performance";
                if (ShellState.powerMode === "power-saver") return "Power: Eco Saver";
                return "Power: Balanced";
            }
            active: ShellState.powerMode === "performance"
            onClicked: ShellState.cyclePowerMode()
        }
    }
}
