import QtQuick
import QtQuick.Effects
import "../assets"

// Frosted "Neon Glass" surface primitive.
// Pairs translucent QML tint, specular vertical sheen, crisp 1px outer/inner rim,
// and an optional non-muddying soft drop shadow with compositor blur rules.
Item {
    id: root

    // Geometry & appearance
    property int radius: Colors.cornerRadius
    // Elevation levels: 0 = base glass, 1 = elevated glass, 2 = hover/focus glass
    property int elevation: 0
    property color surfaceColor: Colors.glassForElevation(elevation)
    property color borderColor: highlighted ? Colors.borderAccent : Colors.borderGlass
    property int borderWidth: 1
    property bool highlighted: false
    property bool specularEnabled: true
    property bool innerRimEnabled: true

    // Soft outer shadow (masked out behind the panel so glass interior stays crisp)
    property bool shadowEnabled: elevation > 0
    property real shadowBlur: elevation > 1 ? 0.85 : 0.60
    property int shadowOffsetY: elevation > 1 ? 10 : 6
    property color shadowColor: Colors.shadowColor

    // Optional hover interaction for card-style panels
    property bool interactive: false
    property alias hovered: hoverHandler.hovered

    // Inner content padding
    property int padding: 0
    property int leftPadding: padding
    property int rightPadding: padding
    property int topPadding: padding
    property int bottomPadding: padding
    property bool clipContent: false

    default property alias content: contentItem.data

    // Computed fill color accounting for interactive hover state
    readonly property color _effectiveSurfaceColor: (interactive && hoverHandler.hovered)
        ? Colors.bgGlassHover
        : surfaceColor

    readonly property color _effectiveBorderColor: (interactive && hoverHandler.hovered && !highlighted)
        ? Colors.borderGlassStrong
        : borderColor

    implicitWidth: contentItem.childrenRect.width + leftPadding + rightPadding
    implicitHeight: contentItem.childrenRect.height + topPadding + bottomPadding

    // Soft drop shadow rendered behind the surface without tinting the glass fill
    Rectangle {
        id: shadowSource
        anchors.fill: parent
        radius: root.radius
        color: "#000000"
        visible: false
    }

    MultiEffect {
        id: shadowEffect
        anchors.fill: shadowSource
        source: shadowSource
        visible: root.shadowEnabled
        shadowEnabled: root.shadowEnabled
        shadowColor: root.shadowColor
        shadowBlur: root.shadowBlur
        shadowVerticalOffset: root.shadowOffsetY
        shadowHorizontalOffset: 0
        autoPaddingEnabled: true

        // Mask out the panel interior so translucent glass isn't darkened by its own shadow
        maskEnabled: true
        maskInverted: true
        maskSource: shadowSource
        maskThresholdMin: 0.5
        maskSpreadAtMin: 0.0
    }

    // Main translucent frosted glass body
    Rectangle {
        id: surface
        anchors.fill: parent
        radius: root.radius
        color: root._effectiveSurfaceColor
        border.width: root.borderWidth
        border.color: root._effectiveBorderColor
        antialiasing: true

        Behavior on color {
            ColorAnimation { duration: Colors.animNormal; easing.type: Colors.animEasing }
        }

        Behavior on border.color {
            ColorAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }

        Behavior on radius {
            NumberAnimation { duration: Colors.animNormal; easing.type: Colors.animEasing }
        }

        // Subtle vertical light-catch sheen across the glass surface
        Rectangle {
            anchors.fill: parent
            anchors.margins: root.borderWidth
            radius: Math.max(0, root.radius - root.borderWidth)
            visible: root.specularEnabled
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: Colors.innerSheenTop }
                GradientStop { position: 0.35; color: "transparent" }
                GradientStop { position: 1.0; color: Colors.innerSheenBottom }
            }
        }

        // Crisp 1px inset top/edge specular rim
        Rectangle {
            anchors.fill: parent
            anchors.margins: root.borderWidth
            radius: Math.max(0, root.radius - root.borderWidth)
            color: "transparent"
            border.width: 1
            border.color: root.highlighted
                ? Colors.alpha(Colors.accentPrimary, 0.28)
                : Colors.alpha(Colors.specularTop, Colors.isDark ? 0.45 : 0.65)
            opacity: root.innerRimEnabled ? 1.0 : 0.0
            antialiasing: true

            Behavior on opacity {
                NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
            }
        }
    }

    // Optional hover tracker for interactive glass cards
    HoverHandler {
        id: hoverHandler
        enabled: root.interactive
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    // Child content container
    Item {
        id: contentItem
        anchors.fill: parent
        anchors.leftMargin: root.leftPadding
        anchors.rightMargin: root.rightPadding
        anchors.topMargin: root.topPadding
        anchors.bottomMargin: root.bottomPadding
        clip: root.clipContent
    }
}
