# ndf — Glassmorphic NixOS & Hyprland Desktop Rice

**ndf** (`aryan-202/ndf`) is an open-source, Neon Glass desktop shell for **NixOS** and **Arch Linux (Hyprland)** built with **Quickshell (QML)**, declarative **Nix** modules, and lightweight Linux-native telemetry scripts.

## Features

- **Neon Glass Design System:** Translucent tinted surfaces, `1px` specular rims, vertical sheen, masked soft drop shadows, tabular numerals (`Inter` + `JetBrainsMono Nerd Font`), and live **Dark / Light / Auto** theming synced with `themes/*.nix`.
- **Floating Top Bar & Motion Island:** Per-monitor frosted top bar with dynamic Hyprland workspace pills, external `StatusNotifier` system tray, self-contained inline vector status icons (Wi-Fi, Bluetooth, Volume, Battery, Theme), and a morphing center Motion Island (clock/date, MPRIS mini-player, volume/brightness OSD, Wi-Fi/BT/battery toasts).
- **Notification Toaster & Center:** Native `org.freedesktop.Notifications` daemon with animated floating popups, hover-to-pause timers, in-session history, unread badge, action buttons, and Do Not Disturb mode.
- **Control Center & 6-Tab System Dashboard:**
  - **Quick Controls:** Wi-Fi, Bluetooth, DND, Theme toggle, Volume/Brightness sliders, compact media card, and live opacity/radius tuning.
  - **Overview:** Bento grid of CPU/RAM/Disk/Temp/Uptime/Battery health with sparklines.
  - **Processes & Services:** Top CPU/RAM processes + `systemctl --user` services with Restart/Stop/Start.
  - **Storage:** Mount point usage bars, `~/.cache` inspection, and `nix-collect-garbage -d`.
  - **Display:** Brightness slider, night-light warmth presets (`hyprsunset` / `wlsunset`), and theme mode selector.
  - **Keybinds:** Live `hyprctl binds -j` cheatsheet with curated fallback.
  - **Appearance:** Live opacity, border, blur, radius, accent swatches, widget toggles, `state.json` persistence, and Nix config snippet preview.
- **Pinned Desktop Glass Cards:** Optional `WlrLayer.Bottom` Clock/Weather, System Monitor (CPU/RAM/GPU/Disk donuts + sparkline), Network throughput, and Quick Toggles cards.
- **Command Palette:** Centered fuzzy launcher over `.desktop` apps, Dashboard views, theme/widget toggles, Lock, Reboot, Power Off, and Quickshell reload.

## Repository Structure

```text
ndf/
├── shell.qml              # Quickshell entry point, IPC handler & state loader
├── flake.nix              # Flake exporting Home Manager & NixOS font modules
├── install.sh             # Cross-distro installer (NixOS & Arch)
├── assets/                # Colors, Fonts, Assets icon-key mapper singletons
├── components/            # GlassPanel, GlassButton, GlassSlider, GlassIcon, Sparkline, DonutGauge
├── services/              # Audio, Network, Bluetooth, Brightness, Media, Notifications, SystemStats, ShellState
├── shell/
│   ├── bar/               # TopBar, MotionIsland, Workspaces, SystemTray
│   ├── notifications/     # NotificationCard, ToastOverlay, NotificationCenter
│   ├── controlcenter/     # ControlCenter, QuickToggleTile, SystemDashboard + 6 tabs
│   └── launcher/          # CommandPalette
├── desktop/               # Pinned LayerShell desktop glass cards
├── scripts/               # telemetry.sh (single-pass /proc & /sys collector)
├── themes/                # dark.nix, light.nix, auto.nix
├── pkgs/                  # fonts.nix
└── nix/                   # module.nix (Home Manager) & hyprland.conf (blur & binds)
```

## Quick Start

### Standalone Test (Any Linux Distro)

```bash
quickshell -p .
```

### Installer (NixOS & Arch)

```bash
chmod +x install.sh
./install.sh --dry-run   # preview changes
./install.sh             # symlink into ~/.config/quickshell/ndf
```

Add the blur rules and IPC keybinds to `~/.config/hypr/hyprland.conf`:

```ini
source = ~/.config/ndf/hyprland.conf
```

### Declarative NixOS / Home Manager

Add `ndf` to your flake inputs and enable the module:

```nix
# In your Home Manager configuration:
programs.ndf = {
  enable = true;
  theme = "auto"; # "dark" | "light" | "auto"
  glassOpacity = 0.62;
  cornerRadius = 16;
  widgets = {
    enable = true;
    clock = true;
    system = true;
    network = true;
    quickToggles = true;
    weather = false;
  };
};
```

For NixOS system fonts, import `inputs.ndf.nixosModules.fonts` (or `./pkgs/fonts.nix`).

## IPC Commands

```bash
qs ipc call ndf launcher
qs ipc call ndf controlcenter
qs ipc call ndf notifications
qs ipc call ndf dashboard overview   # overview|processes|storage|display|keybinds|appearance
qs ipc call ndf keybinds
qs ipc call ndf widgets
qs ipc call ndf theme toggle         # dark|light|auto|toggle
```

## License

See repository settings for licensing details.
