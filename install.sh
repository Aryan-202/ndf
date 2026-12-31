#!/usr/bin/env bash
set -euo pipefail

# ndf — Glassmorphic NixOS / Arch Hyprland Desktop Rice Installer
# Installs the Quickshell QML shell to ${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/ndf
# without requiring root privileges or hardcoding user paths.

DRY_RUN=false
COPY_MODE=false

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --copy)    COPY_MODE=true ;;
        -h|--help)
            echo "Usage: ./install.sh [--dry-run] [--copy]"
            echo "  --dry-run   Print actions without modifying files"
            echo "  --copy      Copy files instead of symlinking the repo"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg (use --help)" >&2
            exit 1
            ;;
    esac
done

# Check if the installation script is running as root. If true, exit.
if [[ $EUID -eq 0 ]]; then
    echo "The installation script should not be executed as root! Exiting..."
    exit 1
fi

# Check if the running OS is NixOS or Arch. If not, exit cleanly with guidance.
if ! grep -Eiq 'nixos|arch' /etc/os-release; then
    echo "The installation script only works on NixOS and Arch!"
    echo "Tip: You can still preview ndf standalone on any distro with: quickshell -p ."
    echo "You can download the ISO from https://nixos.org/download/ or https://archlinux.org/download/"
    exit 1
fi

# Identify the current distro name from /etc/os-release
if grep -Eiq '^ID=nixos' /etc/os-release; then
    current_os="NixOS"
elif grep -Eiq '^ID=arch' /etc/os-release; then
    current_os="Arch"
else
    current_os="$(uname -s)"
fi

# Pre-defined colors
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
DIM='\033[2m'
BOLD='\033[1m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()    { echo -e "\n${GREEN}$1${NC}"; }
warning() { echo -e "${YELLOW}Warning: $1${NC}"; }
error()   { echo -e "${RED}Error: $1${NC}" >&2; }

run_cmd() {
    if $DRY_RUN; then
        echo -e "  ${DIM}[dry-run]${NC} $*"
    else
        "$@"
    fi
}

success() {
    local message="✔  ${current_os} Installation Complete!"
    local width=69
    local pad=$(( (width - ${#message}) / 2 ))
    local right_pad=$(( width - ${#message} - pad ))

    echo ""
    echo -e "${CYAN}  ╭─────────────────────────────────────────────────────────────────────╮${NC}"
    echo -e "${CYAN}  │                                                                     │${NC}"
    printf "${CYAN}  │${NC}%*s${GREEN}${BOLD}%s${NC}%*s${CYAN}│${NC}\n" "$pad" "" "$message" "$right_pad" ""
    echo -e "${CYAN}  │                                                                     │${NC}"
    echo -e "${CYAN}  │${NC}   ${DIM}Start ndf with:${NC} ${BOLD}quickshell -c ndf${NC}  ${DIM}(or reboot/relog Hyprland)${NC}       ${CYAN}│${NC}"
    echo -e "${CYAN}  │                                                                     │${NC}"
    echo -e "${CYAN}  ╰─────────────────────────────────────────────────────────────────────╯${NC}"
    echo ""
}

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_ROOT="${XDG_CONFIG_HOME:-$HOME/.config}"
QS_TARGET="${CONFIG_ROOT}/quickshell/ndf"
NDF_STATE_DIR="${CONFIG_ROOT}/ndf"
NDF_STATE_FILE="${NDF_STATE_DIR}/state.json"

info "Installing ndf (${current_os}) — sit back and relax..."
$DRY_RUN && warning "Running in dry-run mode; no files will be modified."

# 1. Dependency check (non-fatal warnings for optional tools)
info "Checking dependencies..."
for cmd in quickshell nmcli bluetoothctl brightnessctl; do
    if command -v "$cmd" >/dev/null 2>&1; then
        echo -e "  ${GREEN}✓${NC} $cmd"
    else
        echo -e "  ${YELLOW}•${NC} $cmd (not found — optional feature will degrade gracefully)"
    fi
done

if command -v wpctl >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} wpctl (PipeWire audio)"
elif command -v pactl >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} pactl (PulseAudio fallback)"
else
    echo -e "  ${YELLOW}•${NC} wpctl / pactl (not found — audio controls disabled)"
fi

if command -v hyprsunset >/dev/null 2>&1 || command -v wlsunset >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} night-light tool found (hyprsunset/wlsunset)"
else
    echo -e "  ${YELLOW}•${NC} hyprsunset / wlsunset (optional — for Display color presets)"
fi

# 2. Ensure target directories & back up any existing config
info "Installing Quickshell configuration to ${QS_TARGET}..."
run_cmd mkdir -p "${CONFIG_ROOT}/quickshell" "${NDF_STATE_DIR}"

if [[ -e "$QS_TARGET" || -L "$QS_TARGET" ]]; then
    BACKUP="${QS_TARGET}.bak.$(date +%Y%m%d%H%M%S)"
    warning "Existing config found at ${QS_TARGET}; backing up to ${BACKUP}"
    run_cmd mv "$QS_TARGET" "$BACKUP"
fi

if $COPY_MODE; then
    run_cmd cp -r "$REPO_DIR" "$QS_TARGET"
    run_cmd chmod +x "$QS_TARGET/scripts/telemetry.sh"
else
    run_cmd ln -s "$REPO_DIR" "$QS_TARGET"
fi

# 3. Copy Hyprland blur & IPC snippet
run_cmd cp -f "$REPO_DIR/nix/hyprland.conf" "$NDF_STATE_DIR/hyprland.conf"

# 4. Write default state.json if not already present
if [[ ! -f "$NDF_STATE_FILE" ]]; then
    info "Creating default ${NDF_STATE_FILE}..."
    if $DRY_RUN; then
        echo -e "  ${DIM}[dry-run]${NC} write default state.json"
    else
        cat > "$NDF_STATE_FILE" <<'EOF'
{
  "mode": "dark",
  "glassOpacity": 0.72,
  "borderOpacity": 0.30,
  "blurIntensity": 0.80,
  "cornerRadius": 22,
  "accent": "",
  "widgetsVisible": true,
  "showBottomBar": true,
  "showClockCard": true,
  "showSystemCard": true,
  "showNetworkCard": true,
  "showTogglesCard": true,
  "showWeatherCard": false
}
EOF
    fi
fi

# 5. Next steps per distro
info "Post-install setup:"
echo -e "  ${CYAN}1.${NC} Add this line to your ${BOLD}~/.config/hypr/hyprland.conf${NC} for glass blur & keybinds:"
echo -e "     ${BOLD}source = ${NDF_STATE_DIR}/hyprland.conf${NC}"

if [[ "$current_os" == "NixOS" ]]; then
    echo -e "  ${CYAN}2.${NC} (Optional) Import ${BOLD}pkgs/fonts.nix${NC} in NixOS, or ${BOLD}nix/module.nix${NC} in Home Manager"
    echo -e "     for fully declarative updates."
elif [[ "$current_os" == "Arch" ]]; then
    echo -e "  ${CYAN}2.${NC} Ensure required packages are installed:"
    echo -e "     ${DIM}sudo pacman -S networkmanager bluez-utils brightnessctl wireplumber playerctl ttf-inter ttf-jetbrains-mono-nerd noto-fonts-emoji${NC}"
    echo -e "     ${DIM}(and install quickshell from AUR/extra)${NC}"
fi

success
