import QtQuick
import QtQuick.Effects
import "../assets"

// Thick frosted Liquid Glass vertical capsule slider (used for Brightness & Volume in Control Center).
// Uses a rounded capsule MultiEffect mask so the fill NEVER overflows the curved top or bottom edges
// at any value from 0% to 100%.
Item {
    id: root

    property real from: 0.0
    property real to: 1.0
    property real value: 0.5
    property string iconName: "brightness"
    property bool muted: false

    signal moved(real newValue)
    signal iconClicked()

    implicitWidth: 50
    implicitHeight: 152
    opacity: enabled ? 1.0 : 0.45

    readonly property real normalized: {
        var span = to - from;
        if (span <= 0)
            return 0;
        return Colors.clamp((value - from) / span, 0.0, 1.0);
    }

    readonly property bool dragging: mouseArea.pressed
    readonly property real effectiveRatio: (root.muted || root.normalized <= 0.005) ? 0.0 : root.normalized
    readonly property real visualFillHeight: Math.round(innerArea.height * effectiveRatio)

    function _updateFromY(yPos) {
        var ratio = Colors.clamp(1.0 - (yPos / Math.max(1, height)), 0.0, 1.0);
        var next = Colors.clamp(from + ratio * (to - from), from, to);
        if (Math.abs(next - value) >= 0.004) {
            value = next;
            moved(next);
        }
    }

    // Track background fill
    Rectangle {
        id: trackBg
        anchors.fill: parent
        radius: width / 2
        color: Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.14) : Qt.rgba(0.08, 0.09, 0.12, 0.10)
        antialiasing: true
    }

    // Rounded-capsule masked interior for the bottom-up fill
    Item {
        id: innerArea
        anchors.fill: parent
        anchors.margins: 1

        // Invisible capsule mask matching track's inner rounded corners
        Rectangle {
            id: capsuleMask
            anchors.fill: parent
            radius: width / 2
            color: "#ffffff"
            visible: false
        }

        // Fill source item (masked cleanly into capsuleMask)
        Item {
            id: fillSource
            anchors.fill: parent
            visible: false

            Rectangle {
                id: fillBar
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: root.visualFillHeight
                color: Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.86) : Qt.rgba(1.0, 1.0, 1.0, 0.94)
                antialiasing: true

                Behavior on height {
                    enabled: !root.dragging
                    NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                }
            }
        }

        MultiEffect {
            anchors.fill: parent
            source: fillSource
            maskEnabled: true
            maskSource: capsuleMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 0.0
        }
    }

    // Outer 1px rim border drawn cleanly ON TOP of the masked fill
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Colors.borderGlassOuter
        antialiasing: true

        // Top subtle specular bevel catch-light
        Rectangle {
            height: 1
            anchors.top: parent.top
            anchors.topMargin: 1
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: parent.radius * 0.65
            anchors.rightMargin: parent.radius * 0.65
            color: Colors.borderGlassTop
            opacity: 0.65
        }
    }

    // Icon centered near bottom of capsule; flips dark when bright white fill rises behind it
    GlassIcon {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 15
        name: root.iconName
        size: 19
        color: (fillBar.height > 26)
            ? Qt.rgba(0.08, 0.09, 0.12, 0.88)
            : Colors.textPrimary
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onPressed: function(mouse) { root._updateFromY(mouse.y); }
        onPositionChanged: function(mouse) {
            if (pressed)
                root._updateFromY(mouse.y);
        }
        onWheel: function(wheel) {
            var delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            var next = Colors.clamp(root.value + delta * (root.to - root.from), root.from, root.to);
            if (next !== root.value) {
                root.value = next;
                root.moved(next);
            }
        }
    }
}
