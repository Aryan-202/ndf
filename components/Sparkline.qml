import QtQuick
import "../assets"

// Minimalist Canvas sparkline for live telemetry cards (CPU, RAM, network throughput).
Canvas {
    id: root

    property var values: []
    property real maxValue: 100
    property color strokeColor: Colors.accentPrimary
    property real lineWidth: 1.8
    property bool fillGradient: true

    implicitWidth: 160
    implicitHeight: 38

    onValuesChanged: requestPaint()
    onMaxValueChanged: requestPaint()
    onStrokeColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        if (!values || values.length < 2 || width <= 4 || height <= 4)
            return;

        var peak = maxValue;
        if (peak <= 0) {
            peak = 1;
            for (var p = 0; p < values.length; p++) {
                if (values[p] > peak)
                    peak = values[p];
            }
        }

        var pad = 2;
        var w = width - pad * 2;
        var h = height - pad * 2;
        var stepX = w / Math.max(1, values.length - 1);

        ctx.beginPath();
        for (var i = 0; i < values.length; i++) {
            var v = Math.max(0, Math.min(peak, values[i] || 0));
            var x = pad + i * stepX;
            var y = pad + h - (v / peak) * h;
            if (i === 0)
                ctx.moveTo(x, y);
            else
                ctx.lineTo(x, y);
        }

        ctx.strokeStyle = strokeColor;
        ctx.lineWidth = lineWidth;
        ctx.lineJoin = "round";
        ctx.lineCap = "round";
        ctx.stroke();

        if (fillGradient) {
            ctx.lineTo(pad + (values.length - 1) * stepX, height);
            ctx.lineTo(pad, height);
            ctx.closePath();

            var grad = ctx.createLinearGradient(0, 0, 0, height);
            grad.addColorStop(0.0, Colors.alpha(strokeColor, 0.28));
            grad.addColorStop(1.0, Colors.alpha(strokeColor, 0.0));
            ctx.fillStyle = grad;
            ctx.fill();
        }
    }
}
