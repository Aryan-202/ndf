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

    // Schedule used when mode === "auto" (mirrors themes/auto.nix)
    property int autoDarkStartHour: 19
    property int autoLightStartHour: 7

    // Internal clock-evaluated dark flag for "auto" mode
    property bool _autoPrefersDark: _evaluateAutoDark()

    // Effective mode boolean (writable alias helper via setMode/toggleTheme)
    readonly property bool isDark: mode === "auto" ? _autoPrefersDark : (mode === "dark")

    // Live customizable glass appearance parameters (wired to Settings sliders)
    property real glassOpacity: 0.62          // 0.20 .. 0.95
    property real borderOpacity: 0.16         // 0.04 .. 0.40
    property real blurIntensity: 0.75         // 0.00 .. 1.00 (hint for compositor/effects)
    property int cornerRadius: 16             // 4 .. 28
    property color accentOverride: "transparent"

    readonly property bool hasAccentOverride: accentOverride.a > 0

    // Standard radii derived from base cornerRadius
    readonly property int radiusSmall: Math.max(6, Math.round(cornerRadius * 0.5))
    readonly property int radiusMedium: Math.max(8, Math.round(cornerRadius * 0.75))
    readonly property int radiusLarge: cornerRadius
    readonly property int radiusXLarge: cornerRadius + 6
    readonly property int radiusPill: 999

    // Standard motion tokens (ms) — spring-like feel, low idle cost
    readonly property int animFast: 150
    readonly property int animNormal: 220
    readonly property int animSlow: 280
    readonly property int animEasing: Easing.OutCubic

    // -------------------------------------------------------------------------
    // Base Palettes (synced with themes/dark.nix & themes/light.nix)
    // -------------------------------------------------------------------------
    readonly property color _darkBase: "#11111b"
    readonly property color _darkBg: "#1e1e2e"
    readonly property color _darkBgAlt: "#181825"
    readonly property color _darkSurface: "#313244"
    readonly property color _darkSurfaceHover: "#45475a"
    readonly property color _darkBorder: "#585b70"
    readonly property color _darkTextPrimary: "#cdd6f4"
    readonly property color _darkTextSecondary: "#bac2de"
    readonly property color _darkTextMuted: "#a6adc8"
    readonly property color _darkAccent: "#89b4fa"
    readonly property color _darkSuccess: "#a6e3a1"
    readonly property color _darkWarning: "#f9e2af"
    readonly property color _darkDanger: "#f38ba8"

    readonly property color _lightBase: "#eff1f5"
    readonly property color _lightBg: "#eff1f5"
    readonly property color _lightBgAlt: "#e6e9ef"
    readonly property color _lightSurface: "#ccd0da"
    readonly property color _lightSurfaceHover: "#bcc0cc"
    readonly property color _lightBorder: "#acb0be"
    readonly property color _lightTextPrimary: "#4c4f69"
    readonly property color _lightTextSecondary: "#5c5f77"
    readonly property color _lightTextMuted: "#6c6f85"
    readonly property color _lightAccent: "#1e66f5"
    readonly property color _lightSuccess: "#40a02b"
    readonly property color _lightWarning: "#df8e1d"
    readonly property color _lightDanger: "#d20f39"

    // -------------------------------------------------------------------------
    // Neon Glass Design Tokens (primary API)
    // -------------------------------------------------------------------------
    readonly property color bgBase: isDark ? _darkBase : _lightBase

    readonly property color bgGlass: isDark
        ? alpha("#161726", clamp(glassOpacity, 0.15, 0.95))
        : alpha("#f5f7fc", clamp(glassOpacity + 0.16, 0.25, 0.96))

    readonly property color bgGlassHover: isDark
        ? alpha("#282a3e", clamp(glassOpacity + 0.12, 0.22, 0.96))
        : alpha("#ffffff", clamp(glassOpacity + 0.24, 0.35, 0.98))

    readonly property color bgGlassElevated: isDark
        ? alpha("#202236", clamp(glassOpacity + 0.18, 0.28, 0.96))
        : alpha("#ffffff", clamp(glassOpacity + 0.28, 0.40, 0.98))

    readonly property color bgGlassSubtle: isDark
        ? alpha("#ffffff", 0.05)
        : alpha("#1e2030", 0.04)

    readonly property color bgGlassActive: isDark
        ? alpha(accentPrimary, 0.20)
        : alpha(accentPrimary, 0.14)

    readonly property color borderGlass: isDark
        ? alpha("#ffffff", clamp(borderOpacity, 0.04, 0.45))
        : alpha("#1e2030", clamp(borderOpacity * 0.75, 0.04, 0.35))

    readonly property color borderGlassStrong: isDark
        ? alpha("#ffffff", clamp(borderOpacity + 0.12, 0.12, 0.55))
        : alpha("#1e2030", clamp(borderOpacity + 0.08, 0.10, 0.45))

    readonly property color borderAccent: isDark
        ? alpha(accentPrimary, 0.55)
        : alpha(accentPrimary, 0.45)

    // Specular edge sheen & drop shadow tokens
    readonly property color specularTop: isDark
        ? alpha("#ffffff", 0.22)
        : alpha("#ffffff", 0.75)

    readonly property color specularBottom: isDark
        ? alpha("#ffffff", 0.02)
        : alpha("#1e2030", 0.06)

    readonly property color innerSheenTop: isDark
        ? alpha("#ffffff", 0.08)
        : alpha("#ffffff", 0.45)

    readonly property color innerSheenBottom: isDark
        ? alpha("#000000", 0.08)
        : alpha("#1e2030", 0.03)

    readonly property color shadowColor: isDark
        ? alpha("#000000", 0.48)
        : alpha("#1e2030", 0.16)

    // Typography colors
    readonly property color textPrimary: isDark ? _darkTextPrimary : _lightTextPrimary
    readonly property color textSecondary: isDark ? _darkTextSecondary : _lightTextSecondary
    readonly property color textMuted: isDark ? _darkTextMuted : _lightTextMuted
    readonly property color textOnAccent: isDark ? "#11111b" : "#eff1f5"

    // Accent & semantic status colors
    readonly property color accentPrimary: hasAccentOverride
        ? accentOverride
        : (isDark ? _darkAccent : _lightAccent)
    readonly property color accentSuccess: isDark ? _darkSuccess : _lightSuccess
    readonly property color accentWarning: isDark ? _darkWarning : _lightWarning
    readonly property color accentDanger: isDark ? _darkDanger : _lightDanger

    // Scrim for modal overlays (Command Palette, drawers)
    readonly property color scrim: isDark
        ? alpha("#0a0a12", 0.42)
        : alpha("#dce0e8", 0.40)

    // -------------------------------------------------------------------------
    // Backward-Compatible Aliases (preserves original ndf API)
    // -------------------------------------------------------------------------
    readonly property color bg: isDark ? _darkBg : _lightBg
    readonly property color bgAlt: isDark ? _darkBgAlt : _lightBgAlt
    readonly property color surface: isDark ? _darkSurface : _lightSurface
    readonly property color surfaceHover: isDark ? _darkSurfaceHover : _lightSurfaceHover
    readonly property color border: isDark ? _darkBorder : _lightBorder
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

    // -------------------------------------------------------------------------
    // Helpers
    // -------------------------------------------------------------------------
    function _evaluateAutoDark() {
        var hour = new Date().getHours();
        return hour >= autoDarkStartHour || hour < autoLightStartHour;
    }

    function clamp(value, minVal, maxVal) {
        return Math.max(minVal, Math.min(maxVal, value));
    }

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, clamp(a, 0.0, 1.0));
    }

    function mix(c1, c2, t) {
        var k = clamp(t, 0.0, 1.0);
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
        return bgGlassHover;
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
        glassOpacity = 0.62;
        borderOpacity = 0.16;
        blurIntensity = 0.75;
        cornerRadius = 16;
        accentOverride = "transparent";
    }
}
