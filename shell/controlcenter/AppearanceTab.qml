pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../assets"
import "../../components"
import "../../services"

// Dashboard Tab 5: Live Neon Glass tuning, accent swatches, widget toggles,
// and state persistence (~/.config/ndf/state.json) + Nix snippet preview.
ColumnLayout {
    id: root

    spacing: 12

    readonly property var accentPalette: [
        { name: "Blue", color: "#89b4fa" },
        { name: "Lavender", color: "#b4befe" },
        { name: "Mauve", color: "#cba6f7" },
        { name: "Teal", color: "#94e2d5" },
        { name: "Green", color: "#a6e3a1" },
        { name: "Peach", color: "#fab387" },
        { name: "Pink", color: "#f38ba8" }
    ]

    readonly property string nixSnippet:
        "programs.ndf = {\n" +
        "  enable = true;\n" +
        "  theme = \"" + Colors.mode + "\";\n" +
        "  glassOpacity = " + Colors.glassOpacity.toFixed(2) + ";\n" +
        "  cornerRadius = " + Colors.cornerRadius + ";\n" +
        "  widgets = {\n" +
        "    enable = " + (ShellState.widgetsVisible ? "true" : "false") + ";\n" +
        "    clock = " + (ShellState.showClockCard ? "true" : "false") + ";\n" +
        "    system = " + (ShellState.showSystemCard ? "true" : "false") + ";\n" +
        "    network = " + (ShellState.showNetworkCard ? "true" : "false") + ";\n" +
        "    quickToggles = " + (ShellState.showTogglesCard ? "true" : "false") + ";\n" +
        "  };\n" +
        "};"

    function saveStateJson() {
        const state = JSON.stringify({
            mode: Colors.mode,
            glassOpacity: Number(Colors.glassOpacity.toFixed(2)),
            borderOpacity: Number(Colors.borderOpacity.toFixed(2)),
            blurIntensity: Number(Colors.blurIntensity.toFixed(2)),
            cornerRadius: Colors.cornerRadius,
            accent: Colors.hasAccentOverride ? Colors.accentOverride.toString() : "",
            widgetsVisible: ShellState.widgetsVisible,
            showBottomBar: ShellState.showBottomBar,
            showClockCard: ShellState.showClockCard,
            showSystemCard: ShellState.showSystemCard,
            showNetworkCard: ShellState.showNetworkCard,
            showTogglesCard: ShellState.showTogglesCard,
            showWeatherCard: ShellState.showWeatherCard
        }, null, 2);
        const escaped = state.replace(/'/g, "'\\''");
        Quickshell.execDetached([
            "sh", "-c",
            "dir=\"${XDG_CONFIG_HOME:-$HOME/.config}/ndf\"; mkdir -p \"$dir\" && printf '%s\\n' '" + escaped + "' > \"$dir/state.json\""
        ]);
        NotificationService.pushSystem("Appearance", "Saved state.json", "~/.config/ndf/state.json updated.", "normal");
    }

    // Sliders card
    Rectangle {
        Layout.fillWidth: true
        radius: Colors.radiusMedium
        color: Colors.bgGlassSubtle
        border.width: 1
        border.color: Colors.borderGlass
        implicitHeight: slidersGrid.implicitHeight + 24

        ColumnLayout {
            id: slidersGrid
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Glass Opacity"; color: Colors.textSecondary; font.family: Fonts.ui; font.pixelSize: Fonts.sizeSmall; Layout.preferredWidth: 112 }
                GlassSlider { Layout.fillWidth: true; from: 0.15; to: 1.0; value: Colors.glassOpacity; onMoved: function(v) { Colors.glassOpacity = v; } }
                Text { text: Math.round(Colors.glassOpacity * 100) + "%"; color: Colors.textPrimary; font.family: Fonts.mono; font.pixelSize: Fonts.sizeSmall; font.features: Fonts.tabularFeatures; Layout.preferredWidth: 42; horizontalAlignment: Text.AlignRight }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Border Opacity"; color: Colors.textSecondary; font.family: Fonts.ui; font.pixelSize: Fonts.sizeSmall; Layout.preferredWidth: 112 }
                GlassSlider { Layout.fillWidth: true; from: 0.04; to: 0.40; value: Colors.borderOpacity; onMoved: function(v) { Colors.borderOpacity = v; } }
                Text { text: Math.round(Colors.borderOpacity * 100) + "%"; color: Colors.textPrimary; font.family: Fonts.mono; font.pixelSize: Fonts.sizeSmall; font.features: Fonts.tabularFeatures; Layout.preferredWidth: 42; horizontalAlignment: Text.AlignRight }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Blur Intensity"; color: Colors.textSecondary; font.family: Fonts.ui; font.pixelSize: Fonts.sizeSmall; Layout.preferredWidth: 112 }
                GlassSlider { Layout.fillWidth: true; from: 0.0; to: 1.0; value: Colors.blurIntensity; onMoved: function(v) { Colors.blurIntensity = v; } }
                Text { text: Math.round(Colors.blurIntensity * 100) + "%"; color: Colors.textPrimary; font.family: Fonts.mono; font.pixelSize: Fonts.sizeSmall; font.features: Fonts.tabularFeatures; Layout.preferredWidth: 42; horizontalAlignment: Text.AlignRight }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Corner Radius"; color: Colors.textSecondary; font.family: Fonts.ui; font.pixelSize: Fonts.sizeSmall; Layout.preferredWidth: 112 }
                GlassSlider { Layout.fillWidth: true; from: 6; to: 30; stepSize: 1; value: Colors.cornerRadius; onMoved: function(v) { Colors.cornerRadius = Math.round(v); } }
                Text { text: Colors.cornerRadius + "px"; color: Colors.textPrimary; font.family: Fonts.mono; font.pixelSize: Fonts.sizeSmall; font.features: Fonts.tabularFeatures; Layout.preferredWidth: 42; horizontalAlignment: Text.AlignRight }
            }

            // Accent color swatches
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Accent Color"
                    color: Colors.textSecondary
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeSmall
                    Layout.preferredWidth: 112
                }

                Repeater {
                    model: root.accentPalette

                    delegate: Rectangle {
                        id: swatch
                        required property var modelData
                        width: 24
                        height: 24
                        radius: 12
                        color: swatch.modelData.color
                        border.width: Colors.accentPrimary.toString().toLowerCase() === swatch.modelData.color.toLowerCase() ? 2 : 1
                        border.color: Colors.accentPrimary.toString().toLowerCase() === swatch.modelData.color.toLowerCase() ? "#ffffff" : Colors.borderGlass

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Colors.setAccent(swatch.modelData.color)
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                GlassButton {
                    text: "Reset"
                    subtle: true
                    pill: true
                    implicitHeight: 24
                    horizontalPadding: 10
                    verticalPadding: 2
                    onClicked: Colors.resetAppearance()
                }
            }
        }
    }

    // Desktop widgets toggles
    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "Widgets:"
            color: Colors.textMuted
            font.family: Fonts.ui
            font.pixelSize: Fonts.sizeSmall
        }

        GlassButton { text: "All"; pill: true; implicitHeight: 26; subtle: !ShellState.widgetsVisible; active: ShellState.widgetsVisible; onClicked: ShellState.widgetsVisible = !ShellState.widgetsVisible }
        GlassButton { text: "Dock"; pill: true; implicitHeight: 26; subtle: !ShellState.showBottomBar; active: ShellState.showBottomBar; onClicked: ShellState.showBottomBar = !ShellState.showBottomBar }
        GlassButton { text: "Clock"; pill: true; implicitHeight: 26; subtle: !ShellState.showClockCard; active: ShellState.showClockCard; onClicked: ShellState.showClockCard = !ShellState.showClockCard }
        GlassButton { text: "System"; pill: true; implicitHeight: 26; subtle: !ShellState.showSystemCard; active: ShellState.showSystemCard; onClicked: ShellState.showSystemCard = !ShellState.showSystemCard }
        GlassButton { text: "Network"; pill: true; implicitHeight: 26; subtle: !ShellState.showNetworkCard; active: ShellState.showNetworkCard; onClicked: ShellState.showNetworkCard = !ShellState.showNetworkCard }
        GlassButton { text: "Toggles"; pill: true; implicitHeight: 26; subtle: !ShellState.showTogglesCard; active: ShellState.showTogglesCard; onClicked: ShellState.showTogglesCard = !ShellState.showTogglesCard }
        Item { Layout.fillWidth: true }
        GlassButton { text: "Save JSON"; active: true; pill: true; implicitHeight: 26; onClicked: root.saveStateJson() }
    }

    // Generated Nix configuration snippet
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 112
        radius: Colors.radiusMedium
        color: Colors.bgGlassDark
        border.width: 1
        border.color: Colors.borderGlassOuter

        TextEdit {
            anchors.fill: parent
            anchors.margins: 10
            text: root.nixSnippet
            readOnly: true
            selectByMouse: true
            color: Colors.textPrimary
            selectionColor: Colors.alpha(Colors.accentPrimary, 0.35)
            font.family: Fonts.mono
            font.pixelSize: Fonts.sizeMicro + 1
        }
    }
}
