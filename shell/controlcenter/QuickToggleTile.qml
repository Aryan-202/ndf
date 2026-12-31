import QtQuick
import QtQuick.Layouts
import "../../assets"
import "../../components"

// Compact Neon Glass toggle tile used in the Control Center quick-toggle grid.
Item {
    id: root

    property string title: ""
    property string subtitle: ""
    property string iconName: ""
    property bool active: false
    property color badgeColor: Colors.accentPrimary

    signal clicked()
    signal rightClicked()

    implicitWidth: 168
    implicitHeight: 62

    scale: tileMouse.pressed ? 0.97 : 1.0

    Behavior on scale {
        NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
    }

    Rectangle {
        anchors.fill: parent
        radius: Colors.radiusMedium
        color: {
            if (root.active)
                return tileMouse.containsMouse
                    ? Colors.alpha(root.badgeColor, 0.28)
                    : Colors.alpha(root.badgeColor, 0.20);
            return tileMouse.containsMouse ? Colors.bgGlassHover : Colors.bgGlassSubtle;
        }
        border.width: 1
        border.color: {
            if (root.active)
                return Colors.alpha(root.badgeColor, 0.55);
            return tileMouse.containsMouse ? Colors.borderGlassStrong : Colors.borderGlass;
        }
        antialiasing: true

        Behavior on color {
            ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }
        Behavior on border.color {
            ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 10

            // Icon pill
            Rectangle {
                width: 34
                height: 34
                radius: 17
                color: root.active
                    ? root.badgeColor
                    : (Colors.isDark ? Colors.alpha("#ffffff", 0.08) : Colors.alpha("#1e2030", 0.08))
                Layout.alignment: Qt.AlignVCenter

                Behavior on color {
                    ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                }

                GlassIcon {
                    anchors.centerIn: parent
                    visible: root.iconName.length > 0
                    name: root.iconName
                    size: 16
                    color: root.active ? Colors.textOnAccent : Colors.textPrimary
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    text: root.title
                    color: Colors.textPrimary
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeBody
                    font.weight: Fonts.weightSemiBold
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: root.subtitle
                    color: root.active ? Colors.textSecondary : Colors.textMuted
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeMicro + 1
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }
    }

    MouseArea {
        id: tileMouse
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: function(mouse) {
            if (mouse.button === Qt.RightButton)
                root.rightClicked();
            else
                root.clicked();
        }
    }
}
