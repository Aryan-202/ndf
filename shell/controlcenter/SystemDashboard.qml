import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../assets"
import "../../components"
import "../../services"

// Centered Neon Glass System Dashboard modal housing:
// 0: Overview | 1: Processes & Services | 2: Storage | 3: Display | 4: Keybinds | 5: Appearance
// qmllint disable uncreatable-type
PanelWindow {
// qmllint enable uncreatable-type
    id: dashWindow

    visible: ShellState.dashboardOpen
    color: "transparent"
    exclusiveZone: 0

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.namespace: "ndf-dashboard"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    readonly property var tabs: [
        "Overview",
        "Processes",
        "Storage",
        "Display",
        "Keybinds",
        "Appearance"
    ]

    // Dim backdrop — click outside to close
    Rectangle {
        anchors.fill: parent
        color: Colors.scrim

        MouseArea {
            anchors.fill: parent
            onClicked: ShellState.closeDashboard()
        }
    }

    GlassPanel {
        id: modal
        width: Math.min(820, dashWindow.width - 48)
        height: Math.min(540, dashWindow.height - 96)
        radius: Colors.radiusXLarge
        elevation: 2
        padding: 18
        anchors.centerIn: parent

        MouseArea { anchors.fill: parent; z: -1 }

        // Escape closes dashboard
        focus: ShellState.dashboardOpen
        Keys.onEscapePressed: ShellState.closeDashboard()

        ColumnLayout {
            anchors.fill: parent
            spacing: 14

            // Header with title, tab strip, and close button
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: "ndf"
                    color: Colors.accentPrimary
                    font.family: Fonts.mono
                    font.pixelSize: Fonts.sizeTitle
                    font.weight: Fonts.weightBold
                }

                Rectangle {
                    Layout.fillWidth: true
                    radius: Colors.radiusPill
                    color: Colors.bgGlassSubtle
                    border.width: 1
                    border.color: Colors.borderGlass
                    implicitHeight: 34

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 3
                        spacing: 2

                        Repeater {
                            model: dashWindow.tabs

                            delegate: GlassButton {
                                required property string modelData
                                required property int index
                                Layout.fillWidth: true
                                text: modelData
                                active: ShellState.dashboardTab === index
                                subtle: ShellState.dashboardTab !== index
                                pill: true
                                horizontalPadding: 8
                                verticalPadding: 4
                                implicitHeight: 28
                                onClicked: ShellState.dashboardTab = index
                            }
                        }
                    }
                }

                GlassButton {
                    iconName: "close"
                    iconSize: 15
                    subtle: true
                    pill: true
                    implicitWidth: 32
                    implicitHeight: 32
                    horizontalPadding: 6
                    verticalPadding: 4
                    onClicked: ShellState.closeDashboard()
                }
            }

            // Active tab body
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                OverviewTab {
                    anchors.fill: parent
                    visible: ShellState.dashboardTab === 0
                }

                ProcessesTab {
                    anchors.fill: parent
                    visible: ShellState.dashboardTab === 1
                }

                StorageTab {
                    anchors.fill: parent
                    visible: ShellState.dashboardTab === 2
                }

                DisplayTab {
                    anchors.fill: parent
                    visible: ShellState.dashboardTab === 3
                }

                KeybindsTab {
                    anchors.fill: parent
                    visible: ShellState.dashboardTab === 4
                }

                AppearanceTab {
                    anchors.fill: parent
                    visible: ShellState.dashboardTab === 5
                }
            }
        }
    }
}
