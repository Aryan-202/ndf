import QtQuick
import QtQuick.Layouts
import "../assets"
import "../components"
import "../services"

// Pinned desktop frosted glass clock, date, and optional local weather card.
GlassPanel {
    id: root

    property string timeStr: Qt.formatTime(new Date(), "HH:mm")
    property string secStr: Qt.formatTime(new Date(), "ss")
    property string dateStr: Qt.formatDate(new Date(), "dddd, d MMMM")

    width: 280
    elevation: 1
    padding: 18
    radius: Colors.radiusLarge
    implicitHeight: col.implicitHeight + topPadding + bottomPadding

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: {
            const now = new Date();
            root.timeStr = Qt.formatTime(now, "HH:mm");
            root.secStr = Qt.formatTime(now, "ss");
            root.dateStr = Qt.formatDate(now, "dddd, d MMMM");
        }
    }

    ColumnLayout {
        id: col
        width: parent.width
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: root.timeStr
                color: Colors.textPrimary
                font.family: Fonts.mono
                font.pixelSize: Fonts.sizeClock
                font.weight: Fonts.weightBold
                font.features: Fonts.tabularFeatures
            }

            Text {
                text: ":" + root.secStr
                color: Colors.accentPrimary
                font.family: Fonts.mono
                font.pixelSize: Fonts.sizeTitle
                font.weight: Fonts.weightMedium
                font.features: Fonts.tabularFeatures
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: 7
            }

            Item { Layout.fillWidth: true }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: root.dateStr
                color: Colors.textSecondary
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeBody
                font.weight: Fonts.weightMedium
                Layout.fillWidth: true
            }

            Text {
                visible: ShellState.showWeatherCard && SystemStats.weatherText.length > 0
                text: SystemStats.weatherText
                color: Colors.textPrimary
                font.family: Fonts.ui
                font.pixelSize: Fonts.sizeSmall
                font.weight: Fonts.weightSemiBold
            }
        }
    }
}
