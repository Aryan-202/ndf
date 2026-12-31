import QtQuick
import QtQuick.Layouts
import "../../assets"
import "../../components"
import "../../services"

// Center "Motion Island" — a compact frosted glass pill that smoothly morphs between:
// 1. Transient system events (volume/brightness OSD, Wi-Fi/BT toast, low battery)
// 2. Active MPRIS media (compact indicator + hover/click expanded mini-player)
// 3. Idle tabular clock & date pill
GlassPanel {
    id: root

    property int barHeight: 38
    property bool pinnedExpanded: false
    property string currentTime: Qt.formatTime(new Date(), "HH:mm")
    property string currentDateShort: Qt.formatDate(new Date(), "d MMM")
    property string currentDateLong: Qt.formatDate(new Date(), "dddd, d MMMM")

    readonly property bool isOsdActive: OsdService.eventActive
    readonly property bool isOsdSlider: isOsdActive && (OsdService.eventKind === "volume" || OsdService.eventKind === "brightness")
    readonly property bool isMediaActive: !isOsdActive && MediaService.hasMedia
    readonly property bool isExpanded: (islandHover.hovered || pinnedExpanded) && !isOsdActive

    // Determine current visual mode
    readonly property string stateMode: {
        if (isOsdSlider) return "osd_slider";
        if (isOsdActive) return "osd_toast";
        if (isMediaActive && isExpanded) return "media_expanded";
        if (isMediaActive) return "media_compact";
        if (isExpanded) return "idle_expanded";
        return "idle";
    }

    implicitWidth: {
        switch (stateMode) {
        case "osd_slider":     return 252;
        case "osd_toast":      return 268;
        case "media_expanded": return 352;
        case "media_compact":  return 240;
        case "idle_expanded":  return 244;
        default:               return 146;
        }
    }

    implicitHeight: {
        switch (stateMode) {
        case "media_expanded": return 108;
        case "osd_toast":      return 44;
        case "idle_expanded":  return 44;
        default:               return barHeight;
        }
    }

    radius: stateMode === "media_expanded" ? Colors.radiusXLarge : Colors.radiusPill
    elevation: isExpanded || isOsdActive ? 2 : 1
    highlighted: isOsdActive && (OsdService.eventKind === "battery" ? true : false)
    borderColor: {
        if (isOsdActive && OsdService.eventKind === "battery")
            return Colors.alpha(Colors.accentWarning, 0.7);
        if (isOsdActive || isExpanded)
            return Colors.borderAccent;
        return Colors.borderGlass;
    }
    clipContent: true

    Behavior on implicitWidth {
        NumberAnimation { duration: Colors.animSlow; easing.type: Easing.OutCubic }
    }
    Behavior on implicitHeight {
        NumberAnimation { duration: Colors.animSlow; easing.type: Easing.OutCubic }
    }

    // Keep clock fresh without excessive polling
    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: {
            var now = new Date();
            root.currentTime = Qt.formatTime(now, "HH:mm");
            root.currentDateShort = Qt.formatDate(now, "d MMM");
            root.currentDateLong = Qt.formatDate(now, "dddd, d MMMM");
        }
    }

    HoverHandler {
        id: islandHover
    }

    // Click to pin/unpin expanded state or dismiss active OSD
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.isOsdActive)
                OsdService.dismiss();
            else
                root.pinnedExpanded = !root.pinnedExpanded;
        }
    }

    // -------------------------------------------------------------------------
    // 1. IDLE STATE (Clock & Date)
    // -------------------------------------------------------------------------
    RowLayout {
        anchors.centerIn: parent
        spacing: 8
        opacity: (root.stateMode === "idle" || root.stateMode === "idle_expanded") ? 1.0 : 0.0
        visible: opacity > 0.01

        Behavior on opacity {
            NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }

        Text {
            text: root.currentTime
            color: Colors.textPrimary
            font.family: Fonts.mono
            font.pixelSize: Fonts.sizeBody
            font.weight: Fonts.weightBold
            font.features: Fonts.tabularFeatures
            Layout.alignment: Qt.AlignVCenter
        }

        Rectangle {
            width: 3
            height: 3
            radius: 1.5
            color: Colors.accentPrimary
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            text: root.stateMode === "idle_expanded" ? root.currentDateLong : root.currentDateShort
            color: Colors.textSecondary
            font.family: Fonts.ui
            font.pixelSize: Fonts.sizeSmall
            font.weight: Fonts.weightMedium
            Layout.alignment: Qt.AlignVCenter
        }
    }

    // -------------------------------------------------------------------------
    // 2. MEDIA COMPACT STATE
    // -------------------------------------------------------------------------
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 12
        spacing: 8
        opacity: root.stateMode === "media_compact" ? 1.0 : 0.0
        visible: opacity > 0.01

        Behavior on opacity {
            NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }

        // Album art thumbnail
        Rectangle {
            width: 24
            height: 24
            radius: 12
            color: Colors.alpha(Colors.accentPrimary, 0.20)
            border.width: 1
            border.color: Colors.borderGlass
            clip: true
            Layout.alignment: Qt.AlignVCenter

            Image {
                anchors.fill: parent
                source: MediaService.artUrl
                fillMode: Image.PreserveAspectCrop
                visible: MediaService.artUrl.length > 0
                smooth: true
            }

            Rectangle {
                anchors.centerIn: parent
                width: 8
                height: 8
                radius: 4
                color: Colors.accentPrimary
                visible: MediaService.artUrl.length === 0
            }
        }

        Text {
            text: MediaService.title || MediaService.identity
            color: Colors.textPrimary
            font.family: Fonts.ui
            font.pixelSize: Fonts.sizeSmall + 1
            font.weight: Fonts.weightMedium
            elide: Text.ElideRight
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
        }

        // Equalizer bars
        Row {
            spacing: 2
            Layout.alignment: Qt.AlignVCenter

            Repeater {
                model: 3
                delegate: Rectangle {
                    required property int index
                    width: 3
                    radius: 1.5
                    color: Colors.accentPrimary
                    anchors.verticalCenter: parent.verticalCenter
                    height: MediaService.isPlaying ? (index === 1 ? 13 : 9) : 4

                    SequentialAnimation on height {
                        running: MediaService.isPlaying && root.stateMode === "media_compact"
                        loops: Animation.Infinite
                        NumberAnimation {
                            to: index === 0 ? 12 : (index === 1 ? 6 : 13)
                            duration: 280 + index * 90
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            to: index === 0 ? 5 : (index === 1 ? 14 : 6)
                            duration: 280 + index * 90
                            easing.type: Easing.InOutSine
                        }
                    }
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // 3. MEDIA EXPANDED MINI-PLAYER
    // -------------------------------------------------------------------------
    Item {
        anchors.fill: parent
        anchors.margins: 14
        opacity: root.stateMode === "media_expanded" ? 1.0 : 0.0
        visible: opacity > 0.01

        Behavior on opacity {
            NumberAnimation { duration: Colors.animNormal; easing.type: Colors.animEasing }
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                // Larger album art
                Rectangle {
                    width: 52
                    height: 52
                    radius: Colors.radiusMedium
                    color: Colors.alpha(Colors.accentPrimary, 0.18)
                    border.width: 1
                    border.color: Colors.borderGlass
                    clip: true
                    Layout.alignment: Qt.AlignVCenter

                    Image {
                        anchors.fill: parent
                        source: MediaService.artUrl
                        fillMode: Image.PreserveAspectCrop
                        visible: MediaService.artUrl.length > 0
                        smooth: true
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "♫"
                        color: Colors.accentPrimary
                        font.pixelSize: 22
                        visible: MediaService.artUrl.length === 0
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: MediaService.title || "No Track Title"
                        color: Colors.textPrimary
                        font.family: Fonts.ui
                        font.pixelSize: Fonts.sizeSubtitle
                        font.weight: Fonts.weightSemiBold
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        text: MediaService.artist || MediaService.identity
                        color: Colors.textMuted
                        font.family: Fonts.ui
                        font.pixelSize: Fonts.sizeSmall
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                // Controls (prev / play-pause / next)
                Row {
                    spacing: 4
                    Layout.alignment: Qt.AlignVCenter

                    // Previous
                    Rectangle {
                        width: 28
                        height: 28
                        radius: 14
                        color: prevArea.containsMouse ? Colors.bgGlassHover : "transparent"
                        opacity: MediaService.canGoPrevious ? 1.0 : 0.35

                        Text {
                            anchors.centerIn: parent
                            text: "◀"
                            color: Colors.textPrimary
                            font.pixelSize: 10
                        }

                        MouseArea {
                            id: prevArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: MediaService.previous()
                        }
                    }

                    // Play / Pause
                    Rectangle {
                        width: 32
                        height: 32
                        radius: 16
                        color: Colors.accentPrimary
                        opacity: MediaService.canTogglePlaying ? 1.0 : 0.5
                        scale: playArea.pressed ? 0.92 : 1.0

                        Behavior on scale {
                            NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: MediaService.isPlaying ? "❚❚" : "▶"
                            color: Colors.textOnAccent
                            font.pixelSize: MediaService.isPlaying ? 9 : 11
                        }

                        MouseArea {
                            id: playArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: MediaService.togglePlaying()
                        }
                    }

                    // Next
                    Rectangle {
                        width: 28
                        height: 28
                        radius: 14
                        color: nextArea.containsMouse ? Colors.bgGlassHover : "transparent"
                        opacity: MediaService.canGoNext ? 1.0 : 0.35

                        Text {
                            anchors.centerIn: parent
                            text: "▶"
                            color: Colors.textPrimary
                            font.pixelSize: 10
                        }

                        MouseArea {
                            id: nextArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: MediaService.next()
                        }
                    }
                }
            }

            // Playback progress bar
            Rectangle {
                Layout.fillWidth: true
                height: 4
                radius: 2
                color: Colors.isDark ? Colors.alpha("#ffffff", 0.12) : Colors.alpha("#1e2030", 0.12)

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    radius: 2
                    color: Colors.accentPrimary
                    width: parent.width * MediaService.progress

                    Behavior on width {
                        NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
                    }
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // 4. TRANSIENT OSD SLIDER (Volume / Brightness)
    // -------------------------------------------------------------------------
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 10
        opacity: root.stateMode === "osd_slider" ? 1.0 : 0.0
        visible: opacity > 0.01

        Behavior on opacity {
            NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }

        GlassIcon {
            visible: OsdService.eventKind === "volume"
            source: Assets.soundIcon(Math.round(OsdService.eventValue * 100), OsdService.eventMuted)
            size: 16
            color: OsdService.eventMuted ? Colors.accentDanger : Colors.accentPrimary
            Layout.alignment: Qt.AlignVCenter
        }

        // Brightness sun icon (vector, no font-glyph dependency)
        Rectangle {
            visible: OsdService.eventKind === "brightness"
            width: 14
            height: 14
            radius: 7
            color: Colors.accentWarning
            border.width: 2
            border.color: Colors.alpha(Colors.accentWarning, 0.35)
            Layout.alignment: Qt.AlignVCenter
        }

        Rectangle {
            Layout.fillWidth: true
            height: 6
            radius: 3
            color: Colors.isDark ? Colors.alpha("#ffffff", 0.14) : Colors.alpha("#1e2030", 0.14)
            Layout.alignment: Qt.AlignVCenter

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                radius: 3
                color: {
                    if (OsdService.eventKind === "volume" && OsdService.eventMuted)
                        return Colors.accentDanger;
                    if (OsdService.eventKind === "brightness")
                        return Colors.accentWarning;
                    return Colors.accentPrimary;
                }
                width: parent.width * Math.max(0.0, Math.min(1.0, OsdService.eventMuted ? 0.0 : OsdService.eventValue))

                Behavior on width {
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }
            }
        }

        Text {
            text: OsdService.eventMuted ? "Mute" : (Math.round(OsdService.eventValue * 100) + "%")
            color: Colors.textPrimary
            font.family: Fonts.mono
            font.pixelSize: Fonts.sizeSmall
            font.weight: Fonts.weightBold
            font.features: Fonts.tabularFeatures
            Layout.preferredWidth: 36
            horizontalAlignment: Text.AlignRight
            Layout.alignment: Qt.AlignVCenter
        }
    }

    // -------------------------------------------------------------------------
    // 5. TRANSIENT TOAST (Wi-Fi / Bluetooth / Battery Low)
    // -------------------------------------------------------------------------
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 10
        opacity: root.stateMode === "osd_toast" ? 1.0 : 0.0
        visible: opacity > 0.01

        Behavior on opacity {
            NumberAnimation { duration: Colors.animFast; easing.type: Colors.animEasing }
        }

        GlassIcon {
            visible: OsdService.eventKind === "wifi"
            source: Assets.wifiIcon(OsdService.eventFlag ? 100 : 0, OsdService.eventFlag)
            size: 16
            color: OsdService.eventFlag ? Colors.accentSuccess : Colors.textMuted
            Layout.alignment: Qt.AlignVCenter
        }

        GlassIcon {
            visible: OsdService.eventKind === "bluetooth"
            source: Assets.btIcon(OsdService.eventFlag, false)
            size: 16
            color: OsdService.eventFlag ? Colors.accentPrimary : Colors.textMuted
            Layout.alignment: Qt.AlignVCenter
        }

        Rectangle {
            visible: OsdService.eventKind === "battery"
            width: 10
            height: 10
            radius: 5
            color: Colors.accentWarning
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Text {
                text: OsdService.eventTitle
                color: Colors.textPrimary
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeSmall + 1
                font.weight: Fonts.weightSemiBold
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                visible: OsdService.eventSubtitle.length > 0
                text: OsdService.eventSubtitle
                color: Colors.textMuted
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeMicro
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
    }
}
