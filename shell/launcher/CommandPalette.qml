pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../assets"
import "../../components"
import "../../services"

// Centered frosted glass Command Palette with fuzzy search across:
// - Applications (.desktop entries from standard XDG/NixOS paths)
// - Quick system actions (Lock, Reboot, Theme, Widgets, Reload Quickshell)
// - ndf Dashboard views
// qmllint disable uncreatable-type
PanelWindow {
// qmllint enable uncreatable-type
    id: paletteWindow

    visible: ShellState.commandPaletteOpen
    color: "transparent"
    exclusiveZone: 0

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.namespace: "ndf-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property string query: ""
    property int selectedIndex: 0
    property var allItems: []
    property bool _appsLoaded: false

    readonly property var builtInItems: [
        { kind: "action", iconName: "layout",   label: "Dashboard: Overview", subtitle: "Open system bento overview", key: "dash:0" },
        { kind: "action", iconName: "cpu",      label: "Dashboard: Processes & Services", subtitle: "Inspect CPU/RAM & systemd user units", key: "dash:1" },
        { kind: "action", iconName: "disk",     label: "Dashboard: Storage & Disks", subtitle: "Mount points & cache cleanup", key: "dash:2" },
        { kind: "action", iconName: "monitor",  label: "Dashboard: Display & Color", subtitle: "Brightness, night light & theme", key: "dash:3" },
        { kind: "action", iconName: "keyboard", label: "Dashboard: Keybinds Cheatsheet", subtitle: "View Hyprland shortcuts", key: "dash:4" },
        { kind: "action", iconName: "sliders",  label: "Dashboard: Appearance", subtitle: "Glass opacity, radius & Nix snippet", key: "dash:5" },
        { kind: "action", iconName: "bell",     label: "Control Center: Notifications", subtitle: "Open notification history & DND", key: "cc:1" },
        { kind: "action", iconName: Colors.isDark ? "sun" : "moon", label: "Theme: Toggle Dark / Light", subtitle: "Switch active Liquid Glass palette", key: "theme:toggle" },
        { kind: "action", iconName: "sun",      label: "Theme: Auto (Time-Based)", subtitle: "Sync with themes/auto.nix schedule", key: "theme:auto" },
        { kind: "action", iconName: "layout",   label: "Toggle Desktop Widgets", subtitle: "Show/hide pinned glass cards", key: "widgets:toggle" },
        { kind: "action", iconName: "refresh",  label: "Reload Quickshell", subtitle: "Restart ndf shell cleanly", key: "sys:reload" },
        { kind: "action", iconName: "lock",     label: "Lock Screen", subtitle: "hyprlock / swaylock", key: "sys:lock" },
        { kind: "action", iconName: "refresh",  label: "Reboot System", subtitle: "systemctl reboot", key: "sys:reboot" },
        { kind: "action", iconName: "power",    label: "Power Off", subtitle: "systemctl poweroff", key: "sys:poweroff" }
    ]

    function resolveAppIcon(iconName) {
        if (!iconName || iconName.length === 0)
            return "";
        if (iconName.indexOf("file://") === 0)
            return iconName;
        if (iconName.indexOf("/") === 0)
            return "file://" + iconName;
        const resolved = Quickshell.iconPath(iconName, true);
        return resolved ? resolved : "";
    }

    readonly property var filteredItems: {
        const q = query.trim().toLowerCase();
        const source = builtInItems.concat(allItems);
        if (!q)
            return source.slice(0, 12);

        const scored = [];
        for (let i = 0; i < source.length; i++) {
            const item = source[i];
            const hay = (item.label + " " + (item.subtitle || "")).toLowerCase();
            const idx = hay.indexOf(q);
            let score = -1;
            if (idx === 0)
                score = 1000;
            else if (idx > 0)
                score = 500 - idx;
            else {
                // Lightweight subsequence fuzzy match
                let qi = 0;
                for (let hi = 0; hi < hay.length && qi < q.length; hi++) {
                    if (hay.charAt(hi) === q.charAt(qi))
                        qi++;
                }
                if (qi === q.length)
                    score = 100 - (hay.length - q.length);
            }
            if (score > 0)
                scored.push({ item: item, score: score + (item.kind === "action" ? 15 : 0) });
        }
        scored.sort(function(a, b) { return b.score - a.score; });
        return scored.slice(0, 12).map(function(s) { return s.item; });
    }

    onVisibleChanged: {
        if (visible) {
            query = "";
            selectedIndex = 0;
            if (!_appsLoaded)
                appScanProc.running = true;
            searchInput.forceActiveFocus();
        }
    }

    onFilteredItemsChanged: {
        if (selectedIndex >= filteredItems.length)
            selectedIndex = Math.max(0, filteredItems.length - 1);
    }

    function executeItem(item) {
        if (!item)
            return;
        ShellState.closeCommandPalette();

        if (item.kind === "app") {
            Quickshell.execDetached(["sh", "-c", item.exec]);
            return;
        }

        const k = item.key || "";
        if (k.indexOf("dash:") === 0) {
            ShellState.openDashboard(parseInt(k.slice(5), 10));
        } else if (k === "cc:1") {
            ShellState.openControlCenter(1);
        } else if (k === "theme:toggle") {
            Colors.toggleTheme();
        } else if (k === "theme:auto") {
            Colors.setMode("auto");
        } else if (k === "widgets:toggle") {
            ShellState.toggleWidgets();
        } else if (k === "sys:reload") {
            Quickshell.reload(false);
        } else if (k === "sys:lock") {
            Quickshell.execDetached(["sh", "-c", "command -v hyprlock >/dev/null 2>&1 && hyprlock || (command -v swaylock >/dev/null 2>&1 && swaylock) || loginctl lock-session"]);
        } else if (k === "sys:reboot") {
            Quickshell.execDetached(["systemctl", "reboot"]);
        } else if (k === "sys:poweroff") {
            Quickshell.execDetached(["systemctl", "poweroff"]);
        }
    }

    // Scan .desktop files dynamically without hardcoded usernames
    Process {
        id: appScanProc
        command: [
            "sh", "-c",
            "for d in \"$HOME/.local/share/applications\" /run/current-system/sw/share/applications /usr/share/applications /usr/local/share/applications; do " +
            "  [ -d \"$d\" ] || continue; " +
            "  for f in \"$d\"/*.desktop; do " +
            "    [ -r \"$f\" ] || continue; " +
            "    grep -qi '^NoDisplay=true' \"$f\" && continue; " +
            "    name=$(grep -m1 '^Name=' \"$f\" | cut -d= -f2-); " +
            "    exec_cmd=$(grep -m1 '^Exec=' \"$f\" | cut -d= -f2- | sed -E 's/ %[a-zA-Z]//g'); " +
            "    comment=$(grep -m1 '^Comment=' \"$f\" | cut -d= -f2-); " +
            "    icon=$(grep -m1 '^Icon=' \"$f\" | cut -d= -f2-); " +
            "    [ -n \"$name\" ] && [ -n \"$exec_cmd\" ] && printf '%s\\t%s\\t%s\\t%s\\n' \"$name\" \"$comment\" \"$exec_cmd\" \"$icon\"; " +
            "  done; " +
            "done | awk -F'\\t' '!seen[$1]++' | head -n 200"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n");
                const apps = [];
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (!line) continue;
                    const parts = line.split("\t");
                    if (parts.length < 3) continue;
                    apps.push({
                        kind: "app",
                        label: parts[0],
                        subtitle: parts[1] || "Application",
                        exec: parts[2],
                        icon: parts.length >= 4 ? parts[3].trim() : ""
                    });
                }
                paletteWindow.allItems = apps;
                paletteWindow._appsLoaded = true;
            }
        }
    }

    // Dim scrim backdrop — click outside to dismiss
    Rectangle {
        anchors.fill: parent
        color: Colors.scrim

        MouseArea {
            anchors.fill: parent
            onClicked: ShellState.closeCommandPalette()
        }
    }

    // Centered glass modal
    GlassPanel {
        id: modal
        width: Math.min(580, paletteWindow.width - 48)
        radius: Colors.radiusXLarge
        elevation: 2
        padding: 16
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Math.max(96, paletteWindow.height * 0.16)
        implicitHeight: col.implicitHeight + topPadding + bottomPadding

        MouseArea { anchors.fill: parent; z: -1 }

        ColumnLayout {
            id: col
            width: parent.width
            spacing: 12

            // Search input bar
            Rectangle {
                Layout.fillWidth: true
                height: 44
                radius: Colors.radiusMedium
                color: Colors.bgGlassSubtle
                border.width: 1
                border.color: searchInput.activeFocus ? Colors.borderAccent : Colors.borderGlass

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 10

                    GlassIcon {
                        name: "search"
                        size: 16
                        color: Colors.accentPrimary
                        Layout.alignment: Qt.AlignVCenter
                    }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        color: Colors.textPrimary
                        selectionColor: Colors.alpha(Colors.accentPrimary, 0.35)
                        font.family: Fonts.ui
                        font.pixelSize: Fonts.sizeTitle
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true

                        onTextChanged: {
                            paletteWindow.query = text;
                            paletteWindow.selectedIndex = 0;
                        }

                        Keys.onEscapePressed: ShellState.closeCommandPalette()
                        Keys.onDownPressed: {
                            if (paletteWindow.filteredItems.length > 0)
                                paletteWindow.selectedIndex = (paletteWindow.selectedIndex + 1) % paletteWindow.filteredItems.length;
                        }
                        Keys.onUpPressed: {
                            if (paletteWindow.filteredItems.length > 0)
                                paletteWindow.selectedIndex = (paletteWindow.selectedIndex - 1 + paletteWindow.filteredItems.length) % paletteWindow.filteredItems.length;
                        }
                        Keys.onReturnPressed: {
                            paletteWindow.executeItem(paletteWindow.filteredItems[paletteWindow.selectedIndex]);
                        }
                        Keys.onEnterPressed: {
                            paletteWindow.executeItem(paletteWindow.filteredItems[paletteWindow.selectedIndex]);
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Search apps, actions, or dashboard views…"
                            color: Colors.textMuted
                            font: parent.font
                            visible: parent.text.length === 0
                        }
                    }

                    Text {
                        text: "ESC"
                        color: Colors.textMuted
                        font.family: Fonts.mono
                        font.pixelSize: Fonts.sizeMicro
                    }
                }
            }

            // Results list
            ListView {
                id: resultList
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(392, paletteWindow.filteredItems.length * 50)
                clip: true
                spacing: 4
                model: paletteWindow.filteredItems
                currentIndex: paletteWindow.selectedIndex

                delegate: Rectangle {
                    id: resultRow
                    required property var modelData
                    required property int index
                    readonly property bool isSelected: resultRow.index === paletteWindow.selectedIndex
                    readonly property bool isAction: resultRow.modelData.kind === "action"
                    readonly property string resolvedIcon: resultRow.isAction ? "" : paletteWindow.resolveAppIcon(resultRow.modelData.icon || "")

                    width: resultList.width
                    height: 46
                    radius: Colors.radiusMedium
                    color: resultRow.isSelected
                        ? Colors.bgGlassActive
                        : (rowMouse.containsMouse ? Colors.bgGlassSubtle : "transparent")
                    border.width: resultRow.isSelected ? 1 : 0
                    border.color: Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.36) : Colors.borderGlassOuter

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 12
                        spacing: 12

                        // 28x28 frosted icon slot (real app icon or GlassIcon for actions/fallback)
                        Rectangle {
                            width: 28
                            height: 28
                            radius: 7
                            color: resultRow.isAction
                                ? Colors.alpha(Colors.accentActiveCircle, 0.22)
                                : (Colors.isDark ? Qt.rgba(1.0, 1.0, 1.0, 0.10) : Qt.rgba(0.08, 0.09, 0.12, 0.06))
                            border.width: 1
                            border.color: resultRow.isAction
                                ? Colors.alpha(Colors.accentActiveCircle, 0.42)
                                : Colors.borderGlassOuter
                            Layout.alignment: Qt.AlignVCenter

                            // Real desktop app icon (checked via Quickshell.iconPath(..., true))
                            Image {
                                id: appImg
                                anchors.centerIn: parent
                                width: 22
                                height: 22
                                source: (!resultRow.isAction && resultRow.resolvedIcon.length > 0) ? resultRow.resolvedIcon : ""
                                sourceSize: Qt.size(48, 48)
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                                visible: !resultRow.isAction && resultRow.resolvedIcon.length > 0 && status === Image.Ready
                            }

                            // Fallback GlassIcon for apps without a theme icon or failed load
                            GlassIcon {
                                anchors.centerIn: parent
                                visible: !resultRow.isAction && (resultRow.resolvedIcon.length === 0 || appImg.status !== Image.Ready)
                                name: (resultRow.modelData.label + " " + (resultRow.modelData.subtitle || "")).toLowerCase().indexOf("terminal") !== -1
                                    ? "terminal"
                                    : "layout"
                                size: 15
                                color: Colors.textSecondary
                            }

                            // Built-in action GlassIcon
                            GlassIcon {
                                anchors.centerIn: parent
                                visible: resultRow.isAction
                                name: resultRow.modelData.iconName || "settings"
                                size: 15
                                color: resultRow.isSelected ? "#FFFFFF" : Colors.textPrimary
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            Text {
                                text: resultRow.modelData.label
                                color: Colors.textPrimary
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeBody
                                font.weight: resultRow.isSelected ? Fonts.weightSemiBold : Fonts.weightMedium
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: resultRow.modelData.subtitle || ""
                                color: Colors.textMuted
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeMicro
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        Text {
                            text: resultRow.isAction ? "Action" : "App"
                            color: resultRow.isSelected ? Colors.textPrimary : Colors.textMuted
                            font.family: Fonts.mono
                            font.pixelSize: Fonts.sizeMicro
                        }
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: paletteWindow.selectedIndex = resultRow.index
                        onClicked: paletteWindow.executeItem(resultRow.modelData)
                    }
                }
            }
        }
    }
}
