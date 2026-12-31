import QtQuick
import QtQuick.Layouts
import "../../assets"
import "../../components"

// Reusable frosted glass notification card used by both ToastOverlay and NotificationCenter.
GlassPanel {
    id: root

    property int entryId: -1
    property string appName: "System"
    property string summary: ""
    property string body: ""
    property string urgency: "normal"   // "low" | "normal" | "critical"
    property string icon: ""
    property string timeLabel: ""
    property string actionsJson: "[]"
    property bool compact: false

    signal closeRequested(int entryId)
    signal actionTriggered(int entryId, string actionId)
    signal hoverChanged(bool hovered)

    readonly property color urgencyColor: {
        if (urgency === "critical") return Colors.accentDanger;
        if (urgency === "low") return Colors.textMuted;
        return Colors.accentPrimary;
    }

    readonly property var parsedActions: {
        try {
            var arr = JSON.parse(actionsJson || "[]");
            return Array.isArray(arr) ? arr : [];
        } catch (e) {
            return [];
        }
    }

    readonly property bool hasImageIcon: icon.length > 0 && (icon.indexOf("file://") === 0 || icon.indexOf("image://") === 0 || icon.indexOf("/") === 0)
    readonly property string appInitial: appName.length > 0 ? appName.charAt(0).toUpperCase() : "N"

    radius: Colors.radiusMedium
    elevation: compact ? 0 : 2
    highlighted: urgency === "critical"
    borderColor: urgency === "critical" ? Colors.alpha(Colors.accentDanger, 0.65) : Colors.borderGlass
    leftPadding: 14
    rightPadding: 12
    topPadding: 10
    bottomPadding: 10
    implicitWidth: 332
    implicitHeight: mainCol.implicitHeight + topPadding + bottomPadding

    HoverHandler {
        id: cardHover
        onHoveredChanged: root.hoverChanged(hovered)
    }

    // Subtle left urgency accent bar
    Rectangle {
        width: 3
        radius: 1.5
        color: root.urgencyColor
        anchors.left: parent.left
        anchors.leftMargin: -9
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 2
        anchors.bottomMargin: 2
        opacity: root.urgency === "low" ? 0.45 : 0.90
    }

    ColumnLayout {
        id: mainCol
        width: parent.width
        spacing: 6

        // Header: app badge, app name, timestamp, close button
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                width: 22
                height: 22
                radius: 7
                color: Colors.alpha(root.urgencyColor, 0.20)
                border.width: 1
                border.color: Colors.alpha(root.urgencyColor, 0.35)
                clip: true
                Layout.alignment: Qt.AlignVCenter

                Image {
                    anchors.fill: parent
                    source: root.hasImageIcon ? root.icon : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: root.hasImageIcon && status === Image.Ready
                }

                Text {
                    anchors.centerIn: parent
                    text: root.appInitial
                    color: root.urgencyColor
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeMicro
                    font.weight: Fonts.weightBold
                    visible: !root.hasImageIcon
                }
            }

            Text {
                text: root.appName
                color: Colors.textSecondary
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeSmall
                font.weight: Fonts.weightMedium
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text: root.timeLabel
                color: Colors.textMuted
                font.family: Fonts.mono
                font.pixelSize: Fonts.sizeMicro
                font.features: Fonts.tabularFeatures
            }

            Rectangle {
                width: 20
                height: 20
                radius: 10
                color: closeMouse.containsMouse ? Colors.bgGlassHover : "transparent"
                opacity: (cardHover.hovered || root.urgency === "critical") ? 1.0 : 0.45

                Behavior on opacity {
                    NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
                }

                Text {
                    anchors.centerIn: parent
                    text: "×"
                    color: Colors.textSecondary
                    font.pixelSize: 13
                    font.weight: Fonts.weightBold
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested(root.entryId)
                }
            }
        }

        // Summary line
        Text {
            visible: root.summary.length > 0
            text: root.summary
            color: Colors.textPrimary
            font.family: Fonts.ui
            font.pixelSize: Fonts.sizeBody
            font.weight: Fonts.weightSemiBold
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        // Body text
        Text {
            visible: root.body.length > 0
            text: root.body
            color: Colors.textSecondary
            font.family: Fonts.ui
            font.pixelSize: Fonts.sizeSmall + 1
            wrapMode: Text.Wrap
            maximumLineCount: root.compact ? 3 : 4
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        // Optional notification action buttons
        RowLayout {
            visible: root.parsedActions.length > 0
            spacing: 6
            Layout.topMargin: 2
            Layout.fillWidth: true

            Repeater {
                model: root.parsedActions.slice(0, 3)

                delegate: GlassButton {
                    required property var modelData
                    text: modelData.label
                    horizontalPadding: 10
                    verticalPadding: 4
                    implicitHeight: 26
                    radius: Colors.radiusSmall
                    onClicked: root.actionTriggered(root.entryId, modelData.id)
                }
            }
        }
    }
}
