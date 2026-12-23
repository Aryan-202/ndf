#!/usr/bin/env bash

# Check if the installation script is running as root. If true installation script will exit.
if [[ $EUID -eq 0 ]]; then
    echo "The installation script should not be executed as root! Exiting..."
    exit 1
fi

# description of possible distros this particular rice will work on...
# 1. NixOS --> In Progress
# 2. Arch (hyprland) --> future scope

# Check if the running OS is NixOS or Arch. If not then the installation script will exit.
if ! grep -Eiq 'nixos|arch' /etc/os-release; then
    echo "The installation script only works on NixOS and Arch!"
    echo "You can download the iso from https://nixos.org/download/ for NixOS and https://archlinux.org/download/ for Arch"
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

# Pre defined colors to be used further
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
DIM='\033[2m'
BOLD='\033[1m'
BLUE='\033[0;34m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color (reset)

info() {
    echo -e "\n${GREEN}$1${NC}"
}

warning() {
    echo -e "${YELLOW}$1${NC}"
}

error() {
  echo -e "${RED}Error: $1${NC}" >&2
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
  echo -e "${CYAN}  │${NC}     ${DIM}Please reboot your system for the changes to take effect.${NC}       ${CYAN}│${NC}"
  echo -e "${CYAN}  │                                                                     │${NC}"
  echo -e "${CYAN}  │${NC}                   ${CYAN}Run:${NC} ${BOLD}sudo reboot${NC}                                  ${CYAN}│${NC}"
  echo -e "${CYAN}  │                                                                     │${NC}"
  echo -e "${CYAN}  ╰─────────────────────────────────────────────────────────────────────╯${NC}"
  echo ""
}

echo "Installing the rice sit back and relax..."
