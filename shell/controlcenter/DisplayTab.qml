import QtQuick
import QtQuick.Layouts
import "../../assets"
import "../../components"
import "../../services"

// Dashboard Tab 3: Monitor brightness, night-light warmth presets & theme mode switcher.
ColumnLayout {
    id: root

    spacing: 14

    // Brightness control card
    Rectangle {
        Layout.fillWidth: true
        radius: Colors.radiusMedium
        color: Colors.bgGlassSubtle
        border.width: 1
        border.color: Colors.borderGlass
        implicitHeight: 82

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Display Brightness"
                    color: Colors.textPrimary
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeBody
                    font.weight: Fonts.weightSemiBold
                    Layout.fillWidth: true
                }
                Text {
                    text: BrightnessService.available ? (BrightnessService.brightnessPercent + "%") : "No backlight detected"
                    color: Colors.textSecondary
                    font.family: Fonts.mono
                    font.pixelSize: Fonts.sizeSmall
                    font.features: Fonts.tabularFeatures
                }
            }

            GlassSlider {
                Layout.fillWidth: true
                enabled: BrightnessService.available
                from: 0.05
                to: 1.0
                value: BrightnessService.brightness
                accentColor: Colors.accentWarning
                onMoved: function(v) { BrightnessService.setBrightness(v); }
            }
        }
    }

    // Night light / color temperature presets
    Rectangle {
        Layout.fillWidth: true
        radius: Colors.radiusMedium
        color: Colors.bgGlassSubtle
        border.width: 1
        border.color: Colors.borderGlass
        implicitHeight: 96

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            Text {
                text: "Night Light / Warmth (hyprsunset / wlsunset)"
                color: Colors.textPrimary
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeBody
                font.weight: Fonts.weightSemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: [
                        { label: "Off", k: 0 },
                        { label: "Warm 4500K", k: 4500 },
                        { label: "Candle 3400K", k: 3400 },
                        { label: "Night 2500K", k: 2500 }
                    ]

                    delegate: GlassButton {
                        required property var modelData
                        Layout.fillWidth: true
                        text: modelData.label
                        active: ShellState.nightLightTemp === modelData.k
                        subtle: ShellState.nightLightTemp !== modelData.k
                        pill: true
                        implicitHeight: 32
                        onClicked: SystemStats.setNightLight(modelData.k)
                    }
                }
            }
        }
    }

    // Theme mode card
    Rectangle {
        Layout.fillWidth: true
        radius: Colors.radiusMedium
        color: Colors.bgGlassSubtle
        border.width: 1
        border.color: Colors.borderGlass
        implicitHeight: 96

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            Text {
                text: "Color Theme Mode (synced with themes/*.nix)"
                color: Colors.textPrimary
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeBody
                font.weight: Fonts.weightSemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: [
                        { label: "Dark", mode: "dark" },
                        { label: "Light", mode: "light" },
                        { label: "Auto (19:00–07:00)", mode: "auto" }
                    ]

                    delegate: GlassButton {
                        required property var modelData
                        Layout.fillWidth: true
                        text: modelData.label
                        active: Colors.mode === modelData.mode
                        subtle: Colors.mode !== modelData.mode
                        pill: true
                        implicitHeight: 32
                        onClicked: Colors.setMode(modelData.mode)
                    }
                }
            }
        }
    }

    Item { Layout.fillHeight: true }
}
