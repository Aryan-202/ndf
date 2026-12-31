pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../../assets"
import "../../components"
import "../../services"

// Dashboard Tab 4: Hyprland keybindings cheatsheet (live via hyprctl binds -j with ndf fallback).
ColumnLayout {
    id: root

    spacing: 10

    onVisibleChanged: {
        if (visible)
            SystemStats.refreshKeybinds();
    }

    Component.onCompleted: {
        if (visible)
            SystemStats.refreshKeybinds();
    }

    RowLayout {
        Layout.fillWidth: true
        Text {
            text: "Active Keybindings"
            color: Colors.textSecondary
            font.family: Fonts.ui
            font.pixelSize: Fonts.sizeSmall
            font.weight: Fonts.weightSemiBold
            Layout.fillWidth: true
        }
        GlassButton {
            text: "Reload"
            iconName: "refresh"
            iconSize: 13
            subtle: true
            pill: true
            horizontalPadding: 10
            verticalPadding: 4
            implicitHeight: 26
            onClicked: SystemStats.refreshKeybinds()
        }
    }

    GridView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 260
        cellWidth: Math.floor(width / 2)
        cellHeight: 46
        clip: true
        model: SystemStats.keybindsModel

        delegate: Item {
            id: kbCell
            required property string combo
            required property string action
            width: GridView.view.cellWidth
            height: GridView.view.cellHeight

            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                radius: Colors.radiusSmall
                color: Colors.bgGlassSubtle
                border.width: 1
                border.color: Colors.borderGlass

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Rectangle {
                        radius: 6
                        color: Colors.bgGlassActive
                        border.width: 1
                        border.color: Colors.borderAccent
                        implicitWidth: comboText.implicitWidth + 12
                        implicitHeight: 22

                        Text {
                            id: comboText
                            anchors.centerIn: parent
                            text: kbCell.combo
                            color: Colors.accentPrimary
                            font.family: Fonts.mono
                            font.pixelSize: Fonts.sizeMicro
                            font.weight: Fonts.weightBold
                        }
                    }

                    Text {
                        text: kbCell.action
                        color: Colors.textSecondary
                        font.family: Fonts.ui
                        font.pixelSize: Fonts.sizeSmall
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }
}
