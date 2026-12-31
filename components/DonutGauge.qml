import QtQuick
import "../assets"

// Minimalist Canvas donut gauge with centered tabular numeric readout.
Item {
    id: root

    property real value: 0.0           // 0..100
    property string label: ""
    property color ringColor: Colors.accentPrimary
    property int diameter: 64
    property int strokeWidth: 5
    property bool available: true

    implicitWidth: diameter
    implicitHeight: diameter + (label.length > 0 ? 18 : 0)

    onValueChanged: canvas.requestPaint()
    onRingColorChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        width: root.diameter
        height: root.diameter
        anchors.horizontalCenter: parent.horizontalCenter

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const cx = width / 2;
            const cy = height / 2;
            const r = Math.min(cx, cy) - root.strokeWidth;
            const start = -Math.PI / 2;

            // Track ring
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, Math.PI * 2, false);
            ctx.strokeStyle = Colors.isDark ? Colors.alpha("#ffffff", 0.12) : Colors.alpha("#1e2030", 0.12);
            ctx.lineWidth = root.strokeWidth;
            ctx.stroke();

            if (!root.available)
                return;

            const ratio = Math.max(0.0, Math.min(1.0, root.value / 100.0));
            if (ratio > 0.001) {
                ctx.beginPath();
                ctx.arc(cx, cy, r, start, start + Math.PI * 2 * ratio, false);
                ctx.strokeStyle = root.ringColor;
                ctx.lineWidth = root.strokeWidth;
                ctx.lineCap = "round";
                ctx.stroke();
            }
        }
    }

    Text {
        anchors.centerIn: canvas
        text: root.available ? (Math.round(root.value) + "%") : "N/A"
        color: root.available ? Colors.textPrimary : Colors.textMuted
        font.family: Fonts.mono
        font.pixelSize: root.diameter >= 62 ? Fonts.sizeSmall + 1 : Fonts.sizeMicro
        font.weight: Fonts.weightBold
        font.features: Fonts.tabularFeatures
    }

    Text {
        visible: root.label.length > 0
        anchors.top: canvas.bottom
        anchors.topMargin: 4
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.label
        color: Colors.textMuted
        font.family: Fonts.ui
        font.pixelSize: Fonts.sizeMicro
        font.weight: Fonts.weightMedium
    }
}
