import QtQuick
import QtQuick.Layouts
import "../assets"

// Interactive glass button / pill with spring-like press feedback, optional SVG icon, and toggle state.
Item {
    id: root

    property string text: ""
    property url iconSource: ""
    property int iconSize: 16
    property color iconColor: active ? Colors.textOnAccent : Colors.textPrimary
    property color textColor: active ? Colors.textOnAccent : Colors.textPrimary

    property bool active: false
    property bool checkable: false
    property bool pill: false
    property bool subtle: false
    property int radius: pill ? Colors.radiusPill : Colors.radiusMedium
    property int horizontalPadding: text.length > 0 ? 12 : 8
    property int verticalPadding: 7
    property int spacing: 7

    signal clicked()
    signal rightClicked()

    implicitWidth: Math.max(implicitHeight, row.implicitWidth + horizontalPadding * 2)
    implicitHeight: Math.max(row.implicitHeight + verticalPadding * 2, 32)
    opacity: enabled ? 1.0 : 0.45

    readonly property bool hovered: mouseArea.containsMouse
    readonly property bool pressed: mouseArea.pressed

    readonly property color _bgColor: {
        if (active)
            return pressed
                ? Colors.mix(Colors.accentPrimary, "#000000", 0.14)
                : (hovered ? Colors.mix(Colors.accentPrimary, "#ffffff", 0.10) : Colors.accentPrimary);
        if (pressed)
            return Colors.bgGlassElevated;
        if (hovered)
            return Colors.bgGlassHover;
        return subtle ? "transparent" : Colors.bgGlassSubtle;
    }

    readonly property color _borderColor: {
        if (active)
            return Colors.alpha(Colors.accentPrimary, 0.75);
        if (hovered)
            return Colors.borderGlassStrong;
        return subtle ? "transparent" : Colors.borderGlass;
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
                visible: root.iconSource.toString().length > 0
                source: root.iconSource
                size: root.iconSize
                color: root.iconColor
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                visible: root.text.length > 0
                text: root.text
                color: root.textColor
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
