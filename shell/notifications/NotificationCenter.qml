pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../../assets"
import "../../components"
import "../../services"

// Persistent in-session notification history view embedded in the Control Center.
ColumnLayout {
    id: root

    spacing: 10

    // Header actions: DND toggle + Clear All
    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: NotificationService.history.count > 0
                ? (NotificationService.history.count + " Notification" + (NotificationService.history.count === 1 ? "" : "s"))
                : "Notifications"
            color: Colors.textSecondary
            font.family: Fonts.ui
            font.pixelSize: Fonts.sizeSmall
            font.weight: Fonts.weightSemiBold
            Layout.fillWidth: true
        }

        GlassButton {
            text: NotificationService.dnd ? "DND On" : "DND Off"
            active: NotificationService.dnd
            pill: true
            horizontalPadding: 10
            verticalPadding: 4
            implicitHeight: 26
            onClicked: NotificationService.toggleDnd()
        }

        GlassButton {
            text: "Clear All"
            subtle: true
            pill: true
            enabled: NotificationService.hasHistory
            horizontalPadding: 10
            verticalPadding: 4
            implicitHeight: 26
            onClicked: NotificationService.clearHistory()
        }
    }

    // Empty state
    Rectangle {
        visible: !NotificationService.hasHistory
        Layout.fillWidth: true
        Layout.preferredHeight: 220
        radius: Colors.radiusMedium
        color: Colors.bgGlassSubtle
        border.width: 1
        border.color: Colors.borderGlass

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 6

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: 34
                height: 34
                radius: 17
                color: Colors.alpha(Colors.accentPrimary, 0.14)
                border.width: 1
                border.color: Colors.alpha(Colors.accentPrimary, 0.30)

                GlassIcon {
                    anchors.centerIn: parent
                    name: NotificationService.dnd ? "bell-off" : "bell"
                    size: 16
                    color: NotificationService.dnd ? Colors.accentWarning : Colors.accentPrimary
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "All caught up"
                color: Colors.textPrimary
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeBody
                font.weight: Fonts.weightSemiBold
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: NotificationService.dnd
                    ? "Do Not Disturb is active"
                    : "New alerts will appear here"
                color: Colors.textMuted
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeSmall
            }
        }
    }

    // Scrollable history list
    ListView {
        id: historyList
        visible: NotificationService.hasHistory
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 220
        Layout.maximumHeight: 390
        spacing: 8
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: NotificationService.history

        displaced: Transition {
            NumberAnimation { property: "y"; duration: Colors.animFast; easing.type: Easing.OutCubic }
        }

        delegate: NotificationCard {
            id: histCard
            required property var model

            width: historyList.width
            compact: true
            entryId: histCard.model.entryId
            appName: histCard.model.appName
            summary: histCard.model.summary
            body: histCard.model.body
            urgency: histCard.model.urgency
            icon: histCard.model.icon
            timeLabel: histCard.model.timeLabel
            actionsJson: histCard.model.actionsJson

            onCloseRequested: function(id) { NotificationService.removeHistoryItem(id); }
            onActionTriggered: function(id, actionId) { NotificationService.invokeAction(id, actionId); }
        }
    }
}
