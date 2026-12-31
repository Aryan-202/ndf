import QtQuick
import QtQuick.Effects
import "../assets"

// Liquid Glass surface primitive with crystalline translucency, smoked legibility veil,
// diagonal/top specular sheen, crisp double rim border, and soft outer shadow.
Item {
    id: root

    // Geometry & appearance
    property int radius: Colors.cornerRadius
    // Elevation levels: 0 = light veil, 1 = elevated crystal, 2 = modal crystal
    property int elevation: 0
    property color surfaceColor: Colors.glassForElevation(elevation)
    property color backingColor: Colors.bgGlassDark
    property bool smokedBacking: true
    property color borderColor: highlighted ? Colors.borderGlassTop : Colors.borderGlassOuter
    property int borderWidth: 1
    property bool highlighted: false
    property bool specularEnabled: true
    property bool innerRimEnabled: true

    // Soft outer depth shadow (masked out behind panel so glass interior stays clear)
    property bool shadowEnabled: elevation > 0
    property real shadowBlur: elevation > 1 ? 0.75 : 0.50
    property int shadowOffsetY: elevation > 1 ? 10 : 5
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

    readonly property color _effectiveSurfaceColor: (interactive && hoverHandler.hovered)
        ? Colors.bgGlassHover
        : surfaceColor

    readonly property color _effectiveBorderColor: (interactive && hoverHandler.hovered && !highlighted)
        ? Colors.borderGlassStrong
        : borderColor

    implicitWidth: contentItem.childrenRect.width + leftPadding + rightPadding
    implicitHeight: contentItem.childrenRect.height + topPadding + bottomPadding

    // Shadow source (rendered behind panel without darkening the clear glass interior)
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

        maskEnabled: true
        maskInverted: true
        maskSource: shadowSource
        maskThresholdMin: 0.5
        maskSpreadAtMin: 0.0
    }

    // 1. Subtle smoked glass backing layer (keeps white text readable over bright wallpapers)
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.backingColor
        visible: root.smokedBacking
        antialiasing: true

        Behavior on color {
            ColorAnimation { duration: Colors.animNormal; easing.type: Colors.animEasing }
        }
        Behavior on radius {
            NumberAnimation { duration: Colors.animNormal; easing.type: Colors.animEasing }
        }
    }

    // 2. Main crystal translucent surface + crisp 1px outer rim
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

        // 3. Diagonal / top specular sheen gradient
        Rectangle {
            anchors.fill: parent
            anchors.margins: root.borderWidth
            radius: Math.max(0, root.radius - root.borderWidth)
            visible: root.specularEnabled
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: Colors.specularTop }
                GradientStop { position: 0.25; color: Colors.specularMid }
                GradientStop { position: 1.0; color: Colors.specularBottom }
            }
        }

        // 4. Inner curved glass rim (subtle bevel around all sides)
        Rectangle {
            anchors.fill: parent
            anchors.margins: root.borderWidth
            radius: Math.max(0, root.radius - root.borderWidth)
            color: "transparent"
            border.width: 1
            border.color: root.highlighted
                ? Qt.rgba(1.0, 1.0, 1.0, 0.34)
                : Colors.borderGlassBottom
            opacity: root.innerRimEnabled ? 1.0 : 0.0
            antialiasing: true
        }

        // 5. Crisp top specular bevel catch-light (thick liquid glass edge)
        Rectangle {
            visible: root.innerRimEnabled && root.width > 40
            height: 1.5
            anchors.top: parent.top
            anchors.topMargin: root.borderWidth
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Math.min(root.radius, root.width * 0.22)
            anchors.rightMargin: Math.min(root.radius, root.width * 0.22)
            radius: 1
            opacity: Colors.isDark ? 0.85 : 0.95
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.20; color: Colors.borderGlassTop }
                GradientStop { position: 0.80; color: Colors.borderGlassTop }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }
    }

    HoverHandler {
        id: hoverHandler
        enabled: root.interactive
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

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
