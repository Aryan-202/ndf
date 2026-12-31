pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../assets"
import "../../services"

// Floating Neon Glass notification toaster anchored top-right below the TopBar.
// Automatically hidden when there are no active popups.
PanelWindow {
    id: toastWindow

    visible: NotificationService.hasPopups && !ShellState.controlCenterOpen
    color: "transparent"
    exclusiveZone: 0

    anchors {
        top: true
        right: true
    }

    margins {
        top: 56
        right: 12
    }

    implicitWidth: 356
    implicitHeight: Math.min(540, Math.max(80, popupList.contentHeight + 24))

    WlrLayershell.namespace: "ndf-notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    ListView {
        id: popupList
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        spacing: 10
        interactive: false
        verticalLayoutDirection: ListView.TopToBottom
        model: NotificationService.popups

        add: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Colors.animNormal; easing.type: Easing.OutCubic }
                NumberAnimation { property: "x"; from: 32; to: 0; duration: Colors.animSlow; easing.type: Easing.OutCubic }
            }
        }

        remove: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Colors.animFast; easing.type: Easing.InCubic }
                NumberAnimation { property: "x"; to: 36; duration: Colors.animFast; easing.type: Easing.InCubic }
            }
        }

        displaced: Transition {
            NumberAnimation { property: "y"; duration: Colors.animNormal; easing.type: Easing.OutCubic }
        }

        delegate: NotificationCard {
            id: toastCard
            required property var model

            width: popupList.width
            entryId: toastCard.model.entryId
            appName: toastCard.model.appName
            summary: toastCard.model.summary
            body: toastCard.model.body
            urgency: toastCard.model.urgency
            icon: toastCard.model.icon
            timeLabel: toastCard.model.timeLabel
            actionsJson: toastCard.model.actionsJson

            onCloseRequested: function(id) { NotificationService.dismissPopup(id); }
            onActionTriggered: function(id, actionId) { NotificationService.invokeAction(id, actionId); }
            onHoverChanged: function(hovered) {
                if (hovered)
                    NotificationService.pausePopup(toastCard.model.entryId);
                else
                    NotificationService.resumePopup(toastCard.model.entryId);
            }
        }
    }
}
