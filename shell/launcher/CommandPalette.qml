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
PanelWindow {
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
        { kind: "action", label: "Dashboard: Overview", subtitle: "Open system bento overview", key: "dash:0" },
        { kind: "action", label: "Dashboard: Processes & Services", subtitle: "Inspect CPU/RAM & systemd user units", key: "dash:1" },
        { kind: "action", label: "Dashboard: Storage & Disks", subtitle: "Mount points & cache cleanup", key: "dash:2" },
        { kind: "action", label: "Dashboard: Display & Color", subtitle: "Brightness, night light & theme", key: "dash:3" },
        { kind: "action", label: "Dashboard: Keybinds Cheatsheet", subtitle: "View Hyprland shortcuts", key: "dash:4" },
        { kind: "action", label: "Dashboard: Appearance", subtitle: "Glass opacity, radius & Nix snippet", key: "dash:5" },
        { kind: "action", label: "Control Center: Notifications", subtitle: "Open notification history & DND", key: "cc:1" },
        { kind: "action", label: "Theme: Toggle Dark / Light", subtitle: "Switch active Neon Glass palette", key: "theme:toggle" },
        { kind: "action", label: "Theme: Auto (Time-Based)", subtitle: "Sync with themes/auto.nix schedule", key: "theme:auto" },
        { kind: "action", label: "Toggle Desktop Widgets", subtitle: "Show/hide pinned glass cards", key: "widgets:toggle" },
        { kind: "action", label: "Reload Quickshell", subtitle: "Restart ndf shell cleanly", key: "sys:reload" },
        { kind: "action", label: "Lock Screen", subtitle: "hyprlock / swaylock", key: "sys:lock" },
        { kind: "action", label: "Reboot System", subtitle: "systemctl reboot", key: "sys:reboot" },
        { kind: "action", label: "Power Off", subtitle: "systemctl poweroff", key: "sys:poweroff" }
    ]

    readonly property var filteredItems: {
        var q = query.trim().toLowerCase();
        var source = builtInItems.concat(allItems);
        if (!q)
            return source.slice(0, 12);

        var scored = [];
        for (var i = 0; i < source.length; i++) {
            var item = source[i];
            var hay = (item.label + " " + (item.subtitle || "")).toLowerCase();
            var idx = hay.indexOf(q);
            var score = -1;
            if (idx === 0)
                score = 1000;
            else if (idx > 0)
                score = 500 - idx;
            else {
                // Lightweight subsequence fuzzy match
                var qi = 0;
                for (var hi = 0; hi < hay.length && qi < q.length; hi++) {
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

        var k = item.key || "";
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
            "    [ -n \"$name\" ] && [ -n \"$exec_cmd\" ] && printf '%s\\t%s\\t%s\\n' \"$name\" \"$comment\" \"$exec_cmd\"; " +
            "  done; " +
            "done | awk -F'\\t' '!seen[$1]++' | head -n 150"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.split("\n");
                var apps = [];
                for (var i = 0; i < lines.length; i++) {
                    var line = lines[i].trim();
                    if (!line) continue;
                    var parts = line.split("\t");
                    if (parts.length < 3) continue;
                    apps.push({
                        kind: "app",
                        label: parts[0],
                        subtitle: parts[1] || "Application",
                        exec: parts[2]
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

                    Text {
                        text: "⌘"
                        color: Colors.accentPrimary
                        font.family: Fonts.ui
                        font.pixelSize: Fonts.sizeTitle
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
                Layout.preferredHeight: Math.min(360, paletteWindow.filteredItems.length * 46)
                clip: true
                spacing: 4
                model: paletteWindow.filteredItems
                currentIndex: paletteWindow.selectedIndex

                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool isSelected: index === paletteWindow.selectedIndex

                    width: resultList.width
                    height: 42
                    radius: Colors.radiusMedium
                    color: isSelected
                        ? Colors.bgGlassActive
                        : (rowMouse.containsMouse ? Colors.bgGlassSubtle : "transparent")
                    border.width: isSelected ? 1 : 0
                    border.color: Colors.borderAccent

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        Rectangle {
                            width: 8
                            height: 8
                            radius: 4
                            color: modelData.kind === "action" ? Colors.accentPrimary : Colors.accentSuccess
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            Text {
                                text: modelData.label
                                color: Colors.textPrimary
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeBody
                                font.weight: isSelected ? Fonts.weightSemiBold : Fonts.weightMedium
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: modelData.subtitle || ""
                                color: Colors.textMuted
                                font.family: Fonts.ui
                                font.pixelSize: Fonts.sizeMicro
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        Text {
                            text: modelData.kind === "action" ? "Action" : "App"
                            color: isSelected ? Colors.accentPrimary : Colors.textMuted
                            font.family: Fonts.mono
                            font.pixelSize: Fonts.sizeMicro
                        }
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: paletteWindow.selectedIndex = index
                        onClicked: paletteWindow.executeItem(modelData)
                    }
                }
            }
        }
    }
}
