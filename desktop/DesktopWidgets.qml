import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../services"

// Pinned desktop frosted glass cards rendered on the bottom Wayland layer.
// Individual cards can be toggled via ShellState (or Nix module options in Stage 5).
// qmllint disable uncreatable-type
PanelWindow {
// qmllint enable uncreatable-type
    id: widgetWindow

    visible: ShellState.widgetsVisible && (
        ShellState.showClockCard ||
        ShellState.showSystemCard ||
        ShellState.showNetworkCard ||
        ShellState.showTogglesCard
    )

    color: "transparent"
    exclusiveZone: 0

    anchors {
        top: true
        right: true
        bottom: true
    }

    // qmllint disable unqualified unresolved-type
    margins {
        top: 64
        right: 18
        bottom: 24
    }
    // qmllint enable unqualified unresolved-type

    implicitWidth: 296

    WlrLayershell.namespace: "ndf-widgets"
    WlrLayershell.layer: WlrLayer.Bottom

    ColumnLayout {
        anchors.top: parent.top
        anchors.right: parent.right
        width: 280
        spacing: 14

        ClockWeatherCard {
            visible: ShellState.showClockCard
            Layout.fillWidth: true
        }

        SystemMonitorCard {
            visible: ShellState.showSystemCard
            Layout.fillWidth: true
        }

        NetworkCard {
            visible: ShellState.showNetworkCard
            Layout.fillWidth: true
        }

        QuickTogglesCard {
            visible: ShellState.showTogglesCard
            Layout.fillWidth: true
        }
    }
}
