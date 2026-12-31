pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../assets"
import "../../components"
import "../../services"
import "../notifications"

// Liquid Glass modular bento Control Center & Notification Center drawer.
// qmllint disable uncreatable-type
PanelWindow {
// qmllint enable uncreatable-type
    id: drawerWindow

    visible: ShellState.controlCenterOpen
    color: "transparent"
    exclusiveZone: 0

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.namespace: "ndf-controlcenter"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    // Mark notifications read when viewing Alerts tab
    Connections {
        target: ShellState
        function onControlCenterOpenChanged() {
            if (ShellState.controlCenterOpen && ShellState.controlCenterTab === 1)
                NotificationService.markAllRead();
        }
        function onControlCenterTabChanged() {
            if (ShellState.controlCenterOpen && ShellState.controlCenterTab === 1)
                NotificationService.markAllRead();
        }
    }

    // Reusable inline circular connectivity toggle
    component CircleToggle: Item {
        id: circleRoot
        property string iconName: ""
        property bool active: false
        property color activeColor: Colors.accentActiveCircle
        signal clicked()

        width: 48
        height: 48
        scale: cMouse.pressed ? 0.92 : (cMouse.containsMouse ? 1.05 : 1.0)

        Behavior on scale {
            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: circleRoot.active
                ? circleRoot.activeColor
                : (cMouse.containsMouse
                    ? Qt.rgba(1.0, 1.0, 1.0, 0.24)
                    : (Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.16) : Qt.rgba(0.08, 0.09, 0.12, 0.10)))
            border.width: 1
            border.color: circleRoot.active ? Qt.rgba(1.0, 1.0, 1.0, 0.35) : Colors.borderGlassOuter
            antialiasing: true

            Behavior on color {
                ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
            }

            GlassIcon {
                anchors.centerIn: parent
                name: circleRoot.iconName
                size: 19
                color: circleRoot.active ? "#FFFFFF" : Colors.textPrimary
            }
        }

        MouseArea {
            id: cMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: circleRoot.clicked()
        }
    }

    // Click-outside transparent backdrop
    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.closeControlCenter()
    }

    // Outer floating Liquid Glass Control Center shell
    GlassPanel {
        id: panel
        width: 432
        radius: Colors.radiusXLarge
        elevation: 2
        padding: 16
        anchors.top: parent.top
        anchors.topMargin: 56
        anchors.right: parent.right
        anchors.rightMargin: 14
        implicitHeight: Math.min(drawerWindow.height - 84, contentCol.implicitHeight + topPadding + bottomPadding)

        MouseArea { anchors.fill: parent; z: -1 }

        ColumnLayout {
            id: contentCol
            width: parent.width
            spacing: 14

            // Top equal-thirds segmented pill bar with smooth sliding active glass pill
            Rectangle {
                id: segBar
                Layout.fillWidth: true
                height: 36
                radius: height / 2
                color: Colors.bgGlassSubtle
                border.width: 1
                border.color: Colors.borderGlassOuter

                readonly property int currentTabIndex: ShellState.dashboardOpen
                    ? 2
                    : (ShellState.controlCenterTab === 1 ? 1 : 0)
                readonly property real tabWidth: Math.max(0, (width - 6) / 3)

                // Sliding active frosted glass pill
                Rectangle {
                    id: activeTabPill
                    y: 3
                    x: 3 + segBar.currentTabIndex * segBar.tabWidth
                    width: segBar.tabWidth
                    height: segBar.height - 6
                    radius: height / 2
                    color: Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.24) : Qt.rgba(1.0, 1.0, 1.0, 0.88)
                    border.width: 1
                    border.color: Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.38) : Qt.rgba(0.08, 0.09, 0.12, 0.18)
                    antialiasing: true

                    Behavior on x {
                        NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
                    }
                }

                // Equal-width interactive tabs (Controls = 0, Alerts = 1, Dashboard = 2)
                Repeater {
                    model: [
                        { label: "Controls", idx: 0 },
                        { label: "Alerts", idx: 1 },
                        { label: "Dashboard", idx: 2 }
                    ]

                    delegate: Item {
                        id: segTab
                        required property var modelData
                        readonly property bool isActive: segBar.currentTabIndex === modelData.idx

                        x: 3 + modelData.idx * segBar.tabWidth
                        y: 3
                        width: segBar.tabWidth
                        height: segBar.height - 6

                        // Subtle frosted hover sheen (only when inactive)
                        Rectangle {
                            anchors.fill: parent
                            radius: height / 2
                            color: (!segTab.isActive && segMouse.containsMouse)
                                ? (Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.14) : Qt.rgba(1.0, 1.0, 1.0, 0.55))
                                : "transparent"
                            antialiasing: true

                            Behavior on color {
                                ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                            }
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                text: segTab.modelData.label
                                color: (segTab.isActive || segMouse.containsMouse)
                                    ? Colors.textPrimary
                                    : Colors.textSecondary
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeBody
                                font.weight: segTab.isActive ? Fonts.weightSemiBold : Fonts.weightMedium
                                anchors.verticalCenter: parent.verticalCenter

                                Behavior on color {
                                    ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                                }
                            }

                            Rectangle {
                                visible: segTab.modelData.idx === 1 && NotificationService.unreadCount > 0 && !segTab.isActive
                                width: 6
                                height: 6
                                radius: 3
                                color: Colors.accentDanger
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            id: segMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (segTab.modelData.idx === 2)
                                    ShellState.openDashboard(0);
                                else
                                    ShellState.controlCenterTab = segTab.modelData.idx;
                            }
                        }
                    }
                }
            }

            // -----------------------------------------------------------------
            // TAB 0: LIQUID GLASS BENTO CONTROLS
            // -----------------------------------------------------------------
            ColumnLayout {
                visible: ShellState.controlCenterTab === 0
                Layout.fillWidth: true
                spacing: 12

                // Row 1: Media Card + Vertical Brightness & Volume Capsules + 2x2 Connectivity Cluster
                RowLayout {
                    Layout.fillWidth: true
                    height: 152
                    spacing: 12

                    // Top-left Media Player Card
                    GlassPanel {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 152
                        radius: Colors.radiusLarge
                        smokedBacking: false
                        elevation: 0
                        padding: 12

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                // Album art thumbnail / music placeholder
                                Rectangle {
                                    width: 44
                                    height: 44
                                    radius: Colors.radiusSmall
                                    color: Colors.bgGlassSubtle
                                    border.width: 1
                                    border.color: Colors.borderGlassOuter
                                    clip: true

                                    Image {
                                        anchors.fill: parent
                                        source: MediaService.artUrl
                                        fillMode: Image.PreserveAspectCrop
                                        visible: MediaService.artUrl.length > 0
                                        smooth: true
                                    }

                                    GlassIcon {
                                        anchors.centerIn: parent
                                        name: "music"
                                        size: 19
                                        color: Colors.textSecondary
                                        visible: MediaService.artUrl.length === 0
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                GlassIcon {
                                    name: "airplay"
                                    size: 15
                                    color: Colors.textMuted
                                    Layout.alignment: Qt.AlignTop
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1

                                Text {
                                    text: MediaService.hasMedia ? (MediaService.title || MediaService.identity) : "Not Playing"
                                    color: Colors.textPrimary
                                    font.family: Fonts.ui
                                    font.pixelSize: Fonts.sizeBody
                                    font.weight: Fonts.weightSemiBold
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: MediaService.hasMedia ? (MediaService.artist || MediaService.identity) : "No active media"
                                    color: Colors.textSecondary
                                    font.family: Fonts.ui
                                    font.pixelSize: Fonts.sizeSmall
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            Item { Layout.fillHeight: true }

                            // Crisp media controls
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                GlassButton {
                                    Layout.fillWidth: true
                                    iconName: "prev"
                                    iconSize: 15
                                    subtle: true
                                    pill: true
                                    implicitHeight: 28
                                    horizontalPadding: 4
                                    verticalPadding: 4
                                    onClicked: MediaService.previous()
                                }

                                GlassButton {
                                    Layout.fillWidth: true
                                    iconName: MediaService.isPlaying ? "pause" : "play"
                                    iconSize: 16
                                    subtle: true
                                    pill: true
                                    implicitHeight: 28
                                    horizontalPadding: 4
                                    verticalPadding: 4
                                    onClicked: MediaService.togglePlaying()
                                }

                                GlassButton {
                                    Layout.fillWidth: true
                                    iconName: "next"
                                    iconSize: 15
                                    subtle: true
                                    pill: true
                                    implicitHeight: 28
                                    horizontalPadding: 4
                                    verticalPadding: 4
                                    onClicked: MediaService.next()
                                }
                            }
                        }
                    }

                    // Center Vertical Capsule Sliders (Brightness + Volume)
                    VerticalGlassSlider {
                        Layout.preferredWidth: 50
                        Layout.preferredHeight: 152
                        from: 0.05
                        to: 1.0
                        value: BrightnessService.brightness
                        iconName: "brightness"
                        enabled: BrightnessService.available
                        onMoved: function(val) { BrightnessService.setBrightness(val); }
                    }

                    VerticalGlassSlider {
                        Layout.preferredWidth: 50
                        Layout.preferredHeight: 152
                        from: 0.0
                        to: 1.0
                        value: AudioService.muted ? 0.0 : Math.min(1.0, AudioService.volume)
                        muted: AudioService.muted
                        iconName: Assets.volumeIcon(AudioService.volumePercent, AudioService.muted)
                        onMoved: function(val) {
                            if (AudioService.muted && val > 0)
                                AudioService.toggleMute();
                            AudioService.setVolume(val);
                        }
                    }

                    // Right 2x2 Connectivity Cluster
                    GlassPanel {
                        Layout.preferredWidth: 128
                        Layout.preferredHeight: 152
                        radius: Colors.radiusLarge
                        smokedBacking: false
                        elevation: 0
                        padding: 12

                        GridLayout {
                            anchors.centerIn: parent
                            columns: 2
                            columnSpacing: 10
                            rowSpacing: 12

                            CircleToggle {
                                iconName: "airplane"
                                active: ShellState.airplaneMode
                                onClicked: {
                                    ShellState.airplaneMode = !ShellState.airplaneMode;
                                    if (ShellState.airplaneMode) {
                                        if (NetworkService.wifiEnabled) NetworkService.toggleWifi();
                                        if (BluetoothService.enabled) BluetoothService.toggle();
                                    }
                                }
                            }

                            CircleToggle {
                                iconName: Assets.wifiIconForStrength(NetworkService.strength, NetworkService.wifiEnabled || NetworkService.isEthernet)
                                active: NetworkService.wifiEnabled || NetworkService.connected
                                onClicked: NetworkService.toggleWifi()
                            }

                            CircleToggle {
                                iconName: Assets.bluetoothIcon(BluetoothService.enabled, BluetoothService.connected)
                                active: BluetoothService.enabled
                                onClicked: BluetoothService.toggle()
                            }

                            CircleToggle {
                                iconName: "hotspot"
                                active: ShellState.hotspotEnabled
                                onClicked: ShellState.hotspotEnabled = !ShellState.hotspotEnabled
                            }
                        }
                    }
                }

                // Row 2: Focus / DND Pill + Night Light Pill
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    GlassPanel {
                        Layout.fillWidth: true
                        height: 54
                        radius: 27
                        smokedBacking: false
                        interactive: true
                        leftPadding: 9
                        rightPadding: 14

                        RowLayout {
                            anchors.fill: parent
                            spacing: 10

                            Rectangle {
                                width: 36
                                height: 36
                                radius: 18
                                color: NotificationService.dnd ? Colors.accentActiveCircle : Qt.rgba(1.0, 1.0, 1.0, 0.16)
                                border.width: 1
                                border.color: NotificationService.dnd ? Qt.rgba(1.0, 1.0, 1.0, 0.35) : Colors.borderGlassOuter

                                GlassIcon {
                                    anchors.centerIn: parent
                                    name: NotificationService.dnd ? "bell-off" : "moon"
                                    size: 16
                                    color: "#FFFFFF"
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                Text {
                                    text: "Do Not Disturb"
                                    color: Colors.textPrimary
                                    font.family: Fonts.ui
                                    font.pixelSize: Fonts.sizeBody
                                    font.weight: Fonts.weightSemiBold
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: NotificationService.dnd ? "Silenced" : "Alerts active"
                                    color: Colors.textMuted
                                    font.family: Fonts.ui
                                    font.pixelSize: Fonts.sizeMicro
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: NotificationService.toggleDnd()
                        }
                    }

                    // Circular quick-action row beside DND pill
                    CircleToggle {
                        width: 48
                        height: 48
                        iconName: Assets.themeIcon(Colors.isDark)
                        active: !Colors.isDark
                        onClicked: Colors.toggleTheme()
                    }

                    CircleToggle {
                        width: 48
                        height: 48
                        iconName: "lock"
                        onClicked: {
                            ShellState.closeControlCenter();
                            Quickshell.execDetached(["sh", "-c", "command -v hyprlock >/dev/null 2>&1 && hyprlock || (command -v loginctl >/dev/null 2>&1 && loginctl lock-session)"]);
                        }
                    }
                }

                // Row 3: Quick Actions Circle Bar (Night Light, Screenshot, Widgets, Settings, Power)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Item { Layout.fillWidth: true }

                    CircleToggle {
                        iconName: ShellState.nightLightEnabled ? "moon" : "sun"
                        active: ShellState.nightLightEnabled
                        onClicked: SystemStats.setNightLight(ShellState.nightLightEnabled ? 0 : 4000)
                    }

                    CircleToggle {
                        iconName: "camera"
                        onClicked: {
                            ShellState.closeControlCenter();
                            Quickshell.execDetached(["sh", "-c", "command -v grim >/dev/null 2>&1 && grim || (command -v spectacle >/dev/null 2>&1 && spectacle -b) || true"]);
                        }
                    }

                    CircleToggle {
                        iconName: "layout"
                        active: ShellState.widgetsVisible
                        onClicked: ShellState.toggleWidgets()
                    }

                    CircleToggle {
                        iconName: "settings"
                        onClicked: ShellState.openDashboard(5)
                    }

                    CircleToggle {
                        iconName: "power"
                        onClicked: ShellState.toggleCommandPalette()
                    }

                    Item { Layout.fillWidth: true }
                }

                // Compact live Liquid Glass tuning sliders
                GlassPanel {
                    Layout.fillWidth: true
                    radius: Colors.radiusMedium
                    smokedBacking: false
                    elevation: 0
                    padding: 12
                    implicitHeight: tuningCol.implicitHeight + topPadding + bottomPadding

                    ColumnLayout {
                        id: tuningCol
                        width: parent.width
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Glass Opacity"
                                color: Colors.textSecondary
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeSmall
                                Layout.preferredWidth: 92
                            }
                            GlassSlider {
                                Layout.fillWidth: true
                                from: 0.15
                                to: 1.0
                                value: Colors.glassOpacity
                                onMoved: function(v) { Colors.glassOpacity = v; }
                            }
                            Text {
                                text: Math.round(Colors.glassOpacity * 100) + "%"
                                color: Colors.textPrimary
                                font.family: Fonts.mono
                                font.pixelSize: Fonts.sizeMicro
                                font.features: Fonts.tabularFeatures
                                Layout.preferredWidth: 34
                                horizontalAlignment: Text.AlignRight
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Corner Radius"
                                color: Colors.textSecondary
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeSmall
                                Layout.preferredWidth: 92
                            }
                            GlassSlider {
                                Layout.fillWidth: true
                                from: 6
                                to: 30
                                stepSize: 1
                                value: Colors.cornerRadius
                                onMoved: function(v) { Colors.cornerRadius = Math.round(v); }
                            }
                            Text {
                                text: Colors.cornerRadius + "px"
                                color: Colors.textPrimary
                                font.family: Fonts.mono
                                font.pixelSize: Fonts.sizeMicro
                                font.features: Fonts.tabularFeatures
                                Layout.preferredWidth: 34
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }
                }
            }

            // -----------------------------------------------------------------
            // TAB 1: NOTIFICATION CENTER
            // -----------------------------------------------------------------
            NotificationCenter {
                visible: ShellState.controlCenterTab === 1
                Layout.fillWidth: true
                Layout.minimumHeight: 260
            }
        }
    }
}
