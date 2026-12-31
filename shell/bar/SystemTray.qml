pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import "../../assets"
import "../../components"
import "../../services"

// Right floating glass pill housing StatusNotifier tray icons,
// self-contained GlassIcon status indicators, battery, and theme toggle.
GlassPanel {
    id: root

    property int barHeight: 38
    property var hostWindow: null

    readonly property bool hasBattery: UPower.displayDevice && UPower.displayDevice.isPresent
    readonly property int batteryPercent: hasBattery ? Math.round(UPower.displayDevice.percentage * 100) : 0
    readonly property bool isCharging: hasBattery && (UPower.displayDevice.state === UPowerDeviceState.Charging || UPower.displayDevice.state === UPowerDeviceState.FullyCharged)
    readonly property bool hasTrayItems: SystemTray.items && SystemTray.items.values.length > 0

    radius: Colors.radiusPill
    elevation: 1
    leftPadding: 10
    rightPadding: 10
    topPadding: 0
    bottomPadding: 0
    implicitHeight: barHeight
    implicitWidth: row.implicitWidth + leftPadding + rightPadding

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4

        // External StatusNotifier system tray icons
        Repeater {
            model: SystemTray.items

            delegate: Item {
                id: trayItem
                required property var modelData
                width: 24
                height: 24
                Layout.alignment: Qt.AlignVCenter

                Image {
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    source: trayItem.modelData ? trayItem.modelData.icon : ""
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: function(mouse) {
                        if (!trayItem.modelData)
                            return;
                        if (mouse.button === Qt.LeftButton)
                            trayItem.modelData.activate();
                        else if (mouse.button === Qt.MiddleButton)
                            trayItem.modelData.secondaryActivate();
                        else if (mouse.button === Qt.RightButton && root.hostWindow)
                            trayItem.modelData.display(root.hostWindow, Math.round(trayItem.mapToItem(null, 0, 0).x), root.barHeight + 8);
                    }
                }
            }
        }

        // Subtle divider between external tray icons and system status pills
        Rectangle {
            visible: root.hasTrayItems
            width: 1
            height: 16
            color: Colors.borderGlass
            Layout.leftMargin: 3
            Layout.rightMargin: 3
            Layout.alignment: Qt.AlignVCenter
        }

        // Wi-Fi quick icon
        GlassButton {
            subtle: true
            pill: true
            horizontalPadding: 7
            verticalPadding: 5
            implicitHeight: 28
            iconSize: 15
            iconName: Assets.wifiIconForStrength(NetworkService.strength, NetworkService.wifiEnabled || NetworkService.isEthernet)
            iconColor: {
                if (NetworkService.connected)
                    return Colors.textPrimary;
                if (NetworkService.wifiEnabled)
                    return Colors.accentWarning;
                return Colors.textMuted;
            }
            onClicked: NetworkService.toggleWifi()
        }

        // Bluetooth quick icon
        GlassButton {
            subtle: true
            pill: true
            horizontalPadding: 7
            verticalPadding: 5
            implicitHeight: 28
            iconSize: 15
            iconName: Assets.bluetoothIcon(BluetoothService.enabled, BluetoothService.connected)
            iconColor: {
                if (BluetoothService.connected)
                    return Colors.accentPrimary;
                if (BluetoothService.enabled)
                    return Colors.textPrimary;
                return Colors.textMuted;
            }
            onClicked: BluetoothService.toggle()
        }

        // Sound quick icon + wheel volume control
        Item {
            implicitWidth: soundBtn.implicitWidth
            implicitHeight: 28
            Layout.alignment: Qt.AlignVCenter

            GlassButton {
                id: soundBtn
                anchors.fill: parent
                subtle: true
                pill: true
                horizontalPadding: 7
                verticalPadding: 5
                iconSize: 15
                iconName: Assets.volumeIcon(AudioService.volumePercent, AudioService.muted)
                iconColor: AudioService.muted ? Colors.accentDanger : Colors.textPrimary
                onClicked: AudioService.toggleMute()
            }

            WheelHandler {
                onWheel: function(event) {
                    AudioService.adjustVolume(event.angleDelta.y > 0 ? 0.05 : -0.05);
                }
            }
        }

        // Battery indicator (auto-shown on laptops via UPower)
        RowLayout {
            visible: root.hasBattery
            spacing: 4
            Layout.leftMargin: 4
            Layout.rightMargin: 2
            Layout.alignment: Qt.AlignVCenter

            GlassIcon {
                name: Assets.batteryIcon(root.isCharging)
                size: 16
                color: {
                    if (root.isCharging) return Colors.accentSuccess;
                    if (root.batteryPercent <= 15) return Colors.accentDanger;
                    if (root.batteryPercent <= 30) return Colors.accentWarning;
                    return Colors.textPrimary;
                }
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: root.batteryPercent + "%"
                color: root.batteryPercent <= 15 && !root.isCharging ? Colors.accentDanger : Colors.textPrimary
                font.family: Fonts.mono
                font.pixelSize: Fonts.sizeSmall
                font.weight: Fonts.weightMedium
                font.features: Fonts.tabularFeatures
                Layout.alignment: Qt.AlignVCenter
            }
        }

        Rectangle {
            width: 1
            height: 16
            color: Colors.borderGlass
            Layout.leftMargin: 3
            Layout.rightMargin: 3
            Layout.alignment: Qt.AlignVCenter
        }

        // Theme toggle pill (Left-click: Dark/Light, Right-click: cycle Dark -> Light -> Auto)
        Rectangle {
            width: 26
            height: 26
            radius: 13
            color: themeMouse.containsMouse ? Colors.bgGlassHover : "transparent"
            Layout.alignment: Qt.AlignVCenter

            Behavior on color {
                ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
            }

            GlassIcon {
                anchors.centerIn: parent
                name: Assets.themeIcon(Colors.isDark)
                size: 15
                color: Colors.isDark ? Colors.accentWarning : Colors.accentPrimary
            }

            MouseArea {
                id: themeMouse
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: function(mouse) {
                    if (mouse.button === Qt.RightButton)
                        Colors.cycleMode();
                    else
                        Colors.toggleTheme();
                }
            }
        }

        // Control Center & Notification Center toggle pill
        Item {
            width: 28
            height: 26
            Layout.alignment: Qt.AlignVCenter

            Rectangle {
                anchors.fill: parent
                radius: 13
                color: ShellState.controlCenterOpen
                    ? Qt.rgba(1.0, 1.0, 1.0, 0.28)
                    : (ccMouse.containsMouse ? Qt.rgba(1.0, 1.0, 1.0, 0.18) : "transparent")
                border.width: ShellState.controlCenterOpen ? 1 : 0
                border.color: Qt.rgba(1.0, 1.0, 1.0, 0.40)

                Behavior on color {
                    ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                }

                GlassIcon {
                    anchors.centerIn: parent
                    name: "sliders"
                    size: 14
                    color: Colors.textPrimary
                }
            }

            // Unread notification / DND indicator dot
            Rectangle {
                visible: NotificationService.unreadCount > 0 || NotificationService.dnd
                width: 6
                height: 6
                radius: 3
                color: NotificationService.unreadCount > 0 ? Colors.accentDanger : Colors.accentWarning
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.rightMargin: 2
                anchors.topMargin: 2
            }

            MouseArea {
                id: ccMouse
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: function(mouse) {
                    // Left-click toggles Controls tab; Right-click opens Alerts/Notifications tab
                    ShellState.toggleControlCenter(mouse.button === Qt.RightButton ? 1 : 0);
                }
            }
        }
    }
}
