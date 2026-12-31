import QtQuick
import QtQuick.Layouts
import "../../assets"
import "../../components"
import "../../services"

// Dashboard Tab 1: Top CPU/RAM processes + systemd --user services with Restart/Stop actions.
ColumnLayout {
    id: root

    property int subTab: 0   // 0 = Processes, 1 = User Services
    spacing: 10

    function refreshActive() {
        if (subTab === 0)
            SystemStats.refreshProcesses();
        else
            SystemStats.refreshServices();
    }

    onVisibleChanged: {
        if (visible)
            refreshActive();
    }

    Component.onCompleted: {
        if (visible)
            refreshActive();
    }

    onSubTabChanged: refreshActive()

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        GlassButton {
            text: "Processes"
            active: root.subTab === 0
            subtle: root.subTab !== 0
            pill: true
            horizontalPadding: 12
            verticalPadding: 5
            implicitHeight: 28
            onClicked: root.subTab = 0
        }

        GlassButton {
            text: "User Services"
            active: root.subTab === 1
            subtle: root.subTab !== 1
            pill: true
            horizontalPadding: 12
            verticalPadding: 5
            implicitHeight: 28
            onClicked: root.subTab = 1
        }

        Item { Layout.fillWidth: true }

        GlassButton {
            text: "Refresh"
            iconName: "refresh"
            iconSize: 13
            subtle: true
            pill: true
            horizontalPadding: 10
            verticalPadding: 5
            implicitHeight: 28
            onClicked: root.refreshActive()
        }
    }

    // Processes list
    ListView {
        visible: root.subTab === 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 260
        clip: true
        spacing: 4
        model: SystemStats.processesModel

        delegate: Rectangle {
            width: ListView.view.width
            height: 34
            radius: Colors.radiusSmall
            color: index % 2 === 0 ? Colors.bgGlassSubtle : "transparent"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 10

                Text {
                    text: model.pid
                    color: Colors.textMuted
                    font.family: Fonts.mono
                    font.pixelSize: Fonts.sizeSmall
                    font.features: Fonts.tabularFeatures
                    Layout.preferredWidth: 56
                }

                Text {
                    text: model.name
                    color: Colors.textPrimary
                    font.family: Fonts.ui
                    font.pixelSize: Fonts.sizeBody
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: "CPU " + model.cpu + "%"
                    color: parseFloat(model.cpu) > 30 ? Colors.accentWarning : Colors.accentPrimary
                    font.family: Fonts.mono
                    font.pixelSize: Fonts.sizeSmall
                    font.features: Fonts.tabularFeatures
                    Layout.preferredWidth: 82
                    horizontalAlignment: Text.AlignRight
                }

                Text {
                    text: "MEM " + model.mem + "%"
                    color: Colors.accentSuccess
                    font.family: Fonts.mono
                    font.pixelSize: Fonts.sizeSmall
                    font.features: Fonts.tabularFeatures
                    Layout.preferredWidth: 82
                    horizontalAlignment: Text.AlignRight
                }
            }
        }
    }

    // systemd --user services list
    ListView {
        visible: root.subTab === 1
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 260
        clip: true
        spacing: 5
        model: SystemStats.servicesModel

        delegate: Rectangle {
            width: ListView.view.width
            height: 44
            radius: Colors.radiusSmall
            color: Colors.bgGlassSubtle
            border.width: 1
            border.color: Colors.borderGlass

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 10
                spacing: 10

                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    color: model.activeState === "active"
                        ? Colors.accentSuccess
                        : (model.activeState === "failed" ? Colors.accentDanger : Colors.textMuted)
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        text: model.unit
                        color: Colors.textPrimary
                        font.family: Fonts.mono
                        font.pixelSize: Fonts.sizeSmall + 1
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        text: model.activeState + " (" + model.subState + ")"
                        color: Colors.textMuted
                        font.family: Fonts.ui
                        font.pixelSize: Fonts.sizeMicro
                    }
                }

                GlassButton {
                    text: "Restart"
                    horizontalPadding: 9
                    verticalPadding: 4
                    implicitHeight: 26
                    radius: Colors.radiusSmall
                    onClicked: SystemStats.controlUserService(model.unit, "restart")
                }

                GlassButton {
                    text: model.activeState === "active" ? "Stop" : "Start"
                    subtle: true
                    horizontalPadding: 9
                    verticalPadding: 4
                    implicitHeight: 26
                    radius: Colors.radiusSmall
                    onClicked: SystemStats.controlUserService(model.unit, model.activeState === "active" ? "stop" : "start")
                }
            }
        }
    }
}
