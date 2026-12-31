pragma Singleton
import QtQuick

QtObject {
    // Font families (provided by pkgs/fonts.nix on NixOS)
    readonly property string ui: "Inter"
    readonly property string mono: "JetBrainsMono Nerd Font"

    // Type scale (pixel sizes)
    readonly property int sizeMicro: 10
    readonly property int sizeSmall: 11
    readonly property int sizeBody: 13
    readonly property int sizeSubtitle: 14
    readonly property int sizeTitle: 16
    readonly property int sizeHeading: 20
    readonly property int sizeLarge: 22
    readonly property int sizeClock: 38

    // Standard weights
    readonly property int weightLight: Font.Light
    readonly property int weightRegular: Font.Normal
    readonly property int weightMedium: Font.Medium
    readonly property int weightSemiBold: Font.DemiBold
    readonly property int weightBold: Font.Bold

    // OpenType features for jitter-free numeric readouts (clocks, CPU%, RAM, speeds)
    // Apply via: font.features: Fonts.tabularFeatures
    readonly property var tabularFeatures: ({
        "tnum": 1,
        "lnum": 1
    })

    // Helper builders for consistent Qt.font(...) declarations
    function uiFont(size, weight) {
        return Qt.font({
            family: ui,
            pixelSize: size !== undefined ? size : sizeBody,
            weight: weight !== undefined ? weight : weightRegular
        });
    }

    function monoFont(size, weight) {
        return Qt.font({
            family: mono,
            pixelSize: size !== undefined ? size : sizeBody,
            weight: weight !== undefined ? weight : weightRegular
        });
    }
}
