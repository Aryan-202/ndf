import QtQuick
import QtQuick.Layouts
import "../assets"

// Liquid Glass button / tab pill with crystal hover/active states and guaranteed readable text.
// Idle: transparent (or subtle glass) | Hover: white 0.18 sheen | Active: white 0.28 + 0.40 rim.
Item {
    id: root

    property string text: ""
    property string iconName: ""
    property int iconSize: 16
    property bool active: false
    property bool checkable: false
    property bool pill: false
    property bool subtle: false
    property bool useAccentCircle: false
    property color accentColor: Colors.accentActiveCircle
    property color iconColor: (active || hovered || pressed) ? Colors.textPrimary : Colors.textSecondary
    property color textColor: (active || hovered || pressed) ? Colors.textPrimary : Colors.textSecondary

    property int radius: pill ? Colors.radiusPill : Colors.radiusMedium
    property int horizontalPadding: text.length > 0 ? 12 : 8
    property int verticalPadding: 6
    property int spacing: 7

    signal clicked()
    signal rightClicked()

    implicitWidth: Math.max(implicitHeight, row.implicitWidth + horizontalPadding * 2)
    implicitHeight: Math.max(row.implicitHeight + verticalPadding * 2, 32)
    opacity: enabled ? 1.0 : 0.42

    readonly property bool hovered: mouseArea.containsMouse
    readonly property bool pressed: mouseArea.pressed

    readonly property color _bgColor: {
        if (useAccentCircle && active)
            return pressed
                ? Colors.mix(accentColor, "#000000", 0.12)
                : (hovered ? Colors.mix(accentColor, "#ffffff", 0.12) : accentColor);
        if (pressed)
            return Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.34) : Qt.rgba(0.08, 0.09, 0.12, 0.16);
        if (active)
            return Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.28) : Qt.rgba(1.0, 1.0, 1.0, 0.88);
        if (hovered)
            return Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.18) : Qt.rgba(1.0, 1.0, 1.0, 0.65);
        return subtle ? "transparent" : Colors.bgGlassSubtle;
    }

    readonly property color _borderColor: {
        if (useAccentCircle && active)
            return Qt.rgba(1.0, 1.0, 1.0, 0.35);
        if (active)
            return Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.40) : Qt.rgba(0.08, 0.09, 0.12, 0.20);
        if (hovered)
            return Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.26) : Qt.rgba(0.08, 0.09, 0.12, 0.14);
        return subtle ? "transparent" : Colors.borderGlassOuter;
    }

    scale: pressed && enabled ? 0.96 : 1.0

    Behavior on scale {
        NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
        NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root._bgColor
        border.width: 1
        border.color: root._borderColor
        antialiasing: true

        Behavior on color {
            ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }
        Behavior on border.color {
            ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: root.spacing

            GlassIcon {
                visible: root.iconName.length > 0
                name: root.iconName
                size: root.iconSize
                color: (root.useAccentCircle && root.active) ? "#FFFFFF" : root.iconColor
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                visible: root.text.length > 0
                text: root.text
                color: (root.useAccentCircle && root.active) ? "#FFFFFF" : root.textColor
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeBody
                font.weight: root.active ? Fonts.weightSemiBold : Fonts.weightMedium
                verticalAlignment: Text.AlignVCenter
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: function(mouse) {
            if (mouse.button === Qt.RightButton) {
                root.rightClicked();
                return;
            }
            if (root.checkable)
                root.active = !root.active;
            root.clicked();
        }
    }
}
