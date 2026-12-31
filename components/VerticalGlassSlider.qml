import QtQuick
import "../assets"

// Thick frosted Liquid Glass vertical capsule slider (used for Brightness & Volume in Control Center).
// Uses a Canvas clipped to an exact capsule path (top/bottom semicircles) so the bright white
// fill is ALWAYS visible and NEVER overflows the rounded corners at any level from 0% to 100%.
Item {
    id: root

    property real from: 0.0
    property real to: 1.0
    property real value: 0.5
    property string iconName: "brightness"
    property bool muted: false
    property color fillColor: Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.88) : Qt.rgba(1.0, 1.0, 1.0, 0.94)

    signal moved(real newValue)
    signal iconClicked()

    implicitWidth: 50
    implicitHeight: 152
    opacity: enabled ? 1.0 : 0.45

    // Normalize safely (supports both 0..1 floats and accidental 0..100 percentages)
    readonly property real normalized: {
        const span = to - from;
        if (span <= 0)
            return 0.0;
        const v = (to <= 1.0 && value > 1.5) ? (value / 100.0) : value;
        return Colors.clamp((v - from) / span, 0.0, 1.0);
    }

    readonly property real clampedValue: (root.muted || root.normalized <= 0.005) ? 0.0 : root.normalized
    readonly property bool dragging: mouseArea.pressed

    // Animated fill ratio (~120ms); snaps directly while dragging for instant feel
    property real displayValue: clampedValue

    Behavior on displayValue {
        enabled: !root.dragging
        NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
    }

    onDisplayValueChanged: fillCanvas.requestPaint()
    onFillColorChanged: fillCanvas.requestPaint()
    onVisibleChanged: {
        if (visible)
            fillCanvas.requestPaint();
    }

    function _updateFromY(yPos) {
        const ratio = Colors.clamp(1.0 - (yPos / Math.max(1, height)), 0.0, 1.0);
        const next = Colors.clamp(from + ratio * (to - from), from, to);
        if (Math.abs(next - value) >= 0.004) {
            value = next;
            moved(next);
        }
    }

    // z: 0 — Frosted glass capsule track background + crisp 1px rim
    Rectangle {
        id: trackBg
        z: 0
        anchors.fill: parent
        radius: width / 2
        color: Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.16) : Qt.rgba(0.08, 0.09, 0.12, 0.12)
        border.width: 1
        border.color: Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.28) : Colors.borderGlassOuter
        antialiasing: true
    }

    // z: 1 — Canvas-clipped bottom-up white level fill (strictly inside the 1px border)
    Canvas {
        id: fillCanvas
        z: 1
        anchors.fill: parent
        anchors.margins: 1
        antialiasing: true
        renderTarget: Canvas.Image

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Component.onCompleted: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            const w = width;
            const h = height;
            ctx.clearRect(0, 0, w, h);

            const v = Math.max(0.0, Math.min(1.0, root.displayValue));
            if (v <= 0.001 || w <= 2 || h <= 2)
                return;

            const r = Math.min(w / 2, h / 2);
            ctx.save();
            ctx.beginPath();
            ctx.arc(r, r, r, Math.PI, Math.PI * 2, false);
            ctx.lineTo(w, h - r);
            ctx.arc(r, h - r, r, 0, Math.PI, false);
            ctx.closePath();
            ctx.clip();

            const fillH = h * v;
            const c = root.fillColor;
            ctx.fillStyle = "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + c.a.toFixed(3) + ")";
            ctx.fillRect(0, h - fillH, w, fillH);
            ctx.restore();
        }
    }

    // z: 2 — Subtle centered top catch-light + bottom icon with automatic contrast flip
    Rectangle {
        z: 2
        height: 1
        anchors.top: parent.top
        anchors.topMargin: 1
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width * 0.32
        color: Colors.borderGlassTop
        opacity: 0.45
    }

    GlassIcon {
        z: 2
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 14
        name: root.iconName
        size: 19
        color: (root.displayValue > 0.22) ? "#111827" : "#FFFFFF"
    }

    // z: 3 — Pointer drag + scroll wheel interaction
    MouseArea {
        id: mouseArea
        z: 3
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
            const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            const next = Colors.clamp(root.value + delta * (root.to - root.from), root.from, root.to);
            if (next !== root.value) {
                root.value = next;
                root.moved(next);
            }
        }
    }
}
