import QtQuick
import Quickshell
import Quickshell.Wayland

// Floating Neon Glass top bar instantiated once per connected monitor.
// Uses a generous transparent window height + Region click-through mask so the
// center Motion Island can expand smoothly without reflowing tiled windows.
Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
    // qmllint enable uncreatable-type
        id: barWindow

        required property var modelData
        screen: modelData

        readonly property int barHeight: 38
        readonly property int topMargin: 8
        readonly property int sideMargin: 12

        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: 132
        exclusiveZone: barHeight + topMargin
        color: "transparent"

        WlrLayershell.namespace: "ndf-bar"
        WlrLayershell.layer: WlrLayer.Top

        // Click-through mask: only the floating pills receive pointer events
        mask: Region {
            Region { item: workspacesPill }
            Region { item: motionIsland }
            Region { item: trayPill }
        }

        // Left floating pill: Workspaces
        Workspaces {
            id: workspacesPill
            anchors.top: parent.top
            anchors.topMargin: barWindow.topMargin
            anchors.left: parent.left
            anchors.leftMargin: barWindow.sideMargin
            barHeight: barWindow.barHeight
            screen: barWindow.screen
        }

        // Center morphing pill: Motion Island
        MotionIsland {
            id: motionIsland
            anchors.top: parent.top
            anchors.topMargin: barWindow.topMargin
            anchors.horizontalCenter: parent.horizontalCenter
            barHeight: barWindow.barHeight
        }

        // Right floating pill: System Tray + quick SVG status icons + theme toggle
        SystemTray {
            id: trayPill
            anchors.top: parent.top
            anchors.topMargin: barWindow.topMargin
            anchors.right: parent.right
            anchors.rightMargin: barWindow.sideMargin
            barHeight: barWindow.barHeight
            hostWindow: barWindow
        }
    }
}
