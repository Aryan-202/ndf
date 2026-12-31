import QtQuick
import QtQuick.Layouts
import "../assets"
import "../components"
import "../services"

// Pinned desktop frosted glass card showing CPU, GPU, RAM, and Disk gauges + CPU sparkline.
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
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            GlassIcon {
                name: "cpu"
                size: 14
                color: Colors.accentPrimary
            }
            Text {
                text: "SYSTEM MONITOR"
                color: Colors.textMuted
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeMicro
                font.weight: Fonts.weightBold
                font.letterSpacing: 1.0
                Layout.fillWidth: true
            }
            Text {
                visible: SystemStats.tempCelsius > 0
                text: SystemStats.tempCelsius + "°C"
                color: SystemStats.tempCelsius >= 80 ? Colors.accentDanger : Colors.textSecondary
                font.family: Fonts.mono
                font.pixelSize: Fonts.sizeSmall
                font.weight: Fonts.weightMedium
                font.features: Fonts.tabularFeatures
            }
        }

        // Donut gauges row
        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            DonutGauge {
                Layout.alignment: Qt.AlignHCenter
                diameter: 54
                strokeWidth: 4
                value: SystemStats.cpuUsage
                label: "CPU"
                ringColor: SystemStats.cpuUsage > 85 ? Colors.accentDanger : Colors.accentPrimary
            }

            DonutGauge {
                Layout.alignment: Qt.AlignHCenter
                diameter: 54
                strokeWidth: 4
                value: SystemStats.memUsage
                label: "RAM"
                ringColor: Colors.accentSuccess
            }

            DonutGauge {
                Layout.alignment: Qt.AlignHCenter
                diameter: 54
                strokeWidth: 4
                value: SystemStats.gpuUsage >= 0 ? SystemStats.gpuUsage : 0
                available: SystemStats.gpuUsage >= 0
                label: "GPU"
                ringColor: Colors.accentWarning
            }

            DonutGauge {
                Layout.alignment: Qt.AlignHCenter
                diameter: 54
                strokeWidth: 4
                value: SystemStats.diskUsage
                label: "DISK"
                ringColor: SystemStats.diskUsage > 90 ? Colors.accentDanger : Colors.mix(Colors.accentPrimary, Colors.accentSuccess, 0.4)
            }
        }

        // Live CPU sparkline
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Sparkline {
                Layout.fillWidth: true
                height: 36
                values: SystemStats.cpuHistory
                maxValue: 100
                strokeColor: Colors.accentPrimary
            }

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: SystemStats.memUsedGb.toFixed(1) + " / " + SystemStats.memTotalGb.toFixed(1) + " GB RAM"
                    color: Colors.textMuted
                    font.family: Fonts.mono
                    font.pixelSize: Fonts.sizeMicro
                    font.features: Fonts.tabularFeatures
                    Layout.fillWidth: true
                }
                Text {
                    text: "Up " + SystemStats.formatUptime(SystemStats.uptimeSeconds)
                    color: Colors.textMuted
                    font.family: Fonts.mono
                    font.pixelSize: Fonts.sizeMicro
                    font.features: Fonts.tabularFeatures
                }
            }
        }
    }
}
