import QtQuick
import "../assets"

// Thick frosted Liquid Glass vertical capsule slider (used for Brightness & Volume in Control Center).
// Fills bottom-up with bright translucent white inside a crystal track with drag + scroll wheel support.
Item {
    id: root

    property real from: 0.0
    property real to: 1.0
    property real value: 0.5
    property string iconName: "brightness"
    property bool muted: false

    signal moved(real newValue)
    signal iconClicked()

    implicitWidth: 52
    implicitHeight: 152
    opacity: enabled ? 1.0 : 0.45

    readonly property real normalized: {
        var span = to - from;
        if (span <= 0)
            return 0;
        return Colors.clamp((value - from) / span, 0.0, 1.0);
    }

    readonly property bool dragging: mouseArea.pressed

    function _updateFromY(yPos) {
        var ratio = Colors.clamp(1.0 - (yPos / Math.max(1, height)), 0.0, 1.0);
        var next = Colors.clamp(from + ratio * (to - from), from, to);
        if (Math.abs(next - value) >= 0.004) {
            value = next;
            moved(next);
        }
    }

    // Clipped capsule track
    Rectangle {
        id: track
        anchors.fill: parent
        radius: width / 2
        color: Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.14) : Qt.rgba(0.08, 0.09, 0.12, 0.10)
        border.width: 1
        border.color: Colors.borderGlassOuter
        clip: true
        antialiasing: true

        // Bottom-up bright translucent white fill
        Rectangle {
            id: fillBar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: root.muted ? 0 : Math.round(parent.height * root.normalized)
            radius: root.normalized > 0.88 ? parent.radius : 6
            color: Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.86) : Qt.rgba(1.0, 1.0, 1.0, 0.94)
            antialiasing: true

            Behavior on height {
                enabled: !root.dragging
                NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
            }
        }

        // Icon centered near bottom of capsule; flips dark when bright white fill rises behind it
        GlassIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 15
            name: root.iconName
            size: 19
            color: (!root.muted && fillBar.height > 26)
                ? Qt.rgba(0.08, 0.09, 0.12, 0.88)
                : Colors.textPrimary
        }

        // Top subtle specular rim inside capsule
        Rectangle {
            height: 1
            anchors.top: parent.top
            anchors.topMargin: 1
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: parent.radius * 0.65
            anchors.rightMargin: parent.radius * 0.65
            color: Colors.borderGlassTop
            opacity: 0.6
        }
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
