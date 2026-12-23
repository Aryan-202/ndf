#!/usr/bin/env bash

# Check if the installation script is running as root. If true installation script will exit.
if [[ $EUID -eq 0]]; then
    echo "The installation script should not be executed as root! Exiting..."
    exit 1
fi

# description of possible distros this perticular rice will work on...
# 1. NixOS --> In Progress
# 2. Arch (hyperland) --> future scope

echo "Installing the rice sit back and relax..."