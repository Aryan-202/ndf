import QtQuick
import "../assets"

// Smooth Neon Glass slider for volume, brightness, opacity, blur, and corner radius controls.
Item {
    id: root

    property real from: 0.0
    property real to: 1.0
    property real value: 0.5
    property real stepSize: 0.0
    property color accentColor: Colors.accentPrimary
    property int trackHeight: 6
    property int thumbSize: 16
    property bool showThumbOnHoverOnly: false

    signal moved(real newValue)

    implicitWidth: 160
    implicitHeight: Math.max(thumbSize + 6, 24)
    opacity: enabled ? 1.0 : 0.45

    readonly property real normalized: {
        const span = to - from;
        if (span <= 0)
            return 0;
        return Colors.clamp((value - from) / span, 0.0, 1.0);
    }

    readonly property bool hovered: mouseArea.containsMouse
    readonly property bool dragging: mouseArea.pressed

    function _updateFromX(xPos) {
        const ratio = Colors.clamp(xPos / Math.max(1, width), 0.0, 1.0);
        let next = from + ratio * (to - from);
        if (stepSize > 0)
            next = Math.round(next / stepSize) * stepSize;
        next = Colors.clamp(next, from, to);
        if (next !== value) {
            value = next;
            moved(next);
        }
    }

    // Track groove
    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.trackHeight
        radius: height / 2
        color: Colors.isDark ? Colors.alpha("#ffffff", 0.12) : Colors.alpha("#1e2030", 0.12)
        border.width: 1
        border.color: Colors.borderGlass
        antialiasing: true

        // Active fill bar
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Math.max(radius * 2, parent.width * root.normalized)
            radius: parent.radius
            color: root.accentColor
            antialiasing: true

            Behavior on width {
                enabled: !root.dragging
                NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
            }
        }
    }

    // Glowing glass thumb
    Rectangle {
        id: thumb
        anchors.verticalCenter: parent.verticalCenter
        x: Colors.clamp(root.width * root.normalized - width / 2, 0, Math.max(0, root.width - width))
        width: root.thumbSize
        height: root.thumbSize
        radius: width / 2
        color: Colors.isDark ? "#f4f6ff" : "#ffffff"
        border.width: root.dragging ? 2 : 1
        border.color: root.accentColor
        scale: root.dragging ? 1.15 : (root.hovered ? 1.08 : 1.0)
        opacity: (!root.showThumbOnHoverOnly || root.hovered || root.dragging) ? 1.0 : 0.0
        antialiasing: true

        Behavior on x {
            enabled: !root.dragging
            NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }

        Behavior on scale {
            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
        }

        Behavior on opacity {
            NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onPressed: function(mouse) { root._updateFromX(mouse.x); }
        onPositionChanged: function(mouse) {
            if (pressed)
                root._updateFromX(mouse.x);
        }
        onWheel: function(wheel) {
            const delta = wheel.angleDelta.y > 0 ? 1 : -1;
            const step = root.stepSize > 0 ? root.stepSize : (root.to - root.from) * 0.05;
            const next = Colors.clamp(root.value + delta * step, root.from, root.to);
            if (next !== root.value) {
                root.value = next;
                root.moved(next);
            }
        }
    }
}
