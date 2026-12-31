import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../../assets"
import "../../components"
import "../../services"

// Dashboard Tab 0: Bento overview of CPU, RAM, GPU, Temp, Uptime, Disk, and Battery health.
ColumnLayout {
    id: root

    readonly property bool hasBattery: UPower.displayDevice && UPower.displayDevice.isPresent
    readonly property int batteryPct: hasBattery ? Math.round(UPower.displayDevice.percentage * 100) : 0

    spacing: 12

    // Top metric bento row
    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Repeater {
            model: [
                {
                    label: "CPU LOAD",
                    value: Math.round(SystemStats.cpuUsage) + "%",
                    sub: SystemStats.tempCelsius > 0 ? (SystemStats.tempCelsius + "°C") : "Thermal N/A",
                    color: SystemStats.cpuUsage > 85 ? Colors.accentDanger : Colors.accentPrimary
                },
                {
                    label: "MEMORY",
                    value: Math.round(SystemStats.memUsage) + "%",
                    sub: SystemStats.memUsedGb.toFixed(1) + " / " + SystemStats.memTotalGb.toFixed(1) + " GB",
                    color: Colors.accentSuccess
                },
                {
                    label: "ROOT DISK",
                    value: Math.round(SystemStats.diskUsage) + "%",
                    sub: SystemStats.diskUsedGb.toFixed(0) + " / " + SystemStats.diskTotalGb.toFixed(0) + " GB",
                    color: SystemStats.diskUsage > 90 ? Colors.accentDanger : Colors.accentWarning
                },
                {
                    label: root.hasBattery ? "BATTERY" : "UPTIME",
                    value: root.hasBattery ? (root.batteryPct + "%") : SystemStats.formatUptime(SystemStats.uptimeSeconds),
                    sub: root.hasBattery
                        ? ("Up " + SystemStats.formatUptime(SystemStats.uptimeSeconds))
                        : "Session running",
                    color: (root.hasBattery && root.batteryPct <= 20) ? Colors.accentDanger : Colors.accentPrimary
                }
            ]

            delegate: Rectangle {
                id: bentoCard
                required property var modelData
                Layout.fillWidth: true
                height: 82
                radius: Colors.radiusMedium
                color: Colors.bgGlassSubtle
                border.width: 1
                border.color: Colors.borderGlass

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 2

                    Text {
                        text: bentoCard.modelData.label
                        color: Colors.textMuted
                        font.family: Fonts.ui
                        font.pixelSize: Fonts.sizeMicro
                        font.weight: Fonts.weightBold
                        font.letterSpacing: 0.8
                    }

                    Text {
                        text: bentoCard.modelData.value
                        color: bentoCard.modelData.color
                        font.family: Fonts.mono
                        font.pixelSize: Fonts.sizeLarge
                        font.weight: Fonts.weightBold
                        font.features: Fonts.tabularFeatures
                    }

                    Text {
                        text: bentoCard.modelData.sub
                        color: Colors.textSecondary
                        font.family: Fonts.mono
                        font.pixelSize: Fonts.sizeMicro
                        font.features: Fonts.tabularFeatures
                    }
                }
            }
        }
    }

    // Live CPU & RAM Sparklines Card
    Rectangle {
        Layout.fillWidth: true
        radius: Colors.radiusMedium
        color: Colors.bgGlassSubtle
        border.width: 1
        border.color: Colors.borderGlass
        implicitHeight: 146

        RowLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 16

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 6

                Text {
                    text: "CPU History"
                    color: Colors.textSecondary
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeSmall
                    font.weight: Fonts.weightSemiBold
                }

                Sparkline {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    values: SystemStats.cpuHistory
                    maxValue: 100
                    strokeColor: Colors.accentPrimary
                }
            }

            Rectangle {
                width: 1
                Layout.fillHeight: true
                color: Colors.borderGlass
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 6

                Text {
                    text: "Memory History"
                    color: Colors.textSecondary
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeSmall
                    font.weight: Fonts.weightSemiBold
                }

                Sparkline {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    values: SystemStats.memHistory
                    maxValue: 100
                    strokeColor: Colors.accentSuccess
                }
            }
        }
    }

    // Network & Power summary strip
    Rectangle {
        Layout.fillWidth: true
        height: 54
        radius: Colors.radiusMedium
        color: Colors.bgGlassSubtle
        border.width: 1
        border.color: Colors.borderGlass

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 16

            Text {
                text: "Net: " + (NetworkService.ssid || NetworkService.interfaceName || "Offline")
                color: Colors.textPrimary
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeBody
                font.weight: Fonts.weightMedium
                Layout.fillWidth: true
            }

            Text {
                text: "↓ " + SystemStats.formatBytesPerSec(SystemStats.netDownBps)
                color: Colors.accentPrimary
                font.family: Fonts.mono
                font.pixelSize: Fonts.sizeSmall
                font.features: Fonts.tabularFeatures
            }

            Text {
                text: "↑ " + SystemStats.formatBytesPerSec(SystemStats.netUpBps)
                color: Colors.accentSuccess
                font.family: Fonts.mono
                font.pixelSize: Fonts.sizeSmall
                font.features: Fonts.tabularFeatures
            }

            Text {
                text: "Mode: " + ShellState.powerMode
                color: Colors.textSecondary
                font.family: Fonts.mono
                font.pixelSize: Fonts.sizeSmall
            }
        }
    }
}
