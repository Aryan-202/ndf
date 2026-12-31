import QtQuick
import Quickshell
import Quickshell.Io
import "assets"
import "services"
import "shell/bar"
import "shell/notifications"
import "shell/controlcenter"
import "shell/launcher"
import "desktop"

// ndf — Glassmorphic NixOS / Hyprland Desktop Shell Entry Point
ShellRoot {
    id: root

    // Eagerly instantiate background coordinators so OSD, telemetry & D-Bus notifications stay active
    readonly property OsdService _osdService: OsdService
    readonly property NotificationService _notificationService: NotificationService
    readonly property SystemStats _systemStats: SystemStats

    // Load declarative or saved user preferences from ${XDG_CONFIG_HOME:-$HOME/.config}/ndf/state.json
    Process {
        id: stateLoader
        running: true
        command: ["sh", "-c", "cat \"${XDG_CONFIG_HOME:-$HOME/.config}/ndf/state.json\" 2>/dev/null || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.trim();
                if (!raw)
                    return;
                try {
                    const cfg = JSON.parse(raw);
                    if (cfg.mode === "dark" || cfg.mode === "light" || cfg.mode === "auto")
                        Colors.setMode(cfg.mode);
                    if (typeof cfg.glassOpacity === "number")
                        Colors.glassOpacity = Colors.clamp(cfg.glassOpacity, 0.15, 1.00);
                    if (typeof cfg.borderOpacity === "number")
                        Colors.borderOpacity = Colors.clamp(cfg.borderOpacity, 0.08, 0.65);
                    if (typeof cfg.blurIntensity === "number")
                        Colors.blurIntensity = Colors.clamp(cfg.blurIntensity, 0.0, 1.0);
                    if (typeof cfg.cornerRadius === "number")
                        Colors.cornerRadius = Math.round(Colors.clamp(cfg.cornerRadius, 6, 30));
                    if (typeof cfg.accent === "string" && cfg.accent.length > 0)
                        Colors.setAccent(cfg.accent);
                    if (typeof cfg.widgetsVisible === "boolean")
                        ShellState.widgetsVisible = cfg.widgetsVisible;
                    if (typeof cfg.showBottomBar === "boolean")
                        ShellState.showBottomBar = cfg.showBottomBar;
                    if (typeof cfg.showClockCard === "boolean")
                        ShellState.showClockCard = cfg.showClockCard;
                    if (typeof cfg.showSystemCard === "boolean")
                        ShellState.showSystemCard = cfg.showSystemCard;
                    if (typeof cfg.showNetworkCard === "boolean")
                        ShellState.showNetworkCard = cfg.showNetworkCard;
                    if (typeof cfg.showTogglesCard === "boolean")
                        ShellState.showTogglesCard = cfg.showTogglesCard;
                    if (typeof cfg.showWeatherCard === "boolean")
                        ShellState.showWeatherCard = cfg.showWeatherCard;
                } catch (e) {
                    console.warn("ndf: ignoring invalid state.json:", e);
                }
            }
        }
    }

    // IPC endpoints for compositor keybinds (`qs ipc call ndf <method>`)
    IpcHandler {
        target: "ndf"

        function launcher(): void {
            ShellState.toggleCommandPalette();
        }

        function controlcenter(): void {
            ShellState.toggleControlCenter(0);
        }

        function notifications(): void {
            ShellState.toggleControlCenter(1);
        }

        function dashboard(tab: string): void {
            const map = {
                "overview": 0,
                "processes": 1,
                "storage": 2,
                "display": 3,
                "keybinds": 4,
                "appearance": 5
            };
            const idx = (tab && map[tab.toLowerCase()] !== undefined) ? map[tab.toLowerCase()] : 0;
            ShellState.toggleDashboard(idx);
        }

        function keybinds(): void {
            ShellState.toggleDashboard(4);
        }

        function widgets(): void {
            ShellState.toggleWidgets();
        }

        function theme(mode: string): void {
            if (mode === "dark" || mode === "light" || mode === "auto")
                Colors.setMode(mode);
            else
                Colors.toggleTheme();
        }
    }

    // Pinned desktop frosted glass cards (bottom layer)
    DesktopWidgets {}

    // Floating glass top bar & morphing center Motion Island (per-monitor)
    TopBar {}

    // Floating Liquid Glass bottom taskbar / app dock (per-monitor)
    BottomBar {}

    // Floating glass notification popup toaster (top-right overlay)
    ToastOverlay {}

    // Glass Control Center & Notification Center drawer
    ControlCenter {}

    // Tabbed System Dashboard modal (Overview, Processes, Storage, Display, Keybinds, Appearance)
    SystemDashboard {}

    // Centered fuzzy Command Palette (`qs ipc call ndf launcher`)
    CommandPalette {}
}
