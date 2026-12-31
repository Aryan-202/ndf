import QtQuick
import QtQuick.Effects
import "../assets"

// Tinted SVG icon renderer for lucide/currentColor assets under assets/icons/.
// Uses an alpha mask so any stroke color (including black/currentColor) tints accurately.
Item {
    id: root

    property url source: ""
    property color color: Colors.textPrimary
    property int size: 16

    implicitWidth: size
    implicitHeight: size

    Image {
        id: iconMask
        anchors.fill: parent
        source: root.source
        sourceSize.width: root.size * 2
        sourceSize.height: root.size * 2
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        visible: false
    }

    Rectangle {
        id: tintFill
        anchors.fill: parent
        color: root.color
        visible: false

        Behavior on color {
            ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: tintFill
        maskEnabled: true
        maskSource: iconMask
        maskThresholdMin: 0.0
        maskSpreadAtMin: 1.0
    }
}
