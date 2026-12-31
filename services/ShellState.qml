pragma Singleton
import QtQuick

// Shared UI state across ndf's bar, Control Center, Notification Center,
// Command Palette, System Dashboard, and desktop widgets layer.
QtObject {
    id: root

    // Control Center overlay
    property bool controlCenterOpen: false
    // 0 = Quick Controls, 1 = Alerts / Notifications
    property int controlCenterTab: 0

    // System Dashboard modal
    property bool dashboardOpen: false
    // 0 = Overview, 1 = Processes & Services, 2 = Storage, 3 = Display, 4 = Keybinds, 5 = Appearance
    property int dashboardTab: 0

    // Command Palette modal
    property bool commandPaletteOpen: false

    // Desktop Glass Cards & Bottom Dock visibility
    property bool widgetsVisible: true
    property bool showBottomBar: true
    property bool showSystemCard: true
    property bool showNetworkCard: true
    property bool showClockCard: true
    property bool showTogglesCard: true
    property bool showWeatherCard: false   // Opt-in to avoid unexpected network calls

    // Connectivity convenience states (visual toggles for Control Center cluster)
    property bool airplaneMode: false
    property bool hotspotEnabled: false

    // Display & Power state
    property bool nightLightEnabled: false
    property int nightLightTemp: 0         // 0 = off, else Kelvin (e.g. 4500, 3200, 2500)
    property string powerMode: "balanced"  // "power-saver" | "balanced" | "performance"

    function openControlCenter(tabIndex) {
        if (tabIndex !== undefined)
            controlCenterTab = tabIndex;
        commandPaletteOpen = false;
        dashboardOpen = false;
        controlCenterOpen = true;
    }

    function closeControlCenter() {
        controlCenterOpen = false;
    }

    function toggleControlCenter(tabIndex) {
        if (controlCenterOpen && (tabIndex === undefined || controlCenterTab === tabIndex)) {
            controlCenterOpen = false;
        } else {
            openControlCenter(tabIndex);
        }
    }

    function openDashboard(tabIndex) {
        if (tabIndex !== undefined)
            dashboardTab = tabIndex;
        controlCenterOpen = false;
        commandPaletteOpen = false;
        dashboardOpen = true;
    }

    function closeDashboard() {
        dashboardOpen = false;
    }

    function toggleDashboard(tabIndex) {
        if (dashboardOpen && (tabIndex === undefined || dashboardTab === tabIndex))
            dashboardOpen = false;
        else
            openDashboard(tabIndex);
    }

    function toggleCommandPalette() {
        const next = !commandPaletteOpen;
        commandPaletteOpen = next;
        if (next) {
            controlCenterOpen = false;
            dashboardOpen = false;
        }
    }

    function closeCommandPalette() {
        commandPaletteOpen = false;
    }

    function toggleWidgets() {
        widgetsVisible = !widgetsVisible;
    }

    function cyclePowerMode() {
        if (powerMode === "power-saver")
            powerMode = "balanced";
        else if (powerMode === "balanced")
            powerMode = "performance";
        else
            powerMode = "power-saver";
    }
}
