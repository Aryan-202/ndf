pragma Singleton
import QtQuick

QtObject {
    readonly property string ui: "Inter"
    readonly property string mono: "JetBrainsMono Nerd Font"

    // Standard sizes
    readonly property int sizeSmall: 11
    readonly property int sizeBody: 13
    readonly property int sizeTitle: 16
    readonly property int sizeLarge: 22

    // Standard weights
    readonly property int weightRegular: Font.Normal
    readonly property int weightMedium: Font.Medium
    readonly property int weightBold: Font.Bold
}