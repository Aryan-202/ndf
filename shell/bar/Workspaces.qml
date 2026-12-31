pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../../assets"
import "../../components"

// Floating frosted glass workspace pill cluster.
// Uses Quickshell.Hyprland dynamically when running under Hyprland,
// and gracefully falls back to a minimal 5-workspace preview elsewhere.
GlassPanel {
    id: root

    property int barHeight: 38
    property int fallbackActiveId: 1
    property var screen: null

    readonly property bool hasHyprland: {
        try {
            return Hyprland.workspaces && Hyprland.workspaces.values.length > 0;
        } catch (e) {
            return false;
        }
    }

    readonly property var workspaceList: {
        if (!hasHyprland)
            return [1, 2, 3, 4, 5];
        const vals = Hyprland.workspaces.values;
        const sorted = [];
        for (let i = 0; i < vals.length; i++) {
            if (vals[i] && vals[i].id > 0)
                sorted.push(vals[i]);
        }
        sorted.sort(function(a, b) { return a.id - b.id; });
        return sorted;
    }

    radius: Colors.radiusPill
    elevation: 1
    leftPadding: 8
    rightPadding: 8
    topPadding: 0
    bottomPadding: 0
    implicitHeight: barHeight
    implicitWidth: row.implicitWidth + leftPadding + rightPadding

    function _switchTo(wsId) {
        if (hasHyprland)
            Hyprland.dispatch("workspace " + wsId);
        else
            fallbackActiveId = wsId;
    }

    function _cycle(delta) {
        const list = workspaceList;
        if (!list || list.length === 0)
            return;
        if (!hasHyprland) {
            let next = fallbackActiveId + delta;
            if (next < 1) next = 5;
            if (next > 5) next = 1;
            fallbackActiveId = next;
            return;
        }
        let currentIdx = 0;
        for (let i = 0; i < list.length; i++) {
            if (list[i].focused || list[i].active) {
                currentIdx = i;
                break;
            }
        }
        const targetIdx = (currentIdx + delta + list.length) % list.length;
        Hyprland.dispatch("workspace " + list[targetIdx].id);
    }

    WheelHandler {
        onWheel: function(event) {
            root._cycle(event.angleDelta.y > 0 ? -1 : 1);
        }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        // Minimal brand dot / accent mark for ndf
        Rectangle {
            width: 8
            height: 8
            radius: 4
            color: Colors.accentPrimary
            opacity: 0.85
            Layout.alignment: Qt.AlignVCenter
            Layout.rightMargin: 2

            Behavior on color {
                ColorAnimation { duration: Colors.animNormal; easing.type: Colors.animEasing }
            }
        }

        Repeater {
            model: root.workspaceList

            delegate: Item {
                id: pill

                required property var modelData
                readonly property bool isObj: typeof modelData === "object" && modelData !== null
                readonly property int wsId: isObj ? modelData.id : modelData
                readonly property string wsLabel: isObj ? (modelData.name || String(modelData.id)) : String(modelData)
                readonly property bool isActive: isObj ? Boolean(modelData.focused || modelData.active) : (modelData === root.fallbackActiveId)
                readonly property bool isUrgent: isObj ? Boolean(modelData.urgent) : false

                implicitWidth: isActive ? 28 : 10
                implicitHeight: 22
                Layout.alignment: Qt.AlignVCenter

                Behavior on implicitWidth {
                    NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: pill.isActive ? 28 : (pillMouse.containsMouse ? 14 : 8)
                    height: pill.isActive ? 22 : 8
                    radius: Colors.radiusPill
                    color: {
                        if (pill.isUrgent)
                            return Colors.accentDanger;
                        if (pill.isActive)
                            return Colors.accentPrimary;
                        if (pillMouse.containsMouse)
                            return Colors.alpha(Colors.textPrimary, 0.45);
                        return Colors.alpha(Colors.textMuted, 0.38);
                    }
                    antialiasing: true

                    Behavior on width {
                        NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
                    }
                    Behavior on height {
                        NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
                    }
                    Behavior on color {
                        ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: pill.wsLabel
                        color: Colors.textOnAccent
                        font.family: Fonts.mono
                        font.pixelSize: Fonts.sizeSmall
                        font.weight: Fonts.weightBold
                        font.features: Fonts.tabularFeatures
                        opacity: pill.isActive ? 1.0 : 0.0
                        visible: opacity > 0.01

                        Behavior on opacity {
                            NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                        }
                    }
                }

                MouseArea {
                    id: pillMouse
                    anchors.fill: parent
                    anchors.margins: -3
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root._switchTo(pill.wsId)
                }
            }
        }
    }
}
