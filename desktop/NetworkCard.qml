import QtQuick
import QtQuick.Layouts
import "../assets"
import "../components"
import "../services"

// Pinned desktop frosted glass card showing active interface, SSID, and live down/up throughput.
GlassPanel {
    id: root

    width: 280
    elevation: 1
    padding: 16
    radius: Colors.radiusLarge
    interactive: true
    implicitHeight: col.implicitHeight + topPadding + bottomPadding

    ColumnLayout {
        id: col
        width: parent.width
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            GlassIcon {
                name: Assets.wifiIconForStrength(NetworkService.strength, NetworkService.wifiEnabled || NetworkService.isEthernet)
                size: 16
                color: NetworkService.connected ? Colors.accentSuccess : Colors.textMuted
            }

            Text {
                text: "NETWORK"
                color: Colors.textMuted
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeMicro
                font.weight: Fonts.weightBold
                font.letterSpacing: 1.0
                Layout.fillWidth: true
            }

            Text {
                text: NetworkService.interfaceName || "offline"
                color: Colors.textSecondary
                font.family: Fonts.mono
                font.pixelSize: Fonts.sizeMicro
            }
        }

        Text {
            text: NetworkService.connected
                ? (NetworkService.ssid || (NetworkService.isEthernet ? "Wired Ethernet" : "Connected"))
                : "Disconnected"
            color: Colors.textPrimary
            font.family: Fonts.ui
            font.pixelSize: Fonts.sizeTitle
            font.weight: Fonts.weightSemiBold
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        // Throughput readouts
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: "↓ DOWN"
                    color: Colors.textMuted
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeMicro
                }
                Text {
                    text: SystemStats.formatBytesPerSec(SystemStats.netDownBps)
                    color: Colors.accentPrimary
                    font.family: Fonts.mono
                    font.pixelSize: Fonts.sizeBody
                    font.weight: Fonts.weightBold
                    font.features: Fonts.tabularFeatures
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: "↑ UP"
                    color: Colors.textMuted
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeMicro
                }
                Text {
                    text: SystemStats.formatBytesPerSec(SystemStats.netUpBps)
                    color: Colors.accentSuccess
                    font.family: Fonts.mono
                    font.pixelSize: Fonts.sizeBody
                    font.weight: Fonts.weightBold
                    font.features: Fonts.tabularFeatures
                }
            }
        }

        // Live download throughput sparkline (auto-scaled)
        Sparkline {
            Layout.fillWidth: true
            height: 30
            values: SystemStats.netDownHistory
            maxValue: 0
            strokeColor: Colors.accentSuccess
        }
    }
}
