pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../assets"
import "../../services"

// Android-style top-center heads-up notification banner.
// Slides smoothly down from above the top edge, pauses on hover, supports click-to-activate
// and swipe-up dismissal, and slides back up cleanly before hiding.
// qmllint disable uncreatable-type
PanelWindow {
// qmllint enable uncreatable-type
    id: bannerWindow

    readonly property int targetTopOffset: 54
    readonly property int maxBannerWidth: 400
    readonly property bool shouldShow: NotificationService.hasPopups && !ShellState.controlCenterOpen
    readonly property int popupCount: NotificationService.popups.count

    property bool windowActive: false
    property bool bannerShown: false
    property real dragOffsetY: 0

    // Snapshot of the newest popup so exit animation plays with full content
    property int currentEntryId: -1
    property string currentAppName: ""
    property string currentSummary: ""
    property string currentBody: ""
    property string currentUrgency: "normal"
    property string currentIcon: ""
    property string currentTimeLabel: ""
    property string currentActionsJson: "[]"

    function _syncFromHead() {
        if (NotificationService.popups.count === 0)
            return;
        const head = NotificationService.popups.get(0);
        currentEntryId = head.entryId;
        currentAppName = head.appName || "System";
        currentSummary = head.summary || "";
        currentBody = head.body || "";
        currentUrgency = head.urgency || "normal";
        currentIcon = head.icon || "";
        currentTimeLabel = head.timeLabel || "";
        currentActionsJson = head.actionsJson || "[]";
    }

    function _present() {
        exitHideTimer.stop();
        _syncFromHead();
        dragOffsetY = 0;
        windowActive = true;
        Qt.callLater(function() {
            bannerWindow.bannerShown = true;
        });
    }

    function _retract() {
        bannerShown = false;
        exitHideTimer.restart();
    }

    onShouldShowChanged: {
        if (shouldShow)
            _present();
        else if (windowActive)
            _retract();
    }

    // Update content immediately when a newer notification arrives while visible
    Connections {
        target: NotificationService.popups
        function onCountChanged() {
            if (bannerWindow.shouldShow) {
                bannerWindow._syncFromHead();
                if (!bannerWindow.bannerShown)
                    bannerWindow._present();
            } else if (bannerWindow.windowActive) {
                bannerWindow._retract();
            }
        }
    }

    Timer {
        id: exitHideTimer
        interval: 240
        repeat: false
        onTriggered: {
            if (!bannerWindow.shouldShow) {
                bannerWindow.windowActive = false;
                bannerWindow.dragOffsetY = 0;
            }
        }
    }

    visible: windowActive
    color: "transparent"
    exclusiveZone: 0

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: Math.max(170, targetTopOffset + bannerCard.height + 36)

    WlrLayershell.namespace: "ndf-notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    // Click-through mask: only the heads-up banner intercepts pointer events
    mask: Region {
        Region { item: bannerCard }
    }

    // Subtle stacked peek when a 2nd notification is queued underneath
    Rectangle {
        visible: bannerWindow.popupCount > 1 && bannerWindow.bannerShown
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(200, bannerCard.width - 28)
        height: 18
        radius: 14
        y: bannerCard.y + bannerCard.height - 10
        color: Colors.bgGlassDark
        border.width: 1
        border.color: Colors.borderGlassOuter
        opacity: bannerWindow.bannerShown ? 0.72 : 0.0

        Behavior on opacity {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
    }

    // Primary top-center heads-up banner
    NotificationCard {
        id: bannerCard
        headsUp: true
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(bannerWindow.maxBannerWidth, bannerWindow.width - 28)

        entryId: bannerWindow.currentEntryId
        appName: bannerWindow.currentAppName
        summary: bannerWindow.currentSummary
        body: bannerWindow.currentBody
        urgency: bannerWindow.currentUrgency
        icon: bannerWindow.currentIcon
        timeLabel: bannerWindow.currentTimeLabel
        actionsJson: bannerWindow.currentActionsJson

        y: bannerWindow.bannerShown
            ? (bannerWindow.targetTopOffset + Math.min(0, bannerWindow.dragOffsetY))
            : (-height - 24)
        opacity: bannerWindow.bannerShown ? 1.0 : 0.0

        Behavior on y {
            NumberAnimation {
                duration: bannerWindow.bannerShown ? 260 : 220
                easing.type: bannerWindow.bannerShown ? Easing.OutCubic : Easing.InCubic
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: bannerWindow.bannerShown ? 220 : 180
                easing.type: bannerWindow.bannerShown ? Easing.OutCubic : Easing.InCubic
            }
        }

        onCloseRequested: function(id) { NotificationService.dismissPopup(id); }
        onClicked: function(id) { NotificationService.activatePopup(id); }
        onActionTriggered: function(id, actionId) { NotificationService.invokeAction(id, actionId); }
        onHoverChanged: function(hovered) {
            if (hovered)
                NotificationService.pausePopup(bannerWindow.currentEntryId);
            else
                NotificationService.resumePopup(bannerWindow.currentEntryId);
        }

        // Swipe-up gesture to dismiss immediately
        DragHandler {
            id: swipeHandler
            target: null
            xAxis.enabled: false
            yAxis.enabled: true
            onTranslationChanged: {
                if (active)
                    bannerWindow.dragOffsetY = Math.min(0, translation.y);
            }
            onActiveChanged: {
                if (!active) {
                    if (bannerWindow.dragOffsetY < -24)
                        NotificationService.dismissPopup(bannerWindow.currentEntryId);
                    else
                        bannerWindow.dragOffsetY = 0;
                }
            }
        }
    }
}
