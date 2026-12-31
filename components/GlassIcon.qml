import QtQuick
import QtQuick.Shapes
import "../assets"

// Self-contained vector icon component using inline Lucide 24x24 SVG path data
// rendered natively via QtQuick.Shapes. Requires zero external SVG files and zero icon fonts.
Item {
    id: root

    property string name: ""
    property int size: 18
    property color color: Colors.textPrimary
    property real strokeWidth: 2.0

    // Registry of inline 24x24 Lucide-style SVG path strings.
    // Entries with filled: true render solid silhouettes; others render crisp stroked icons.
    readonly property var _icons: ({
        // Connectivity
        "wifi": {
            d: "M12 20h.01 M2 8.82a15 15 0 0 1 20 0 M5 12.86a10 10 0 0 1 14 0 M8.5 16.43a5 5 0 0 1 7 0"
        },
        "wifi-medium": {
            d: "M12 20h.01 M5 12.86a10 10 0 0 1 14 0 M8.5 16.43a5 5 0 0 1 7 0"
        },
        "wifi-low": {
            d: "M12 20h.01 M8.5 16.43a5 5 0 0 1 7 0"
        },
        "wifi-off": {
            d: "M12 20h.01 M8.5 16.43a5 5 0 0 1 7 0 M2 2l20 20 M2 8.82a15 15 0 0 1 4.17-2.65 M10.66 5c4.01-.36 8.14.9 11.34 3.76 M16.85 11.25a10 10 0 0 1 2.22 1.68 M5 12.86a10 10 0 0 1 5.17-2.69"
        },
        "bluetooth": {
            d: "M7 7l10 10-5 5V2l5 5L7 17"
        },
        "bluetooth-connected": {
            d: "M7 7l10 10-5 5V2l5 5L7 17 M18 12h3 M3 12h3"
        },
        "bluetooth-off": {
            d: "M17 17l-5 5V12l-5 5 M2 2l20 20 M14.5 9.5L17 7l-5-5v4.5"
        },

        // Audio
        "volume-high": {
            d: "M11 4.7a.7.7 0 0 0-1.2-.5L6.4 7.4A1.4 1.4 0 0 1 5.4 7.8H3a1 1 0 0 0-1 1v6.4a1 1 0 0 0 1 1h2.4a1.4 1.4 0 0 1 1 .4l3.4 3.2a.7.7 0 0 0 1.2-.5z M16 9a5 5 0 0 1 0 6 M19.36 18.36a9 9 0 0 0 0-12.72"
        },
        "volume-low": {
            d: "M11 4.7a.7.7 0 0 0-1.2-.5L6.4 7.4A1.4 1.4 0 0 1 5.4 7.8H3a1 1 0 0 0-1 1v6.4a1 1 0 0 0 1 1h2.4a1.4 1.4 0 0 1 1 .4l3.4 3.2a.7.7 0 0 0 1.2-.5z M16 9a5 5 0 0 1 0 6"
        },
        "volume-mute": {
            d: "M11 4.7a.7.7 0 0 0-1.2-.5L6.4 7.4A1.4 1.4 0 0 1 5.4 7.8H3a1 1 0 0 0-1 1v6.4a1 1 0 0 0 1 1h2.4a1.4 1.4 0 0 1 1 .4l3.4 3.2a.7.7 0 0 0 1.2-.5z"
        },
        "volume-off": {
            d: "M11 4.7a.7.7 0 0 0-1.2-.5L6.4 7.4A1.4 1.4 0 0 1 5.4 7.8H3a1 1 0 0 0-1 1v6.4a1 1 0 0 0 1 1h2.4a1.4 1.4 0 0 1 1 .4l3.4 3.2a.7.7 0 0 0 1.2-.5z M22 9l-6 6 M16 9l6 6"
        },

        // Power & Battery
        "battery": {
            d: "M4 7h12a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2z M22 11v2"
        },
        "battery-charging": {
            d: "M15 7h1a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2h-2 M6 7H4a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2h1 M11 7l-3 5h4l-3 5 M22 11v2"
        },
        "power": {
            d: "M12 2v10 M18.4 6.6a9 9 0 1 1-12.77.04"
        },

        // Display & Theme
        "brightness": {
            d: "M12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8z M12 2v2 M12 20v2 M4.93 4.93l1.41 1.41 M17.66 17.66l1.41 1.41 M2 12h2 M20 12h2 M6.34 17.66l-1.41 1.41 M19.07 4.93l-1.41 1.41"
        },
        "sun": {
            d: "M12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8z M12 2v2 M12 20v2 M4.93 4.93l1.41 1.41 M17.66 17.66l1.41 1.41 M2 12h2 M20 12h2 M6.34 17.66l-1.41 1.41 M19.07 4.93l-1.41 1.41"
        },
        "moon": {
            d: "M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9z"
        },
        "monitor": {
            d: "M4 3h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2z M8 21h8 M12 17v4"
        },

        // Notifications
        "bell": {
            d: "M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9 M10.3 21a1.94 1.94 0 0 0 3.4 0"
        },
        "bell-off": {
            d: "M8.7 3A6 6 0 0 1 18 8a21.3 21.3 0 0 0 .6 5 M17 17H3s3-2 3-9a4.67 4.67 0 0 1 .3-1.7 M10.3 21a1.94 1.94 0 0 0 3.4 0 M2 2l20 20"
        },

        // Media
        "play": {
            d: "M6 4l14 8-14 8V4z",
            filled: true
        },
        "pause": {
            d: "M6 4h4v16H6z M14 4h4v16h-4z",
            filled: true
        },
        "next": {
            d: "M5 4l10 8-10 8V4z M19 5v14"
        },
        "prev": {
            d: "M19 20L9 12l10-8v16z M5 19V5"
        },
        "music": {
            d: "M9 18V5l12-2v13 M9 18a3 3 0 1 1-6 0a3 3 0 1 1 6 0z M21 16a3 3 0 1 1-6 0a3 3 0 1 1 6 0z"
        },

        // System & UI
        "search": {
            d: "M11 3a8 8 0 1 0 0 16a8 8 0 1 0 0-16z M21 21l-4.3-4.3"
        },
        "settings": {
            d: "M12 9a3 3 0 1 0 0 6a3 3 0 1 0 0-6z M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09a1.65 1.65 0 0 0-1-1.51 1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09a1.65 1.65 0 0 0 1.51-1 1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9c.26.6.77 1.02 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"
        },
        "sliders": {
            d: "M4 21v-7 M4 10V3 M12 21v-9 M12 8V3 M20 21v-5 M20 12V3 M1 14h6 M9 8h6 M17 16h6"
        },
        "cpu": {
            d: "M6 4h12a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2z M9 9h6v6H9z M9 1v3 M15 1v3 M9 20v3 M15 20v3 M20 9h3 M20 14h3 M1 9h3 M1 14h3"
        },
        "memory": {
            d: "M6 19v-3 M10 19v-3 M14 19v-3 M18 19v-3 M8 11V9 M16 11V9 M12 11V9 M2 15h20 M2 7a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V7z"
        },
        "disk": {
            d: "M22 12H2 M5.45 5.11L2 12v6a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-6l-3.45-6.89A2 2 0 0 0 16.76 4H7.24a2 2 0 0 0-1.79 1.11z M6 16h.01 M10 16h.01"
        },
        "network": {
            d: "M12 20h.01 M2 8.82a15 15 0 0 1 20 0 M5 12.86a10 10 0 0 1 14 0 M8.5 16.43a5 5 0 0 1 7 0"
        },
        "close": {
            d: "M18 6L6 18 M6 6l12 12"
        },
        "check": {
            d: "M20 6L9 17l-5-5"
        },
        "chevron-right": {
            d: "M9 18l6-6-6-6"
        },
        "chevron-down": {
            d: "M6 9l6 6 6-6"
        },
        "keyboard": {
            d: "M4 4h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2z M6 8h.01 M10 8h.01 M14 8h.01 M18 8h.01 M8 12h.01 M12 12h.01 M16 12h.01 M7 16h10"
        },
        "trash": {
            d: "M3 6h18 M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6 M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2 M10 11v6 M14 11v6"
        },
        "refresh": {
            d: "M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8 M21 3v5h-5 M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16 M8 16H3v5"
        },
        "layout": {
            d: "M3 3h7v7H3z M14 3h7v7h-7z M14 14h7v7h-7z M3 14h7v7H3z"
        },
        "terminal": {
            d: "M4 17l6-6-6-6 M12 19h8"
        },
        "folder": {
            d: "M4 20h16a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.93a2 2 0 0 1-1.66-.9l-.82-1.2A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13c0 1.1.9 2 2 2z"
        },
        "globe": {
            d: "M12 2a10 10 0 1 0 0 20a10 10 0 1 0 0-20z M2 12h20 M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"
        },
        "code": {
            d: "M16 18l6-6-6-6 M8 6l-6 6 6 6"
        },
        "lock": {
            d: "M5 11h14a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2z M7 11V7a5 5 0 0 1 10 0v4"
        },
        "camera": {
            d: "M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3l-2.5-3z M12 10a3 3 0 1 0 0 6a3 3 0 1 0 0-6z"
        },
        "airplane": {
            d: "M17.8 19.2L16 11l3.5-3.5C21 6 21.5 4 21 3c-1-.5-3 0-4.5 1.5L13 8 4.8 6.2c-.5-.1-.9.1-1.1.5l-.3.5c-.2.5-.1 1 .3 1.3L9 12l-2 3H4l-1 1 3 2 2 3 1-1v-3l3-2 3.5 5.3c.3.4.8.5 1.3.3l.5-.2c.4-.3.6-.7.5-1.2z"
        },
        "hotspot": {
            d: "M12 12a1 1 0 1 0 0 .01 M16.24 7.76a6 6 0 0 1 0 8.49 M7.76 16.24a6 6 0 0 1 0-8.49 M19.07 4.93a10 10 0 0 1 0 14.14 M4.93 19.07a10 10 0 0 1 0-14.14"
        },
        "airplay": {
            d: "M5 17H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2h-1 M12 15l5 6H7l5-6z"
        }
    })

    readonly property var _entry: _icons[name] || null
    readonly property string pathData: _entry ? _entry.d : ""
    readonly property bool isFilled: _entry ? Boolean(_entry.filled) : false

    implicitWidth: size
    implicitHeight: size
    visible: pathData.length > 0

    Shape {
        id: vectorShape
        width: 24
        height: 24
        anchors.centerIn: parent
        scale: root.size / 24.0
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.isFilled ? "transparent" : root.color
            fillColor: root.isFilled ? root.color : "transparent"
            strokeWidth: root.isFilled ? 0 : root.strokeWidth
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            Behavior on strokeColor {
                ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
            }

            Behavior on fillColor {
                ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
            }

            PathSvg {
                path: root.pathData
            }
        }
    }
}
