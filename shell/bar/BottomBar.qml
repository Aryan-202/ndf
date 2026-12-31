pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../assets"
import "../../components"
import "../../services"

// Floating Liquid Glass bottom taskbar / app dock anchored bottom-center.
Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
    // qmllint enable uncreatable-type
        id: dockWindow

        required property var modelData
        screen: modelData
        visible: ShellState.showBottomBar

        property string currentTime: Qt.formatTime(new Date(), "HH:mm")
        property string currentDate: Qt.formatDate(new Date(), "d MMM")
        property string lastLaunched: ""

        readonly property var pinnedApps: [
            {
                id: "terminal",
                label: "Terminal",
                icon: "terminal",
                cmd: "command -v \"$TERMINAL\" >/dev/null 2>&1 && \"$TERMINAL\" || command -v kitty >/dev/null 2>&1 && kitty || command -v alacritty >/dev/null 2>&1 && alacritty || command -v foot >/dev/null 2>&1 && foot || command -v konsole >/dev/null 2>&1 && konsole || x-terminal-emulator"
            },
            {
                id: "files",
                label: "Files",
                icon: "folder",
                cmd: "command -v dolphin >/dev/null 2>&1 && dolphin || command -v thunar >/dev/null 2>&1 && thunar || command -v nautilus >/dev/null 2>&1 && nautilus || xdg-open \"$HOME\""
            },
            {
                id: "browser",
                label: "Browser",
                icon: "globe",
                cmd: "command -v firefox >/dev/null 2>&1 && firefox || command -v chromium >/dev/null 2>&1 && chromium || command -v google-chrome >/dev/null 2>&1 && google-chrome || xdg-open https://"
            },
            {
                id: "code",
                label: "Code",
                icon: "code",
                cmd: "command -v codium >/dev/null 2>&1 && codium || command -v code >/dev/null 2>&1 && code || command -v kate >/dev/null 2>&1 && kate || true"
            },
            {
                id: "dashboard",
                label: "Settings",
                icon: "settings",
                cmd: ""
            }
        ]

        anchors {
            bottom: true
            left: true
            right: true
        }

        implicitHeight: 82
        exclusiveZone: visible ? 68 : 0
        color: "transparent"

        WlrLayershell.namespace: "ndf-bottombar"
        WlrLayershell.layer: WlrLayer.Top

        // Click-through mask around the floating capsule
        mask: Region {
            Region { item: dockPill }
        }

        Timer {
            interval: 1000
            repeat: true
            running: dockWindow.visible
            onTriggered: {
                const now = new Date();
                dockWindow.currentTime = Qt.formatTime(now, "HH:mm");
                dockWindow.currentDate = Qt.formatDate(now, "d MMM");
            }
        }

        GlassPanel {
            id: dockPill
            readonly property int verticalPad: 6
            readonly property int tileSize: height - verticalPad * 2 - 8 // 36px tile inside 56px dock

            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            anchors.horizontalCenter: parent.horizontalCenter
            height: 56
            radius: Math.min(Colors.cornerRadius + 5, height / 2)
            elevation: 2
            leftPadding: 10
            rightPadding: 14
            implicitWidth: dockRow.implicitWidth + leftPadding + rightPadding

            RowLayout {
                id: dockRow
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6

                // Left: App Launcher / Command Palette circular button
                // Background stays fixed strictly inside dock bounds; only inner icon scales on hover
                Item {
                    width: 38
                    height: 38
                    Layout.alignment: Qt.AlignVCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: ShellState.commandPaletteOpen
                            ? Colors.accentActiveCircle
                            : (launchMouse.containsMouse ? Qt.rgba(1.0, 1.0, 1.0, 0.22) : Qt.rgba(1.0, 1.0, 1.0, 0.14))
                        border.width: 1
                        border.color: ShellState.commandPaletteOpen ? Qt.rgba(1.0, 1.0, 1.0, 0.35) : Colors.borderGlassOuter
                        antialiasing: true

                        Behavior on color {
                            ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                        }

                        GlassIcon {
                            anchors.centerIn: parent
                            name: "search"
                            size: 17
                            color: "#FFFFFF"
                            scale: launchMouse.pressed ? 0.90 : (launchMouse.containsMouse ? 1.12 : 1.0)

                            Behavior on scale {
                                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                            }
                        }
                    }

                    MouseArea {
                        id: launchMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ShellState.toggleCommandPalette()
                    }
                }

                // Subtle divider
                Rectangle {
                    width: 1
                    height: 24
                    color: Qt.rgba(1.0, 1.0, 1.0, 0.20)
                    Layout.leftMargin: 3
                    Layout.rightMargin: 3
                    Layout.alignment: Qt.AlignVCenter
                }

                // Center: Pinned App Dock — background tile stays strictly inside dock borders;
                // only the inner GlassIcon magnifies slightly on hover
                Repeater {
                    model: dockWindow.pinnedApps

                    delegate: Item {
                        id: appItem
                        required property var modelData
                        readonly property bool isActive: (modelData.id === "dashboard" && ShellState.dashboardOpen)
                            || (dockWindow.lastLaunched === modelData.id)

                        width: dockPill.tileSize + 4
                        height: dockPill.tileSize + 8
                        Layout.alignment: Qt.AlignVCenter

                        Rectangle {
                            id: iconTile
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: 1
                            width: dockPill.tileSize
                            height: dockPill.tileSize
                            radius: Math.min(Colors.radiusSmall + 2, 12)
                            color: appMouse.containsMouse
                                ? Qt.rgba(1.0, 1.0, 1.0, 0.20)
                                : (appItem.isActive ? Qt.rgba(1.0, 1.0, 1.0, 0.14) : "transparent")
                            border.width: appMouse.containsMouse || appItem.isActive ? 1 : 0
                            border.color: Qt.rgba(1.0, 1.0, 1.0, 0.30)
                            antialiasing: true

                            Behavior on color {
                                ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                            }

                            GlassIcon {
                                anchors.centerIn: parent
                                name: appItem.modelData.icon
                                size: 19
                                color: Colors.textPrimary
                                scale: appMouse.pressed ? 0.90 : (appMouse.containsMouse ? 1.14 : 1.0)

                                Behavior on scale {
                                    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                                }
                            }
                        }

                        // Glowing active indicator dot neatly underneath tile
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 1
                            width: appItem.isActive ? 10 : 0
                            height: 3
                            radius: 1.5
                            color: Colors.accentActiveCircle
                            opacity: appItem.isActive ? 1.0 : 0.0

                            Behavior on width {
                                NumberAnimation { duration: Colors.animFast; easing.type: Easing.OutCubic }
                            }
                            Behavior on opacity {
                                NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                            }
                        }

                        MouseArea {
                            id: appMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (appItem.modelData.id === "dashboard") {
                                    ShellState.toggleDashboard(0);
                                } else {
                                    dockWindow.lastLaunched = appItem.modelData.id;
                                    Quickshell.execDetached(["sh", "-c", appItem.modelData.cmd]);
                                }
                            }
                        }
                    }
                }

                // Right divider
                Rectangle {
                    width: 1
                    height: 24
                    color: Qt.rgba(1.0, 1.0, 1.0, 0.20)
                    Layout.leftMargin: 3
                    Layout.rightMargin: 3
                    Layout.alignment: Qt.AlignVCenter
                }

                // Control Center quick button
                GlassButton {
                    iconName: "sliders"
                    iconSize: 16
                    subtle: !ShellState.controlCenterOpen
                    active: ShellState.controlCenterOpen
                    pill: true
                    implicitWidth: 36
                    implicitHeight: 36
                    horizontalPadding: 6
                    verticalPadding: 6
                    onClicked: ShellState.toggleControlCenter(0)
                }

                // Notification Bell with unread dot
                Item {
                    width: 36
                    height: 36
                    Layout.alignment: Qt.AlignVCenter

                    GlassButton {
                        anchors.fill: parent
                        iconName: NotificationService.dnd ? "bell-off" : "bell"
                        iconSize: 16
                        subtle: !(ShellState.controlCenterOpen && ShellState.controlCenterTab === 1)
                        active: ShellState.controlCenterOpen && ShellState.controlCenterTab === 1
                        pill: true
                        horizontalPadding: 6
                        verticalPadding: 6
                        onClicked: ShellState.toggleControlCenter(1)
                    }

                    Rectangle {
                        visible: NotificationService.unreadCount > 0
                        width: 6
                        height: 6
                        radius: 3
                        color: Colors.accentDanger
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.rightMargin: 6
                        anchors.topMargin: 6
                    }
                }

                // Compact tabular Clock & Date
                ColumnLayout {
                    spacing: 0
                    Layout.leftMargin: 4
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        text: dockWindow.currentTime
                        color: Colors.textPrimary
                        font.family: Fonts.mono
                        font.pixelSize: Fonts.sizeSmall + 1
                        font.weight: Fonts.weightBold
                        font.features: Fonts.tabularFeatures
                        Layout.alignment: Qt.AlignRight
                    }

                    Text {
                        text: dockWindow.currentDate
                        color: Colors.textMuted
                        font.family: Fonts.ui
                        font.pixelSize: Fonts.sizeMicro - 1
                        Layout.alignment: Qt.AlignRight
                    }
                }
            }
        }
    }
}
