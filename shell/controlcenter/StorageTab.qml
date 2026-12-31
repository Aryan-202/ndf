pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../../assets"
import "../../components"
import "../../services"

// Dashboard Tab 2: Mount points, space usage bars, ~/.cache inspection & Nix GC trigger.
ColumnLayout {
    id: root

    spacing: 12

    onVisibleChanged: {
        if (visible) {
            SystemStats.refreshDisks();
            SystemStats.refreshCacheSize();
        }
    }

    Component.onCompleted: {
        if (visible) {
            SystemStats.refreshDisks();
            SystemStats.refreshCacheSize();
        }
    }

    // Disks list
    ListView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 200
        clip: true
        spacing: 8
        model: SystemStats.disksModel

        delegate: Rectangle {
            id: diskRow
            required property string mount
            required property string used
            required property string size
            required property string avail
            required property int percent
            width: ListView.view.width
            height: 64
            radius: Colors.radiusMedium
            color: Colors.bgGlassSubtle
            border.width: 1
            border.color: Colors.borderGlass

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: diskRow.mount
                        color: Colors.textPrimary
                        font.family: Fonts.mono
                        font.pixelSize: Fonts.sizeBody
                        font.weight: Fonts.weightSemiBold
                        Layout.fillWidth: true
                    }
                    Text {
                        text: diskRow.used + " / " + diskRow.size + " (" + diskRow.avail + " free)"
                        color: Colors.textSecondary
                        font.family: Fonts.mono
                        font.pixelSize: Fonts.sizeSmall
                        font.features: Fonts.tabularFeatures
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 8
                    radius: 4
                    color: Colors.isDark ? Colors.alpha("#ffffff", 0.10) : Colors.alpha("#1e2030", 0.10)

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        radius: 4
                        width: parent.width * Math.max(0.0, Math.min(1.0, diskRow.percent / 100.0))
                        color: diskRow.percent >= 90 ? Colors.accentDanger
                            : (diskRow.percent >= 75 ? Colors.accentWarning : Colors.accentPrimary)
                    }
                }
            }
        }
    }

    // Cache & Nix GC actions card
    Rectangle {
        Layout.fillWidth: true
        height: 64
        radius: Colors.radiusMedium
        color: Colors.bgGlassSubtle
        border.width: 1
        border.color: Colors.borderGlass

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: "Cache & Cleanup"
                    color: Colors.textPrimary
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeBody
                    font.weight: Fonts.weightSemiBold
                }

                Text {
                    text: "~/.cache size: " + SystemStats.cacheSizeLabel
                    color: Colors.textMuted
                    font.family: Fonts.mono
                    font.pixelSize: Fonts.sizeSmall
                    font.features: Fonts.tabularFeatures
                }
            }

            GlassButton {
                text: "Rescan"
                iconName: "refresh"
                iconSize: 13
                subtle: true
                pill: true
                horizontalPadding: 12
                verticalPadding: 5
                implicitHeight: 30
                onClicked: {
                    SystemStats.refreshDisks();
                    SystemStats.refreshCacheSize();
                }
            }

            GlassButton {
                text: SystemStats.hasNix ? "Nix GC (-d)" : "Nix N/A"
                iconName: "trash"
                iconSize: 13
                active: SystemStats.hasNix
                enabled: SystemStats.hasNix
                pill: true
                horizontalPadding: 12
                verticalPadding: 5
                implicitHeight: 30
                onClicked: SystemStats.runNixGarbageCollect()
            }
        }
    }
}
