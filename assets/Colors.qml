pragma Singleton
import QtQuick

QtObject {
    // Mode toggle 
    property bool isDark: true

    // Backgrounds & Surfaces
    readonly property color bg: isDark ? "#1e1e2e" : "#eff1f5"
    readonly property color bgAlt: isDark ? "#181825" : "#e6e9ef"
    readonly property color surface: isDark ? "#313244" : "#ccd0da"
    readonly property color surfaceHover: isDark ? "#45475a" : "#bcc0cc"
    readonly property color border: isDark ? "#585b70" : "#acb0be"

    // Text
    readonly property color text: isDark ? "#cdd6f4" : "#4c4f69"
    readonly property color textMuted: isDark ? "#a6adc8" : "#6c6f85"

    // Accents & Status
    readonly property color accent: isDark ? "#89b4fa" : "#1e66f5"
    readonly property color success: isDark ? "#a6e3a1" : "#40a02b"
    readonly property color warning: isDark ? "#f9e2af" : "#df8e1d"
    readonly property color error: isDark ? "#f38ba8" : "#d20f39"

    // Helper for semi-transparent glass/blur effects
    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a)
    }
}