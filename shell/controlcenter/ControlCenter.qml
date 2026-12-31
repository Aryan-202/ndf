import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../assets"
import "../../components"
import "../../services"
import "../notifications"

// Floating Neon Glass Control Center & Notification Center drawer.
// Opens anchored top-right below the TopBar with click-outside backdrop dismissal.
PanelWindow {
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

    // Clear unread badge when viewing the Notifications tab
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

    // Click-outside transparent backdrop to close drawer
    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.closeControlCenter()
    }

    // Main floating glass drawer card
    GlassPanel {
        id: panel
        width: 392
        radius: Colors.radiusXLarge
        elevation: 2
        padding: 16
        anchors.top: parent.top
        anchors.topMargin: 56
        anchors.right: parent.right
        anchors.rightMargin: 12
        implicitHeight: Math.min(drawerWindow.height - 80, contentCol.implicitHeight + topPadding + bottomPadding)

        // Absorb clicks inside the drawer so they don't close the backdrop
        MouseArea {
            anchors.fill: parent
            z: -1
        }

        ColumnLayout {
            id: contentCol
            width: parent.width
            spacing: 14

                // Header bar with tab selector
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Control Center"
                    color: Colors.textPrimary
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeTitle
                    font.weight: Fonts.weightBold
                    Layout.fillWidth: true
                }

                GlassButton {
                    text: "Dashboard"
                    subtle: true
                    pill: true
                    horizontalPadding: 9
                    verticalPadding: 4
                    implicitHeight: 26
                    onClicked: ShellState.openDashboard(0)
                }

                // Tab switcher pill
                Rectangle {
                    radius: Colors.radiusPill
                    color: Colors.bgGlassSubtle
                    border.width: 1
                    border.color: Colors.borderGlass
                    implicitWidth: tabRow.implicitWidth + 6
                    implicitHeight: 30

                    RowLayout {
                        id: tabRow
                        anchors.centerIn: parent
                        spacing: 2

                        GlassButton {
                            text: "Controls"
                            subtle: ShellState.controlCenterTab !== 0
                            active: ShellState.controlCenterTab === 0
                            pill: true
                            horizontalPadding: 11
                            verticalPadding: 4
                            implicitHeight: 24
                            onClicked: ShellState.controlCenterTab = 0
                        }

                        Item {
                            implicitWidth: notifTabBtn.implicitWidth
                            implicitHeight: 24

                            GlassButton {
                                id: notifTabBtn
                                anchors.fill: parent
                                text: "Alerts"
                                subtle: ShellState.controlCenterTab !== 1
                                active: ShellState.controlCenterTab === 1
                                pill: true
                                horizontalPadding: 11
                                verticalPadding: 4
                                onClicked: ShellState.controlCenterTab = 1
                            }

                            Rectangle {
                                visible: NotificationService.unreadCount > 0 && ShellState.controlCenterTab !== 1
                                width: 6
                                height: 6
                                radius: 3
                                color: Colors.accentDanger
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.rightMargin: 4
                                anchors.topMargin: 3
                            }
                        }
                    }
                }
            }

            // -----------------------------------------------------------------
            // TAB 0: QUICK CONTROLS
            // -----------------------------------------------------------------
            ColumnLayout {
                visible: ShellState.controlCenterTab === 0
                Layout.fillWidth: true
                spacing: 14

                // 2x2 Quick Toggle Grid
                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 10
                    rowSpacing: 10

                    QuickToggleTile {
                        Layout.fillWidth: true
                        title: "Wi-Fi"
                        subtitle: NetworkService.connected
                            ? (NetworkService.ssid || (NetworkService.isEthernet ? "Ethernet" : "Connected"))
                            : (NetworkService.wifiEnabled ? "Disconnected" : "Off")
                        iconSource: Assets.wifiIcon(NetworkService.strength, NetworkService.wifiEnabled || NetworkService.isEthernet)
                        active: NetworkService.wifiEnabled || NetworkService.connected
                        badgeColor: Colors.accentPrimary
                        onClicked: NetworkService.toggleWifi()
                    }

                    QuickToggleTile {
                        Layout.fillWidth: true
                        title: "Bluetooth"
                        subtitle: BluetoothService.connected
                            ? (BluetoothService.connectedName || (BluetoothService.connectedCount + " connected"))
                            : (BluetoothService.enabled ? "On" : "Off")
                        iconSource: Assets.btIcon(BluetoothService.enabled, BluetoothService.connected)
                        active: BluetoothService.enabled
                        badgeColor: Colors.accentPrimary
                        onClicked: BluetoothService.toggle()
                    }

                    QuickToggleTile {
                        Layout.fillWidth: true
                        title: "Do Not Disturb"
                        subtitle: NotificationService.dnd ? "Silenced" : "Alerts active"
                        customGlyph: true
                        glyphType: "dnd"
                        active: NotificationService.dnd
                        badgeColor: Colors.accentWarning
                        onClicked: NotificationService.toggleDnd()
                    }

                    QuickToggleTile {
                        Layout.fillWidth: true
                        title: "Theme"
                        subtitle: Colors.mode === "auto"
                            ? ("Auto (" + (Colors.isDark ? "Dark" : "Light") + ")")
                            : (Colors.isDark ? "Dark" : "Light")
                        customGlyph: true
                        glyphType: "theme"
                        active: Colors.isDark
                        badgeColor: Colors.accentPrimary
                        onClicked: Colors.toggleTheme()
                        onRightClicked: Colors.cycleMode()
                    }
                }

                // Sliders Card (Volume & Brightness)
                Rectangle {
                    Layout.fillWidth: true
                    radius: Colors.radiusMedium
                    color: Colors.bgGlassSubtle
                    border.width: 1
                    border.color: Colors.borderGlass
                    implicitHeight: slidersCol.implicitHeight + 24

                    ColumnLayout {
                        id: slidersCol
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        // Volume row
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            GlassButton {
                                subtle: true
                                pill: true
                                implicitWidth: 28
                                implicitHeight: 28
                                horizontalPadding: 6
                                verticalPadding: 6
                                iconSize: 16
                                iconSource: Assets.soundIcon(AudioService.volumePercent, AudioService.muted)
                                iconColor: AudioService.muted ? Colors.accentDanger : Colors.textPrimary
                                onClicked: AudioService.toggleMute()
                            }

                            GlassSlider {
                                Layout.fillWidth: true
                                from: 0.0
                                to: 1.0
                                value: AudioService.muted ? 0.0 : Math.min(1.0, AudioService.volume)
                                accentColor: AudioService.muted ? Colors.accentDanger : Colors.accentPrimary
                                onMoved: function(val) {
                                    if (AudioService.muted && val > 0)
                                        AudioService.toggleMute();
                                    AudioService.setVolume(val);
                                }
                            }

                            Text {
                                text: AudioService.muted ? "Mute" : (AudioService.volumePercent + "%")
                                color: Colors.textSecondary
                                font.family: Fonts.mono
                                font.pixelSize: Fonts.sizeSmall
                                font.features: Fonts.tabularFeatures
                                Layout.preferredWidth: 38
                                horizontalAlignment: Text.AlignRight
                            }
                        }

                        // Brightness row
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            opacity: BrightnessService.available ? 1.0 : 0.45

                            Item {
                                width: 28
                                height: 28
                                Layout.alignment: Qt.AlignVCenter

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 13
                                    height: 13
                                    radius: 6.5
                                    color: Colors.accentWarning
                                    border.width: 2
                                    border.color: Colors.alpha(Colors.accentWarning, 0.35)
                                }
                            }

                            GlassSlider {
                                Layout.fillWidth: true
                                enabled: BrightnessService.available
                                from: 0.05
                                to: 1.0
                                value: BrightnessService.brightness
                                accentColor: Colors.accentWarning
                                onMoved: function(val) { BrightnessService.setBrightness(val); }
                            }

                            Text {
                                text: BrightnessService.available ? (BrightnessService.brightnessPercent + "%") : "N/A"
                                color: Colors.textSecondary
                                font.family: Fonts.mono
                                font.pixelSize: Fonts.sizeSmall
                                font.features: Fonts.tabularFeatures
                                Layout.preferredWidth: 38
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }
                }

                // Compact Media Controls Card (shown when MPRIS player is active)
                Rectangle {
                    visible: MediaService.hasMedia
                    Layout.fillWidth: true
                    radius: Colors.radiusMedium
                    color: Colors.bgGlassSubtle
                    border.width: 1
                    border.color: Colors.borderGlass
                    implicitHeight: 68

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Rectangle {
                            width: 46
                            height: 46
                            radius: Colors.radiusSmall
                            color: Colors.alpha(Colors.accentPrimary, 0.18)
                            clip: true

                            Image {
                                anchors.fill: parent
                                source: MediaService.artUrl
                                fillMode: Image.PreserveAspectCrop
                                visible: MediaService.artUrl.length > 0
                            }

                            Text {
                                anchors.centerIn: parent
                                text: "♫"
                                color: Colors.accentPrimary
                                font.pixelSize: 18
                                visible: MediaService.artUrl.length === 0
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                text: MediaService.title || MediaService.identity
                                color: Colors.textPrimary
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeBody
                                font.weight: Fonts.weightSemiBold
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: MediaService.artist || MediaService.identity
                                color: Colors.textMuted
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeSmall
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        GlassButton {
                            text: "◀"
                            subtle: true
                            pill: true
                            implicitWidth: 28
                            implicitHeight: 28
                            horizontalPadding: 6
                            verticalPadding: 4
                            onClicked: MediaService.previous()
                        }

                        GlassButton {
                            text: MediaService.isPlaying ? "❚❚" : "▶"
                            active: true
                            pill: true
                            implicitWidth: 32
                            implicitHeight: 32
                            horizontalPadding: 6
                            verticalPadding: 4
                            onClicked: MediaService.togglePlaying()
                        }

                        GlassButton {
                            text: "▶"
                            subtle: true
                            pill: true
                            implicitWidth: 28
                            implicitHeight: 28
                            horizontalPadding: 6
                            verticalPadding: 4
                            onClicked: MediaService.next()
                        }
                    }
                }

                // Live Glass Tuning Strip (instant preview of Neon Glass tokens)
                Rectangle {
                    Layout.fillWidth: true
                    radius: Colors.radiusMedium
                    color: Colors.bgGlassSubtle
                    border.width: 1
                    border.color: Colors.borderGlass
                    implicitHeight: tuningCol.implicitHeight + 20

                    ColumnLayout {
                        id: tuningCol
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Glass Opacity"
                                color: Colors.textMuted
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeSmall
                                Layout.preferredWidth: 88
                            }
                            GlassSlider {
                                Layout.fillWidth: true
                                from: 0.25
                                to: 0.92
                                value: Colors.glassOpacity
                                onMoved: function(v) { Colors.glassOpacity = v; }
                            }
                            Text {
                                text: Math.round(Colors.glassOpacity * 100) + "%"
                                color: Colors.textSecondary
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
                                color: Colors.textMuted
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeSmall
                                Layout.preferredWidth: 88
                            }
                            GlassSlider {
                                Layout.fillWidth: true
                                from: 6
                                to: 26
                                stepSize: 1
                                value: Colors.cornerRadius
                                onMoved: function(v) { Colors.cornerRadius = Math.round(v); }
                            }
                            Text {
                                text: Colors.cornerRadius + "px"
                                color: Colors.textSecondary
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
            }
        }
    }
}
