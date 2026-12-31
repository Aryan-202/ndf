pragma Singleton
import QtQuick

QtObject {
    id: root

    // -------------------------------------------------------------------------
    // Mode & Live Appearance State
    // Synced conceptually with themes/dark.nix, themes/light.nix, themes/auto.nix
    // -------------------------------------------------------------------------
    // Accepted values: "dark" | "light" | "auto"
    property string mode: "dark"

    property int autoDarkStartHour: 19
    property int autoLightStartHour: 7
    property bool _autoPrefersDark: _evaluateAutoDark()

    readonly property bool isDark: mode === "auto" ? _autoPrefersDark : (mode === "dark")

    // Live customizable Liquid Glass parameters (wired to Appearance sliders)
    property real glassOpacity: 0.72          // 0.15 .. 1.00
    property real borderOpacity: 0.30         // 0.08 .. 0.65
    property real blurIntensity: 0.80         // 0.00 .. 1.00
    property int cornerRadius: 22             // 6 .. 30
    property color accentOverride: "transparent"

    readonly property bool hasAccentOverride: accentOverride.a > 0

    // Standard radii derived from base cornerRadius (squircle Liquid Glass feel)
    readonly property int radiusSmall: Math.max(8, Math.round(cornerRadius * 0.45))
    readonly property int radiusMedium: Math.max(12, Math.round(cornerRadius * 0.72))
    readonly property int radiusLarge: cornerRadius
    readonly property int radiusXLarge: cornerRadius + 6
    readonly property int radiusPill: 999

    // Standard motion tokens (ms)
    readonly property int animFast: 150
    readonly property int animNormal: 220
    readonly property int animSlow: 280
    readonly property int animEasing: Easing.OutCubic

    // -------------------------------------------------------------------------
    // Liquid Glass Color Tokens (neutral crystalline translucency — NO navy slabs)
    // -------------------------------------------------------------------------
    readonly property color bgBase: isDark ? "#0d0d10" : "#eef0f4"

    // Crystal white veil letting wallpaper & underlying windows bleed through
    readonly property color bgGlass: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, clamp(glassOpacity * 0.14, 0.04, 0.32))
        : Qt.rgba(1.0, 1.0, 1.0, clamp(glassOpacity * 0.48, 0.22, 0.78))

    // Subtle smoked glass backing for crisp legibility over bright wallpapers
    readonly property color bgGlassDark: isDark
        ? Qt.rgba(0.06, 0.06, 0.08, clamp(glassOpacity * 0.35, 0.08, 0.56))
        : Qt.rgba(0.95, 0.96, 0.98, clamp(glassOpacity * 0.28, 0.12, 0.52))

    readonly property color bgGlassElevated: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, clamp(glassOpacity * 0.22, 0.08, 0.40))
        : Qt.rgba(1.0, 1.0, 1.0, clamp(glassOpacity * 0.62, 0.32, 0.86))

    readonly property color bgGlassSubtle: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, 0.10)
        : Qt.rgba(0.08, 0.09, 0.12, 0.06)

    readonly property color bgGlassHover: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, 0.24)
        : Qt.rgba(1.0, 1.0, 1.0, 0.72)

    readonly property color bgGlassActive: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, 0.32)
        : Qt.rgba(1.0, 1.0, 1.0, 0.85)

    // Refractive specular rim borders
    readonly property color borderGlassTop: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, clamp(borderOpacity + 0.25, 0.25, 0.80))
        : Qt.rgba(1.0, 1.0, 1.0, 0.90)

    readonly property color borderGlassOuter: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, clamp(borderOpacity, 0.10, 0.55))
        : Qt.rgba(0.08, 0.09, 0.12, clamp(borderOpacity * 0.45, 0.08, 0.28))

    readonly property color borderGlassBottom: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, clamp(borderOpacity * 0.35, 0.04, 0.24))
        : Qt.rgba(0.08, 0.09, 0.12, 0.08)

    readonly property color borderGlass: borderGlassOuter
    readonly property color borderGlassStrong: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, 0.44)
        : Qt.rgba(0.08, 0.09, 0.12, 0.22)
    readonly property color borderAccent: isDark
        ? alpha(accentPrimary, 0.65)
        : alpha(accentPrimary, 0.55)

    // Specular sheen stops
    readonly property color specularTop: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, 0.28)
        : Qt.rgba(1.0, 1.0, 1.0, 0.72)

    readonly property color specularMid: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, 0.08)
        : Qt.rgba(1.0, 1.0, 1.0, 0.22)

    readonly property color specularBottom: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, 0.02)
        : Qt.rgba(1.0, 1.0, 1.0, 0.04)

    readonly property color shadowColor: isDark
        ? Qt.rgba(0.0, 0.0, 0.0, 0.34)
        : Qt.rgba(0.06, 0.07, 0.10, 0.14)

    // Typography colors — crisp white in dark mode, never muddy or black on hover
    readonly property color textPrimary: isDark ? "#FFFFFF" : "#111318"
    readonly property color textSecondary: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, 0.78)
        : Qt.rgba(0.07, 0.08, 0.10, 0.74)
    readonly property color textMuted: isDark
        ? Qt.rgba(1.0, 1.0, 1.0, 0.52)
        : Qt.rgba(0.07, 0.08, 0.10, 0.50)
    // Always crisp white on vibrant active circles / filled accents
    readonly property color textOnAccent: "#FFFFFF"

    // Vibrant iOS-style blue reserved strictly for active circular icons & dock dots
    readonly property color accentActiveCircle: hasAccentOverride ? accentOverride : "#0A84FF"
    readonly property color accentPrimary: accentActiveCircle
    readonly property color accentSuccess: isDark ? "#30D158" : "#28CD41"
    readonly property color accentWarning: isDark ? "#FFD60A" : "#FF9F0A"
    readonly property color accentDanger: isDark ? "#FF453A" : "#FF3B30"

    // Soft scrim for modal overlays (Command Palette, Dashboard)
    readonly property color scrim: isDark
        ? Qt.rgba(0.0, 0.0, 0.0, 0.32)
        : Qt.rgba(0.85, 0.88, 0.92, 0.34)

    // -------------------------------------------------------------------------
    // Backward-Compatible Aliases
    // -------------------------------------------------------------------------
    readonly property color bg: bgBase
    readonly property color bgAlt: bgGlassDark
    readonly property color surface: bgGlassSubtle
    readonly property color surfaceHover: bgGlassHover
    readonly property color border: borderGlassOuter
    readonly property color text: textPrimary
    readonly property color accent: accentPrimary
    readonly property color success: accentSuccess
    readonly property color warning: accentWarning
    readonly property color error: accentDanger

    // -------------------------------------------------------------------------
    // Auto Mode Timer (active only when mode === "auto")
    // -------------------------------------------------------------------------
    property Timer _autoTimer: Timer {
        interval: 60000
        repeat: true
        running: root.mode === "auto"
        triggeredOnStart: true
        onTriggered: root._autoPrefersDark = root._evaluateAutoDark()
    }

    function _evaluateAutoDark() {
        const hour = new Date().getHours();
        return hour >= autoDarkStartHour || hour < autoLightStartHour;
    }

    function clamp(value, minVal, maxVal) {
        return Math.max(minVal, Math.min(maxVal, value));
    }

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, clamp(a, 0.0, 1.0));
    }

    function mix(c1, c2, t) {
        const k = clamp(t, 0.0, 1.0);
        return Qt.rgba(
            c1.r + (c2.r - c1.r) * k,
            c1.g + (c2.g - c1.g) * k,
            c1.b + (c2.b - c1.b) * k,
            c1.a + (c2.a - c1.a) * k
        );
    }

    function glassForElevation(level) {
        if (level <= 0)
            return bgGlass;
        if (level === 1)
            return bgGlassElevated;
        return Qt.rgba(1.0, 1.0, 1.0, isDark ? clamp(glassOpacity * 0.25, 0.10, 0.42) : clamp(glassOpacity * 0.68, 0.36, 0.90));
    }

    function setMode(nextMode) {
        if (nextMode !== "dark" && nextMode !== "light" && nextMode !== "auto")
            return;
        mode = nextMode;
        if (nextMode === "auto")
            _autoPrefersDark = _evaluateAutoDark();
    }

    function cycleMode() {
        if (mode === "dark")
            setMode("light");
        else if (mode === "light")
            setMode("auto");
        else
            setMode("dark");
    }

    function toggleTheme() {
        setMode(isDark ? "light" : "dark");
    }

    function setAccent(colorValue) {
        accentOverride = colorValue;
    }

    function resetAppearance() {
        mode = "dark";
        glassOpacity = 0.72;
        borderOpacity = 0.30;
        blurIntensity = 0.80;
        cornerRadius = 22;
        accentOverride = "transparent";
    }
}
