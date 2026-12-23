#!/usr/bin/env bash

# Check if the installation script is running as root. If true installation script will exit.
if [[ $EUID -eq 0]]; then
    echo "The installation script should not be executed as root! Exiting..."
    exit 1
fi

# description of possible distros this perticular rice will work on...
# 1. NixOS --> In Progress
# 2. Arch (hyperland) --> future scope

# Check if the running OS is NixOS or Arch. If not then the installation script will exit.
if [[ ! "$(grep -Ei 'nixos|arch' </etc/os-release)" ]]; then
    echo "The installation script only works on NixOS and Arch!"
    echo "You can download the iso from https://nixos.org/download/ for NixOS and https://archlinux.org/download/ for Arch"
    exit 1
fi

# Pre defined colors to be used further
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color (reset)


echo "Installing the rice sit back and relax..."